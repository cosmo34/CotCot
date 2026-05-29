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
    private let isMultiplayer: Bool
    private weak var multiplayerSession: MultiplayerSession?

    private var playerNode: ChickenNode!
    private var botNodes: [ChickenNode] = []
    private var remoteNodes: [String: ChickenNode] = [:]
    private var itemBoxNodes: [ItemBoxNode] = []
    private var trackPoints: [CGPoint] = []
    private var currentTrackIndex = 0
    private var lap = 1
    private var raceStarted = false
    private var raceStartTime: TimeInterval = 0
    private var activeBoost = false
    private var lastSyncTime: TimeInterval = 0
    private var keyboardDirection = CGVector(dx: 0, dy: 1)
    private var lastUpdateTime: TimeInterval = 0

    /// Appelé par le pad à l'écran (SwiftUI).
    func setSteerDirection(dx: CGFloat, dy: CGFloat) {
        keyboardDirection = CGVector(dx: dx, dy: dy)
    }

    init(
        circuit: Circuit,
        world: World,
        chicken: Chicken,
        stats: ChickenStats,
        totalLaps: Int,
        multiplayerSession: MultiplayerSession? = nil
    ) {
        self.circuit = circuit
        self.world = world
        self.chicken = chicken
        self.stats = stats
        self.totalLaps = totalLaps
        self.multiplayerSession = multiplayerSession
        self.isMultiplayer = multiplayerSession?.isConnected == true && multiplayerSession?.isSimulatorMode == false
        super.init(size: CGSize(width: 1024, height: 768))
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) { nil }

    override func didMove(to view: SKView) {
        let palette = VoxelPalette.forWorld(world.id)
        backgroundColor = palette.sky
        physicsWorld.gravity = .zero
        physicsWorld.contactDelegate = self

        trackPoints = TrackBuilder.build(
            in: self,
            layout: circuit.trackLayout,
            palette: palette,
            sceneSize: size
        )

        spawnPlayer()
        if isMultiplayer, !multiplayerSession!.isSimulatorMode {
            setupMultiplayerObservers()
        } else {
            spawnBots()
        }
        spawnItemBoxes()
    }

    func startRace() {
        raceStarted = true
        raceStartTime = CACurrentMediaTime()
        if !SimulatorSupport.isRunningOnSimulator {
            AudioManager.shared.playRaceStart()
        }
        if isMultiplayer, multiplayerSession?.isHost == true {
            multiplayerSession?.broadcastRaceStart()
        }
    }

    override func update(_ currentTime: TimeInterval) {
        let delta = lastUpdateTime > 0 ? currentTime - lastUpdateTime : 1.0 / 60.0
        lastUpdateTime = currentTime
        guard raceStarted else { return }
        drivePlayer(delta: delta)
        if !isMultiplayer { moveBots() }
        syncMultiplayerState()
        updateRemoteNodes()
        checkLapProgress()
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard raceStarted, let touch = touches.first else { return }
        aimToward(touch.location(in: self))
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard raceStarted, let touch = touches.first else { return }
        aimToward(touch.location(in: self))
    }

    override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        for press in presses {
            guard let key = press.key else { continue }
            switch key.keyCode {
            case .keyboardUpArrow, .keyboardW: keyboardDirection.dy = 1
            case .keyboardDownArrow, .keyboardS: keyboardDirection.dy = -1
            case .keyboardLeftArrow, .keyboardA: keyboardDirection.dx = -1
            case .keyboardRightArrow, .keyboardD: keyboardDirection.dx = 1
            case .keyboardSpacebar:
                if let kind = pendingPowerUpUse { applyPowerUp(kind); pendingPowerUpUse = nil }
            default: break
            }
        }
    }

    override func pressesEnded(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        for press in presses {
            guard let key = press.key else { continue }
            switch key.keyCode {
            case .keyboardUpArrow, .keyboardW where keyboardDirection.dy > 0: keyboardDirection.dy = 0
            case .keyboardDownArrow, .keyboardS where keyboardDirection.dy < 0: keyboardDirection.dy = 0
            case .keyboardLeftArrow, .keyboardA where keyboardDirection.dx < 0: keyboardDirection.dx = 0
            case .keyboardRightArrow, .keyboardD where keyboardDirection.dx > 0: keyboardDirection.dx = 0
            default: break
            }
        }
    }

    /// Déclenché depuis SwiftUI pour utiliser un objet avec la barre d'espace.
    var pendingPowerUpUse: PowerUpKind?

    private func applyKeyboardSteering() {
        guard keyboardDirection.dx != 0 || keyboardDirection.dy != 0,
              let player = playerNode else { return }
        let target = CGPoint(
            x: player.position.x + keyboardDirection.dx * 100,
            y: player.position.y + keyboardDirection.dy * 100
        )
        aimToward(target)
    }

    private func aimToward(_ location: CGPoint) {
        guard let player = playerNode else { return }
        let dx = location.x - player.position.x
        let dy = location.y - player.position.y
        let length = max(hypot(dx, dy), 1)
        keyboardDirection = CGVector(dx: dx / length, dy: dy / length)
    }

    private func drivePlayer(delta: TimeInterval) {
        applyKeyboardSteering()
        guard let player = playerNode else { return }
        let dx = keyboardDirection.dx
        let dy = keyboardDirection.dy
        if dx != 0 || dy != 0 {
            player.zRotation = atan2(dy, dx) - .pi / 2
        }
        let speed = 150 * stats.raceSpeedMultiplier * (activeBoost ? GameConstants.seedBoostMultiplier : 1)
        let angle = player.zRotation + .pi / 2
        player.position.x += cos(angle) * speed * CGFloat(delta)
        player.position.y += sin(angle) * speed * CGFloat(delta)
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

    private func spawnPlayer() {
        playerNode = ChickenNode(
            emoji: chicken.emoji,
            isPlayer: true,
            accentColor: chicken.accentColor.uiColor,
            playerID: multiplayerSession?.localPlayerID
        )
        playerNode.position = trackPoints.first ?? CGPoint(x: size.width / 2, y: size.height / 2)
        playerNode.zPosition = 10
        if trackPoints.count >= 2 {
            let next = trackPoints[1]
            let start = trackPoints[0]
            playerNode.zRotation = atan2(next.y - start.y, next.x - start.x) - .pi / 2
        }
        addChild(playerNode)
    }

    private func spawnBots() {
        let bots: [(String, UIColor)] = [
            ("🐣", .systemYellow),
            ("🐥", .systemOrange),
            ("🐓", .systemRed)
        ]
        for (index, bot) in bots.enumerated() {
            let node = ChickenNode(emoji: bot.0, isPlayer: false, accentColor: bot.1)
            let offset = min(index + 1, max(trackPoints.count - 1, 0))
            node.position = trackPoints[offset]
            node.zPosition = 9
            addChild(node)
            botNodes.append(node)
        }
    }

    private func spawnItemBoxes() {
        let tile = CGFloat(circuit.trackLayout.tileSize)
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        for (index, pos) in circuit.trackLayout.itemBoxPositions.enumerated() {
            let box = ItemBoxNode(boxID: index)
            box.position = CGPoint(
                x: center.x + CGFloat(pos.x) * tile,
                y: center.y + CGFloat(pos.y) * tile
            )
            box.zPosition = 5
            addChild(box)
            itemBoxNodes.append(box)
        }
    }

    private func setupMultiplayerObservers() {
        guard let session = multiplayerSession else { return }
        session.onRaceStart = { [weak self] _ in
            self?.startRace()
        }
    }

    private func syncMultiplayerState() {
        guard isMultiplayer, let session = multiplayerSession, let player = playerNode else { return }
        session.sendPlayerState(
            x: player.position.x,
            y: player.position.y,
            rotation: player.zRotation,
            lap: lap,
            scale: player.xScale,
            emoji: chicken.emoji
        )
    }

    private func updateRemoteNodes() {
        guard let session = multiplayerSession else { return }
        for (id, state) in session.remotePlayers {
            let node: ChickenNode
            if let existing = remoteNodes[id] {
                node = existing
            } else {
                node = ChickenNode(
                    emoji: state.emoji,
                    isPlayer: false,
                    accentColor: .systemTeal,
                    playerID: id
                )
                node.zPosition = 9
                addChild(node)
                remoteNodes[id] = node
            }
            let lerp: CGFloat = 0.25
            node.position = CGPoint(
                x: node.position.x + (state.position.x - node.position.x) * lerp,
                y: node.position.y + (state.position.y - node.position.y) * lerp
            )
            node.zRotation = state.rotation
            node.setScale(state.scale)
        }
    }

    private func steerPlayer(toward location: CGPoint) {
        aimToward(location)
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
        let kind = weightedPowerUp()
        onPowerUpCollected?(kind)
        AudioManager.shared.playPowerUp(kind)
        multiplayerSession?.broadcastItemBoxCollected(boxID: box.boxID)

        if isMultiplayer {
            multiplayerSession?.broadcastPowerUp(kind)
        }

        applyPowerUp(kind)
    }

    private func weightedPowerUp() -> PowerUpKind {
        let kinds = PowerUpKind.allCases
        let index = min(kinds.count - 1, Int(stats.luck / 2) + Int.random(in: 0...2))
        return kinds[index]
    }

    func applyPowerUp(_ kind: PowerUpKind) {
        switch kind {
        case .seed:
            activeBoost = true
            run(.sequence([
                .wait(forDuration: PowerUpKind.seed.duration),
                .run { [weak self] in self?.activeBoost = false }
            ]))
        case .worm:
            playerNode.setScale(GameConstants.wormScaleMultiplier)
            run(.sequence([
                .wait(forDuration: PowerUpKind.worm.duration),
                .run { [weak self] in self?.playerNode.setScale(1) }
            ]))
        case .egg:
            spawnEggProjectile()
        case .feather:
            break
        case .corn:
            break
        }
    }

    private func spawnEggProjectile() {
        let egg = SKShapeNode(circleOfRadius: 8)
        egg.fillColor = .white
        egg.strokeColor = .black
        egg.position = playerNode.position
        egg.zPosition = 8
        addChild(egg)
        let move = SKAction.move(by: CGVector(dx: 120, dy: 0), duration: 0.5)
        egg.run(.sequence([move, .removeFromParent()]))
    }

    private func finishRace() {
        guard raceStarted else { return }
        raceStarted = false
        playerNode.physicsBody?.velocity = .zero
        let elapsed = CACurrentMediaTime() - raceStartTime
        if isMultiplayer {
            multiplayerSession?.broadcastFinish(time: elapsed, position: 1)
        }
        onRaceFinished?(elapsed)
    }
}
