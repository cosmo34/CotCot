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
    @Published var gridShown = true
    @Published var remotePlayerCount = 0

    private unowned let gameModel: GameModel
    private var countdownTask: Task<Void, Never>?
    private weak var raceController: KartRaceController?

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
        gridShown = true
    }

    func bindController(_ controller: KartRaceController) {
        raceController = controller
    }

    func setSteerInput(_ value: Float) {
        raceController?.setSteerInput(value)
    }

    func startCountdown(onReady: @escaping () -> Void) {
        cancelCountdown()
        countdownTask = Task {
            for tick in [3, 2, 1] {
                countdown = tick
                if !SimulatorSupport.isRunningOnSimulator {
                    gameModel.audioManager.playCountdownTick()
                }
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
            }
            countdown = 0
            gridShown = false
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
        raceController?.applyPowerUp(kind)
        if !SimulatorSupport.isRunningOnSimulator {
            gameModel.audioManager.playPowerUp(kind)
        }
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

        // Utilise la position réelle sur la piste
        result = RaceResult(
            circuitID: result.circuitID,
            worldID: result.worldID,
            mode: result.mode,
            position: position,
            finishTime: playerTime,
            participants: result.participants,
            coinsEarned: result.coinsEarned,
            feathersEarned: result.feathersEarned,
            unlockedCircuitID: result.unlockedCircuitID,
            earnedTrophyID: result.earnedTrophyID
        )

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
