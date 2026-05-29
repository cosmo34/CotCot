import Foundation
import Combine

@MainActor
final class RaceViewModel: ObservableObject {
    @Published var lap: Int = 1
    @Published var position: Int = 1
    @Published var heldPowerUp: PowerUpKind?
    @Published var activePowerUp: ActivePowerUp?
    @Published var raceFinished = false
    @Published var countdown: Int = 3
    @Published var remotePlayerCount = 0

    private unowned let gameModel: GameModel
    private var countdownTimer: Timer?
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

    func bindScene(_ scene: RaceScene) {
        raceScene = scene
    }

    func startCountdown(onReady: @escaping () -> Void) {
        countdown = 3
        gameModel.audioManager.playCountdownTick()
        countdownTimer?.invalidate()
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] timer in
            Task { @MainActor in
                guard let self else { return }
                if self.countdown > 1 {
                    self.countdown -= 1
                    self.gameModel.audioManager.playCountdownTick()
                } else {
                    timer.invalidate()
                    self.countdown = 0
                    onReady()
                }
            }
        }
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
        gameModel.quitRace()
    }

    func refreshRemoteCount() {
        remotePlayerCount = multiplayerSession.remotePlayers.count
    }
}
