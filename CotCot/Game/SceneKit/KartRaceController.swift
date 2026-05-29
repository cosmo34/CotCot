import SceneKit
import UIKit

/// Course style Mario Kart — vue 3e personne, grille de départ, plusieurs coureurs.
final class KartRaceController: NSObject, SCNSceneRendererDelegate {
    var onLapChanged: ((Int) -> Void)?
    var onPositionChanged: ((Int) -> Void)?
    var onPowerUpCollected: ((PowerUpKind) -> Void)?
    var onRaceFinished: ((TimeInterval) -> Void)?

    let scene = SCNScene()

    private struct Racer {
        let id: String
        let name: String
        let emoji: String
        let isPlayer: Bool
        let node: SCNNode
        var distance: Float
        var lateral: Float
        var speed: Float
        var lap: Int
        var aiSkill: Float
    }

    private var racers: [Racer] = []
    private var track: TrackSpline!
    private var cameraNode = SCNNode()
    private var itemBoxDistances: [Float] = []
    private var collectedBoxes = Set<Int>()

    private let stats: ChickenStats
    private let totalLaps: Int
    private var raceStarted = false
    private var raceFinished = false
    private var raceStartTime: TimeInterval = 0
    private var lastUpdateTime: TimeInterval = 0
    private var steerInput: Float = 0
    private var activeBoost = false
    private var boostTimer: TimeInterval = 0

    init(circuit: Circuit, world: World, chicken: Chicken, stats: ChickenStats, totalLaps: Int) {
        self.stats = stats
        self.totalLaps = totalLaps
        super.init()
        buildScene(circuit: circuit, world: world, chicken: chicken)
    }

    func startRace() {
        raceStarted = true
        raceStartTime = CACurrentMediaTime()
    }

    func setSteerInput(_ value: Float) {
        steerInput = max(-1, min(1, value))
    }

    func applyPowerUp(_ kind: PowerUpKind) {
        switch kind {
        case .seed:
            activeBoost = true
            boostTimer = PowerUpKind.seed.duration
        case .worm:
            racers.first(where: \.isPlayer)?.node.scale = SCNVector3(1.4, 1.4, 1.4)
            DispatchQueue.main.asyncAfter(deadline: .now() + PowerUpKind.worm.duration) { [weak self] in
                self?.racers.first(where: { $0.isPlayer })?.node.scale = SCNVector3(1, 1, 1)
            }
        default:
            break
        }
    }

    // MARK: - SCNSceneRendererDelegate

    func renderer(_ renderer: SCNSceneRenderer, updateAtTime time: TimeInterval) {
        guard raceStarted, !raceFinished else { return }
        let delta = lastUpdateTime > 0 ? Float(time - lastUpdateTime) : 1 / 60
        lastUpdateTime = time
        updateRace(delta: delta, time: time)
    }

    // MARK: - Setup

    private func buildScene(circuit: Circuit, world: World, chicken: Chicken) {
        track = TrackSpline.from(layout: circuit.trackLayout)
        itemBoxDistances = track.itemBoxWorldPositions(layout: circuit.trackLayout)

        let palette = VoxelPalette.forWorld(world.id)
        scene.background.contents = palette.sky
        scene.fogStartDistance = 40
        scene.fogEndDistance = 120
        scene.fogColor = palette.sky

        addLighting()
        TrackMeshBuilder.build(in: scene, track: track, worldID: world.id)
        WorldSceneryBuilder.populate(in: scene, track: track, worldID: world.id)
        addItemBoxes()
        setupCamera()
        setupRacers(playerChicken: chicken, accent: UIColor(hex: chicken.accentHex) ?? .orange)
    }

    private func addLighting() {
        let sun = SCNNode()
        sun.light = SCNLight()
        sun.light?.type = .directional
        sun.light?.intensity = 1200
        sun.eulerAngles = SCNVector3(-0.8, 0.6, 0)
        scene.rootNode.addChildNode(sun)

        let ambient = SCNNode()
        ambient.light = SCNLight()
        ambient.light?.type = .ambient
        ambient.light?.intensity = 450
        scene.rootNode.addChildNode(ambient)
    }

    private func addItemBoxes() {
        for (index, dist) in itemBoxDistances.enumerated() {
            let s = track.sample(at: dist)
            let box = SCNBox(width: 1.2, height: 1.2, length: 1.2, chamferRadius: 0.1)
            box.firstMaterial?.diffuse.contents = UIColor(hex: "#FFD54F")
            let node = SCNNode(geometry: box)
            node.name = "itembox_\(index)"
            node.position = SCNVector3(s.position.x, 0.8, s.position.z)
            scene.rootNode.addChildNode(node)
        }
    }

    private func setupCamera() {
        cameraNode.camera = SCNCamera()
        cameraNode.camera?.fieldOfView = 65
        cameraNode.camera?.zFar = 300
        cameraNode.name = "chaseCam"
        scene.rootNode.addChildNode(cameraNode)
    }

    private func setupRacers(playerChicken: Chicken, accent: UIColor) {
        let grid: [(String, String, UIColor, Float, Bool, Float)] = [
            (playerChicken.id, playerChicken.name, accent, -1.5, true, 0),
            ("bot1", "Cluck Norris", .systemYellow, 1.5, false, -8),
            ("bot2", "Eggbert", .systemOrange, -1.5, false, -16),
            ("bot3", "Hen Solo", .systemRed, 1.5, false, -24)
        ]

        racers = grid.map { id, name, color, lateral, isPlayer, distBack in
            let node = VoxelChickenBuilder.makeNode(accent: color, emoji: isPlayer ? playerChicken.emoji : "🐔")
            scene.rootNode.addChildNode(node)
            return Racer(
                id: id, name: name, emoji: isPlayer ? playerChicken.emoji : "🐔",
                isPlayer: isPlayer, node: node,
                distance: distBack, lateral: lateral, speed: 0,
                lap: 1, aiSkill: Float.random(in: 0.85...1.05)
            )
        }
        repositionAllRacers()
    }

    // MARK: - Update

    private func updateRace(delta: Float, time: TimeInterval) {
        if activeBoost {
            boostTimer -= Double(delta)
            if boostTimer <= 0 { activeBoost = false }
        }

        let baseSpeed: Float = 22 * Float(stats.raceSpeedMultiplier) * (activeBoost ? 1.5 : 1)

        for i in racers.indices {
            var r = racers[i]
            if r.isPlayer {
                r.lateral += steerInput * 12 * delta * Float(stats.raceTurnMultiplier)
                r.lateral = max(-2.8, min(2.8, r.lateral))
                r.speed = baseSpeed
            } else {
                r.speed = baseSpeed * r.aiSkill * Float.random(in: 0.96...1.04)
                let wobble = sin(time * 2 + Double(i)) * 0.8
                r.lateral += Float(wobble) * delta * 2
                r.lateral = max(-2.5, min(2.5, r.lateral))
            }

            r.distance += r.speed * delta
            if r.distance >= track.totalLength {
                r.distance -= track.totalLength
                r.lap += 1
                if r.isPlayer { onLapChanged?(r.lap) }
            }
            racers[i] = r
        }

        repositionAllRacers()
        updateCamera()
        checkItemBoxes()
        updateRanking()

        if let player = racers.first(where: \.isPlayer), player.lap > totalLaps {
            finishRace()
        }
    }

    private func repositionAllRacers() {
        for r in racers {
            let s = track.sample(at: r.distance)
            let offset = s.right * r.lateral
            let pos = s.position + offset + SIMD3(0, 0.2, 0)
            r.node.position = SCNVector3(pos.x, pos.y, pos.z)
            r.node.eulerAngles = SCNVector3(0, atan2(s.forward.x, s.forward.z), 0)
        }
    }

    private func updateCamera() {
        guard let player = racers.first(where: \.isPlayer) else { return }
        let s = track.sample(at: player.distance)
        let offset = s.right * player.lateral
        let playerPos = s.position + offset + SIMD3(0, 0.5, 0)

        let camBack = s.forward * -10 + SIMD3(0, 5, 0)
        let camPos = playerPos + camBack
        let lookAt = playerPos + s.forward * 12 + SIMD3(0, 1, 0)

        let current = SIMD3<Float>(cameraNode.position)
        let smoothed = simd_mix(current, camPos, t: 0.12)
        cameraNode.position = SCNVector3(smoothed.x, smoothed.y, smoothed.z)
        cameraNode.look(at: SCNVector3(lookAt.x, lookAt.y, lookAt.z))
    }

    private func checkItemBoxes() {
        guard let player = racers.first(where: \.isPlayer) else { return }
        for (index, dist) in itemBoxDistances.enumerated() {
            guard !collectedBoxes.contains(index) else { continue }
            let diff = abs(player.distance - dist)
            let wrap = min(diff, track.totalLength - diff)
            if wrap < 3 && abs(player.lateral) < 3 {
                collectedBoxes.insert(index)
                scene.rootNode.childNode(withName: "itembox_\(index)", recursively: true)?.isHidden = true
                let kind = PowerUpKind.allCases.randomElement() ?? .seed
                onPowerUpCollected?(kind)
            }
        }
    }

    private func updateRanking() {
        let sorted = racers.sorted { totalDist($0) > totalDist($1) }
        if let playerIndex = sorted.firstIndex(where: { $0.isPlayer }) {
            onPositionChanged?(playerIndex + 1)
        }
    }

    private func totalDist(_ r: Racer) -> Float {
        Float(r.lap - 1) * track.totalLength + r.distance
    }

    private func finishRace() {
        guard !raceFinished else { return }
        raceFinished = true
        raceStarted = false
        let elapsed = CACurrentMediaTime() - raceStartTime
        onRaceFinished?(elapsed)
    }
}

private func simd_mix(_ a: SIMD3<Float>, _ b: SIMD3<Float>, t: Float) -> SIMD3<Float> {
    a + (b - a) * t
}

private extension SIMD3 where Scalar == Float {
    init(_ vector: SCNVector3) {
        self.init(vector.x, vector.y, vector.z)
    }
}
