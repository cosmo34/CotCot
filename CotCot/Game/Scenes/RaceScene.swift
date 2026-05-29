import SpriteKit
import SwiftUI

final class RaceScene: SKScene, SKPhysicsContactDelegate {
    var onLapChanged: ((Int) -> Void)?
    var onPowerUpCollected: ((PowerUpKind) -> Void)?
    var onRaceFinished: ((TimeInterval) -> Void)?

    private let circuit: Circuit
    private let world: World
    private let chicken: Chicken
    private let stats: ChickenStats
    private let totalLaps: Int

    private var playerNode: ChickenNode!
    private var botNodes: [ChickenNode] = []
    private var itemBoxNodes: [ItemBoxNode] = []
    private var trackPoints: [CGPoint] = []
    private var currentTrackIndex = 0
    private var lap = 1
    private var raceStarted = false
    private var raceStartTime: TimeInterval = 0
    private var activeBoost = false
    private var wormScaleActive = false

    init(circuit: Circuit, world: World, chicken: Chicken, stats: ChickenStats, totalLaps: Int) {
        self.circuit = circuit
        self.world = world
        self.chicken = chicken
        self.stats = stats
        self.totalLaps = totalLaps
        super.init(size: CGSize(width: 1024, height: 768))
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) { nil }

    override func didMove(to view: SKView) {
        backgroundColor = world.backgroundColor.uiColor
        physicsWorld.gravity = .zero
        physicsWorld.contactDelegate = self

        buildTrack()
        spawnPlayer()
        spawnBots()
        spawnItemBoxes()
    }

    func startRace() {
        raceStarted = true
        raceStartTime = CACurrentMediaTime()
    }

    override func update(_ currentTime: TimeInterval) {
        guard raceStarted else { return }
        moveBots()
        checkLapProgress()
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard raceStarted, let touch = touches.first else { return }
        let location = touch.location(in: self)
        steerPlayer(toward: location)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard raceStarted, let touch = touches.first else { return }
        steerPlayer(toward: touch.location(in: self))
    }

    func didBegin(_ contact: SKPhysicsContact) {
        let nodes = [contact.bodyA.node, contact.bodyB.node].compactMap { $0 }
        guard let player = playerNode else { return }
        if nodes.contains(where: { $0 === player }) {
            if let box = nodes.compactMap({ $0 as? ItemBoxNode }).first {
                collectItemBox(box)
            }
        }
    }

    private func buildTrack() {
        let tile = CGFloat(circuit.trackLayout.tileSize)
        let center = CGPoint(x: size.width / 2, y: size.height / 2)

        trackPoints = circuit.trackLayout.path.map { point in
            CGPoint(
                x: center.x + CGFloat(point.x) * tile,
                y: center.y + CGFloat(point.y) * tile
            )
        }

        for (index, point) in trackPoints.enumerated() {
            let block = SKShapeNode(rectOf: CGSize(width: tile - 4, height: tile - 4), cornerRadius: 6)
            block.fillColor = index % 2 == 0 ? .systemGreen : .systemBrown
            block.strokeColor = .black
            block.lineWidth = 2
            block.position = point
            block.zPosition = 0
            addChild(block)
        }

        for hazard in circuit.trackLayout.hazardPositions {
            let node = SKShapeNode(circleOfRadius: tile * 0.25)
            node.fillColor = .systemRed.withAlphaComponent(0.5)
            node.position = CGPoint(
                x: center.x + CGFloat(hazard.x) * tile,
                y: center.y + CGFloat(hazard.y) * tile
            )
            addChild(node)
        }
    }

    private func spawnPlayer() {
        playerNode = ChickenNode(emoji: chicken.emoji, isPlayer: true)
        playerNode.position = trackPoints.first ?? CGPoint(x: size.width / 2, y: size.height / 2)
        playerNode.zPosition = 10
        addChild(playerNode)
    }

    private func spawnBots() {
        let emojis = ["🐣", "🐥", "🐓"]
        for (index, emoji) in emojis.enumerated() {
            let bot = ChickenNode(emoji: emoji, isPlayer: false)
            let offset = min(index + 1, trackPoints.count - 1)
            bot.position = trackPoints[offset]
            bot.zPosition = 9
            addChild(bot)
            botNodes.append(bot)
        }
    }

    private func spawnItemBoxes() {
        let tile = CGFloat(circuit.trackLayout.tileSize)
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        for pos in circuit.trackLayout.itemBoxPositions {
            let box = ItemBoxNode()
            box.position = CGPoint(
                x: center.x + CGFloat(pos.x) * tile,
                y: center.y + CGFloat(pos.y) * tile
            )
            box.zPosition = 5
            addChild(box)
            itemBoxNodes.append(box)
        }
    }

    private func steerPlayer(toward location: CGPoint) {
        guard let player = playerNode else { return }
        let dx = location.x - player.position.x
        let dy = location.y - player.position.y
        let length = max(sqrt(dx * dx + dy * dy), 1)
        let speed = 180 * stats.raceSpeedMultiplier * (activeBoost ? GameConstants.seedBoostMultiplier : 1)
        player.physicsBody?.velocity = CGVector(dx: dx / length * speed, dy: dy / length * speed)

        let angle = atan2(dy, dx)
        player.zRotation = angle - .pi / 2
    }

    private func moveBots() {
        guard !trackPoints.isEmpty else { return }
        for (index, bot) in botNodes.enumerated() {
            let targetIndex = (currentTrackIndex + index + 2) % trackPoints.count
            let target = trackPoints[targetIndex]
            let dx = target.x - bot.position.x
            let dy = target.y - bot.position.y
            let length = max(sqrt(dx * dx + dy * dy), 1)
            let speed: CGFloat = 140 + CGFloat(index) * 10
            bot.position.x += dx / length * speed * CGFloat(1.0 / 60.0)
            bot.position.y += dy / length * speed * CGFloat(1.0 / 60.0)
            bot.zRotation = atan2(dy, dx) - .pi / 2
        }
    }

    private func checkLapProgress() {
        guard let player = playerNode, !trackPoints.isEmpty else { return }
        let target = trackPoints[currentTrackIndex]
        let distance = hypot(player.position.x - target.x, player.position.y - target.y)
        if distance < 40 {
            currentTrackIndex = (currentTrackIndex + 1) % trackPoints.count
            if currentTrackIndex == 0 {
                lap += 1
                onLapChanged?(lap)
                if lap > totalLaps {
                    finishRace()
                }
            }
        }
    }

    private func collectItemBox(_ box: ItemBoxNode) {
        box.collect()
        let kinds = PowerUpKind.allCases
        let luckIndex = min(kinds.count - 1, Int(stats.luck / 2))
        let kind = kinds.randomElement() ?? .seed
        _ = luckIndex
        onPowerUpCollected?(kind)

        if kind == .seed {
            activeBoost = true
            run(.sequence([
                .wait(forDuration: PowerUpKind.seed.duration),
                .run { [weak self] in self?.activeBoost = false }
            ]))
        }
        if kind == .worm {
            wormScaleActive = true
            playerNode.setScale(GameConstants.wormScaleMultiplier)
            run(.sequence([
                .wait(forDuration: PowerUpKind.worm.duration),
                .run { [weak self] in
                    self?.wormScaleActive = false
                    self?.playerNode.setScale(1)
                }
            ]))
        }
    }

    private func finishRace() {
        raceStarted = false
        playerNode.physicsBody?.velocity = .zero
        let elapsed = CACurrentMediaTime() - raceStartTime
        onRaceFinished?(elapsed)
    }
}
