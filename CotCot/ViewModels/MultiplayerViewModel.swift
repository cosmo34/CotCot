import Foundation

@MainActor
final class MultiplayerViewModel: ObservableObject {
    @Published var statusMessage = "Connecte-toi à Game Center pour jouer en ligne."
    @Published var isSearching = false
    @Published var connectedPlayers = 1

    private unowned let gameModel: GameModel

    init(gameModel: GameModel) {
        self.gameModel = gameModel
        refreshStatus()
    }

    var isAuthenticated: Bool { gameModel.gameCenterManager.isAuthenticated }
    var session: MultiplayerSession { gameModel.gameCenterManager.multiplayerSession }

    func refreshStatus() {
        if session.isConnected {
            connectedPlayers = 1 + session.remotePlayers.count
            statusMessage = "Partie active — \(connectedPlayers) coureur(s)"
        } else if gameModel.gameCenterManager.isAuthenticated {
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
                guard let self else { return }
                self.isSearching = false
                switch result {
                case .success(let match):
                    self.gameModel.gameCenterManager.attachMatch(match)
                    self.refreshStatus()
                    self.statusMessage = "Partie trouvée ! Choisis un circuit."
                    self.gameModel.route = .worldSelect(.multiplayer)
                case .failure(let error):
                    self.statusMessage = error.localizedDescription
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
        gameModel.gameCenterManager.disconnectMultiplayer()
        gameModel.route = .mainMenu
    }
}
