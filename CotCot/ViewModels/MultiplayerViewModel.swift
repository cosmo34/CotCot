import Foundation

@MainActor
final class MultiplayerViewModel: ObservableObject {
    @Published var statusMessage = "Connecte-toi à Game Center pour jouer en ligne."
    @Published var isSearching = false

    private unowned let gameModel: GameModel

    init(gameModel: GameModel) {
        self.gameModel = gameModel
        refreshStatus()
    }

    var isAuthenticated: Bool { gameModel.gameCenterManager.isAuthenticated }

    func refreshStatus() {
        if gameModel.gameCenterManager.isAuthenticated {
            statusMessage = "Prêt à affronter d'autres coureurs !"
        } else {
            statusMessage = "Game Center requis pour le multijoueur."
        }
    }

    func authenticate() {
        gameModel.gameCenterManager.authenticate()
        refreshStatus()
    }

    func findMatch() {
        isSearching = true
        gameModel.gameCenterManager.findMatch { [weak self] result in
            Task { @MainActor in
                self?.isSearching = false
                switch result {
                case .success:
                    self?.statusMessage = "Partie trouvée ! Choisis un circuit."
                    self?.gameModel.route = .worldSelect(.multiplayer)
                case .failure(let error):
                    self?.statusMessage = error.localizedDescription
                }
            }
        }
    }

    func quickRace() {
        guard let world = gameModel.circuitCatalog.world(id: "farm"),
              let circuit = gameModel.circuitCatalog.circuit(id: "farm-coop")
        else { return }
        gameModel.startRace(world: world, circuit: circuit, mode: .multiplayer)
    }

    func back() {
        gameModel.route = .mainMenu
    }
}
