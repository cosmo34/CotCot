import Foundation
import Combine

@MainActor
final class RaceViewModel: ObservableObject {
    @Published var lap: Int = 1
    @Published var position: Int = 1
    @Published var heldPowerUp: PowerUpKind?
    @Published var activePowerUp: ActivePowerUp?
    @Published var raceFinished = false
    @Published var countdown: Int = 0
    @Published var remotePlayerCount = 0

    private unowned let gameModel: GameModel
    private var countdownTask: Task<Void, Never>?
    private weak var raceScene: RaceScene?

    init(gameModel: GameModel) {
        self.gameModel = gameModel
    }

    var circuit: Circuit? { gameModel.selectedCircuit }
    var world: World? { gameModel.selectedWorld }
    var chicken: Chicken? { gameModel.selectedChicken }
    var totalLaps: Int { circuit?.difficulty.lapCount ?? GameConstants.defaultLapCount }
    var isMultiplayer: Bool {
        gameModel.activeGameMode == .multiplayer &&
        gameModel.gameCenterManager.multiplayerSession.isConnected
    }
    var multiplayerSession: MultiplayerSession { gameModel.gameCenterManager.multiplayerSession }

    var upgradeLevel: Int {
        guard let chicken else { return 0 }
        return gameModel.progressStore.progress.ownership(for: chicken.id)?.upgradeLevel ?? 0
    }

    func prepareForNewRace() {
        cancelCountdown()
        lap = 1
        position = 1
        heldPowerUp = nil
        activePowerUp = nil
        raceFinished = false
        countdown = 0
    }

    func bindScene(_ scene: RaceScene) {
        raceScene = scene
    }

    func setSteerDirection(dx: CGFloat, dy: CGFloat) {
        raceScene?.setSteerDirection(dx: dx, dy: dy)
    }

    func startCountdown(onReady: @escaping () -> Void) {
        cancelCountdown()
        countdownTask = Task {
            if SimulatorSupport.isRunningOnSimulator {
                // Simulateur : départ immédiat, pas d'attente
                countdown = 0
                onReady()
                return
            }
            for tick in [3, 2, 1] {
                countdown = tick
                gameModel.audioManager.playCountdownTick()
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
            }
            countdown = 0
            onReady()
        }
    }

    func cancelCountdown() {
        countdownTask?.cancel()
        countdownTask = nil
    }

    func collectPowerUp(_ kind: PowerUpKind) {
        heldPowerUp = kind
        if kind == .worm {
            gameModel.progressStore.recordWormUsed()
        }
    }

    func usePowerUp() {
        guard let kind = heldPowerUp else { return }
        heldPowerUp = nil
        activePowerUp = ActivePowerUp(kind: kind, activatedAt: Date())
        raceScene?.applyPowerUp(kind)
        gameModel.audioManager.playPowerUp(kind)
        if isMultiplayer {
            multiplayerSession.broadcastPowerUp(kind)
        }
    }

    func finishRaceFromScene(playerTime: TimeInterval) {
        guard !raceFinished,
              let circuit = circuit,
              let chicken = chicken
        else { return }
        raceFinished = true
        cancelCountdown()

        let upgradeLevel = gameModel.progressStore.progress
            .ownership(for: chicken.id)?.upgradeLevel ?? 0

        var result = gameModel.raceEngine.simulateRace(
            circuit: circuit,
            chicken: chicken,
            upgradeLevel: upgradeLevel,
            mode: gameModel.activeGameMode,
            progress: gameModel.progressStore.progress
        )

        if playerTime > 0 {
            let participants = result.participants.map { p in
                RaceParticipantResult(
                    id: p.id,
                    name: p.name,
                    emoji: p.emoji,
                    position: p.position,
                    finishTime: p.isPlayer ? playerTime : p.finishTime,
                    isPlayer: p.isPlayer
                )
            }
            result = RaceResult(
                circuitID: result.circuitID,
                worldID: result.worldID,
                mode: result.mode,
                position: result.position,
                finishTime: playerTime,
                participants: participants,
                coinsEarned: result.coinsEarned,
                feathersEarned: result.feathersEarned,
                unlockedCircuitID: result.unlockedCircuitID,
                earnedTrophyID: result.earnedTrophyID
            )
        }

        gameModel.finishRace(result: result)
    }

    func quitRace() {
        cancelCountdown()
        gameModel.quitRace()
    }

    func refreshRemoteCount() {
        remotePlayerCount = multiplayerSession.remotePlayers.count
    }
}
