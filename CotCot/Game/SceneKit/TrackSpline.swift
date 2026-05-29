import simd

/// Piste 3D lissée à partir du layout 2D du circuit.
struct TrackSpline {
    let samples: [Sample]
    let totalLength: Float

    struct Sample {
        let position: SIMD3<Float>
        let forward: SIMD3<Float>
        let right: SIMD3<Float>
        let distance: Float
    }

    static func from(layout: TrackLayout, scale: Float = 7) -> TrackSpline {
        let raw = layout.path.map { SIMD3<Float>(Float($0.x) * scale, 0, Float($0.y) * scale) }
        guard raw.count >= 2 else {
            return TrackSpline(samples: [Sample(position: .zero, forward: [0, 0, 1], right: [1, 0, 0], distance: 0)], totalLength: 1)
        }

        var dense: [SIMD3<Float>] = []
        let count = raw.count
        for i in 0..<count {
            let p0 = raw[(i - 1 + count) % count]
            let p1 = raw[i]
            let p2 = raw[(i + 1) % count]
            let p3 = raw[(i + 2) % count]
            for t in 0..<8 {
                let f = Float(t) / 8
                dense.append(catmullRom(p0, p1, p2, p3, t: f))
            }
        }

        var samples: [Sample] = []
        var accumulated: Float = 0
        for i in 0..<dense.count {
            let pos = dense[i]
            let next = dense[(i + 1) % dense.count]
            var fwd = next - pos
            if simd_length(fwd) < 0.001 { fwd = SIMD3(0, 0, 1) }
            fwd = simd_normalize(fwd)
            let right = simd_normalize(simd_cross(SIMD3(0, 1, 0), fwd))
            samples.append(Sample(position: pos, forward: fwd, right: right, distance: accumulated))
            accumulated += simd_distance(pos, next)
        }
        return TrackSpline(samples: samples, totalLength: max(accumulated, 1))
    }

    func sample(at distance: Float) -> Sample {
        let d = distance.positiveRemainder(dividingBy: totalLength)
        guard let first = samples.first else {
            return Sample(position: .zero, forward: [0, 0, 1], right: [1, 0, 0], distance: 0)
        }
        for i in 1..<samples.count {
            if samples[i].distance >= d {
                let a = samples[i - 1]
                let b = samples[i]
                let span = max(b.distance - a.distance, 0.001)
                let t = (d - a.distance) / span
                return Sample(
                    position: simd_mix(a.position, b.position, t: t),
                    forward: simd_normalize(simd_mix(a.forward, b.forward, t: t)),
                    right: simd_normalize(simd_mix(a.right, b.right, t: t)),
                    distance: d
                )
            }
        }
        return first
    }

    func itemBoxWorldPositions(layout: TrackLayout, scale: Float = 7) -> [Float] {
        layout.itemBoxPositions.compactMap { point in
            let target = SIMD3<Float>(Float(point.x) * scale, 0, Float(point.y) * scale)
            return samples.min(by: { simd_distance($0.position, target) < simd_distance($1.position, target) })?.distance
        }
    }

    private static func catmullRom(_ p0: SIMD3<Float>, _ p1: SIMD3<Float>, _ p2: SIMD3<Float>, _ p3: SIMD3<Float>, t: Float) -> SIMD3<Float> {
        let t2 = t * t
        let t3 = t2 * t
        let term1 = 2 * p1
        let term2 = (-p0 + p2) * t
        let term3 = (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2
        let term4 = (-p0 + 3 * p1 - 3 * p2 + p3) * t3
        return 0.5 * (term1 + term2 + term3 + term4)
    }
}

private func simd_mix(_ a: SIMD3<Float>, _ b: SIMD3<Float>, t: Float) -> SIMD3<Float> {
    a + (b - a) * t
}

extension Float {
    fileprivate func positiveRemainder(dividingBy divisor: Float) -> Float {
        guard divisor != 0 else { return self }
        return self - divisor * floor(self / divisor)
    }
}
