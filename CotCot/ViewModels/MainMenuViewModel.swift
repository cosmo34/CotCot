import Foundation

@MainActor
final class MainMenuViewModel: ObservableObject {
    private unowned let gameModel: GameModel

    init(gameModel: GameModel) {
        self.gameModel = gameModel
    }

    var playerName: String {
        gameModel.gameCenterManager.localPlayerName ?? "Coureur"
    }

    var coins: Int { gameModel.progressStore.progress.coins }
    var feathers: Int { gameModel.progressStore.progress.feathers }
    var selectedChicken: Chicken? { gameModel.selectedChicken }

    func playSolo() {
        gameModel.route = .worldSelect(.solo)
    }

    func playCompetition() {
        gameModel.route = .competition
    }

    func playMultiplayer() {
        gameModel.route = .multiplayerLobby
    }

    func openGarage() {
        gameModel.route = .garage
    }

    /// Lance immédiatement une course — idéal simulateur (1 tap).
    func playNow() {
        guard let world = gameModel.circuitCatalog.world(id: "farm"),
              let circuit = gameModel.circuitCatalog.circuit(id: "farm-coop")
        else { return }
        gameModel.startRace(world: world, circuit: circuit, mode: .solo)
    }

    func showLeaderboard() {
        gameModel.gameCenterManager.showLeaderboard()
    }

    func showAchievements() {
        gameModel.gameCenterManager.showAchievements()
    }
}
