import SceneKit
import UIKit

enum VoxelChickenBuilder {
    static func makeNode(accent: UIColor, emoji: String, scale: Float = 1) -> SCNNode {
        let root = SCNNode()
        root.name = "chicken"

        func box(_ size: SIMD3<Float>, color: UIColor, pos: SIMD3<Float>) -> SCNNode {
            let geo = SCNBox(width: CGFloat(size.x), height: CGFloat(size.y), length: CGFloat(size.z), chamferRadius: 0.08)
            geo.firstMaterial?.diffuse.contents = color
            geo.firstMaterial?.lightingModel = .physicallyBased
            let node = SCNNode(geometry: geo)
            node.position = SCNVector3(pos.x, pos.y, pos.z)
            return node
        }

        let body = box([0.9, 0.7, 1.1] * scale, color: accent, pos: [0, 0.55, 0] * scale)
        let head = box([0.55, 0.55, 0.55] * scale, color: accent.lighter(by: 0.12), pos: [0, 1.05, 0.35] * scale)
        let comb = box([0.25, 0.35, 0.12] * scale, color: .systemRed, pos: [0, 1.45, 0.35] * scale)
        let beak = box([0.2, 0.12, 0.18] * scale, color: .systemYellow, pos: [0, 0.95, 0.65] * scale)
        let tail = box([0.35, 0.4, 0.2] * scale, color: accent.darker(by: 0.1), pos: [0, 0.65, -0.55] * scale)

        let text = SCNText(string: emoji, extrusionDepth: 0.05)
        text.font = UIFont.systemFont(ofSize: 0.35)
        text.flatness = 0.1
        let textNode = SCNNode(geometry: text)
        textNode.scale = SCNVector3(0.35 * scale, 0.35 * scale, 0.35 * scale)
        textNode.position = SCNVector3(-0.15 * scale, 0.92 * scale, 0.72 * scale)

        [body, head, comb, beak, tail, textNode].forEach { root.addChildNode($0) }
        return root
    }
}

enum TrackMeshBuilder {
    static func build(in scene: SCNScene, track: TrackSpline, worldID: String) {
        let palette = VoxelPalette.forWorld(worldID)
        let roadW: Float = 7
        let half = roadW / 2

        for i in 0..<track.samples.count {
            let s = track.samples[i]
            let seg = SCNBox(width: 1.6, height: 0.15, length: 2.2, chamferRadius: 0.02)
            seg.firstMaterial?.diffuse.contents = i % 2 == 0 ? palette.trackPrimary : palette.trackSecondary
            let node = SCNNode(geometry: seg)
            node.position = SCNVector3(s.position.x, -0.05, s.position.z)
            node.eulerAngles = SCNVector3(0, atan2(s.forward.x, s.forward.z), 0)
            scene.rootNode.addChildNode(node)

            for side: Float in [-1, 1] {
                let grass = SCNBox(width: 2.5, height: 0.1, length: 2.2, chamferRadius: 0)
                grass.firstMaterial?.diffuse.contents = palette.grass
                let g = SCNNode(geometry: grass)
                let offset = s.right * (half + 1.8) * side
                g.position = SCNVector3(s.position.x + offset.x, -0.12, s.position.z + offset.z)
                g.eulerAngles = node.eulerAngles
                scene.rootNode.addChildNode(g)
            }
        }

        // Ligne de départ
        let start = track.samples[0]
        let banner = SCNBox(width: CGFloat(roadW + 1), height: 1.2, length: 0.3, chamferRadius: 0)
        banner.firstMaterial?.diffuse.contents = palette.decoration
        let bannerNode = SCNNode(geometry: banner)
        bannerNode.position = SCNVector3(start.position.x, 0.6, start.position.z)
        bannerNode.eulerAngles = SCNVector3(0, atan2(start.forward.x, start.forward.z), 0)
        scene.rootNode.addChildNode(bannerNode)
    }
}

enum WorldSceneryBuilder {
    static func populate(in scene: SCNScene, track: TrackSpline, worldID: String) {
        let palette = VoxelPalette.forWorld(worldID)
        let step = max(track.samples.count / 24, 1)
        for i in stride(from: 0, to: track.samples.count, by: step) {
            let s = track.samples[i]
            for side: Float in [-1, 1] {
                let decor = makeDecor(worldID: worldID, palette: palette)
                let offset = s.right * 9 * side + s.forward * Float.random(in: -2...2)
                decor.position = SCNVector3(s.position.x + offset.x, 0, s.position.z + offset.z)
                decor.eulerAngles = SCNVector3(0, Float.random(in: 0...(.pi * 2)), 0)
                scene.rootNode.addChildNode(decor)
            }
        }

        // Sol lointain
        let floor = SCNFloor()
        floor.firstMaterial?.diffuse.contents = palette.grass
        floor.firstMaterial?.lightingModel = .constant
        let floorNode = SCNNode(geometry: floor)
        floorNode.position = SCNVector3(0, -0.2, 0)
        scene.rootNode.addChildNode(floorNode)
    }

    private static func makeDecor(worldID: String, palette: VoxelPalette) -> SCNNode {
        switch worldID {
        case "forest":
            return tree(palette: palette)
        case "mountain":
            return rock(palette: palette)
        case "desert":
            return cactus(palette: palette)
        default:
            return hayBale(palette: palette)
        }
    }

    private static func tree(palette: VoxelPalette) -> SCNNode {
        let root = SCNNode()
        let trunk = SCNBox(width: 0.5, height: 1.8, length: 0.5, chamferRadius: 0.04)
        trunk.firstMaterial?.diffuse.contents = palette.border
        let crown = SCNBox(width: 1.6, height: 1.6, length: 1.6, chamferRadius: 0.1)
        crown.firstMaterial?.diffuse.contents = palette.decoration
        let t = SCNNode(geometry: trunk); t.position = SCNVector3(0, 0.9, 0)
        let c = SCNNode(geometry: crown); c.position = SCNVector3(0, 2.2, 0)
        root.addChildNode(t); root.addChildNode(c)
        return root
    }

    private static func hayBale(palette: VoxelPalette) -> SCNNode {
        let bale = SCNBox(width: 1.4, height: 1, length: 1.4, chamferRadius: 0.08)
        bale.firstMaterial?.diffuse.contents = palette.decoration
        return SCNNode(geometry: bale)
    }

    private static func rock(palette: VoxelPalette) -> SCNNode {
        let rock = SCNBox(width: 1.2, height: 1.5, length: 1, chamferRadius: 0.15)
        rock.firstMaterial?.diffuse.contents = palette.trackSecondary
        let n = SCNNode(geometry: rock)
        n.position = SCNVector3(0, 0.75, 0)
        return n
    }

    private static func cactus(palette: VoxelPalette) -> SCNNode {
        let root = SCNNode()
        let body = SCNBox(width: 0.6, height: 2, length: 0.6, chamferRadius: 0.05)
        body.firstMaterial?.diffuse.contents = UIColor(hex: "#2E7D32")
        let n = SCNNode(geometry: body); n.position = SCNVector3(0, 1, 0)
        root.addChildNode(n)
        return root
    }
}

private extension UIColor {
    func lighter(by amount: CGFloat) -> UIColor {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        getRed(&r, green: &g, blue: &b, alpha: &a)
        return UIColor(red: min(r + amount, 1), green: min(g + amount, 1), blue: min(b + amount, 1), alpha: a)
    }
    func darker(by amount: CGFloat) -> UIColor {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        getRed(&r, green: &g, blue: &b, alpha: &a)
        return UIColor(red: max(r - amount, 0), green: max(g - amount, 0), blue: max(b - amount, 0), alpha: a)
    }
}

private func * (lhs: SIMD3<Float>, rhs: Float) -> SIMD3<Float> { lhs * SIMD3(repeating: rhs) }
