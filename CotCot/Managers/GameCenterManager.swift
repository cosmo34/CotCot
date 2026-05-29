import GameKit
import Foundation
import UIKit

enum GameCenterConfig {
    static let globalLeaderboard = "cotcot.leaderboard.global"
    static let circuitLeaderboardPrefix = "cotcot.leaderboard.circuit."

    static func circuitLeaderboardID(_ circuitID: String) -> String {
        circuitLeaderboardPrefix + circuitID
    }

    static let allLeaderboards: [String] = [
        globalLeaderboard,
        "cotcot.leaderboard.circuit.farm-coop",
        "cotcot.leaderboard.circuit.farm-barn",
        "cotcot.leaderboard.circuit.forest-mushroom",
        "cotcot.leaderboard.circuit.forest-river",
        "cotcot.leaderboard.circuit.mountain-ice",
        "cotcot.leaderboard.circuit.mountain-peak",
        "cotcot.leaderboard.circuit.desert-oasis",
        "cotcot.leaderboard.circuit.desert-dunes"
    ]
}

@MainActor
final class GameCenterManager: NSObject, ObservableObject {
    @Published private(set) var isAuthenticated = false
    @Published private(set) var localPlayerName: String?
    @Published var lastError: String?
    @Published var pendingAuthViewController: UIViewController?
    @Published var showSimulatorLeaderboard = false

    let multiplayerSession = MultiplayerSession()

    var usesSimulatorStub: Bool { SimulatorSupport.isRunningOnSimulator }

    override init() {
        super.init()
    }

    func authenticate() {
        if SimulatorSupport.isRunningOnSimulator {
            applySimulatorIdentity()
            return
        }

        GKLocalPlayer.local.authenticateHandler = { [weak self] viewController, error in
            Task { @MainActor in
                if let viewController {
                    self?.pendingAuthViewController = viewController
                    return
                }
                if let error {
                    self?.lastError = error.localizedDescription
                    self?.isAuthenticated = false
                    return
                }
                self?.pendingAuthViewController = nil
                self?.isAuthenticated = GKLocalPlayer.local.isAuthenticated
                self?.localPlayerName = GKLocalPlayer.local.displayName
            }
        }
    }

    private func applySimulatorIdentity() {
        pendingAuthViewController = nil
        isAuthenticated = true
        localPlayerName = "Joueur Simulateur"
        lastError = nil
    }

    func submitScore(_ score: Int, for circuitID: String) {
        if SimulatorSupport.isRunningOnSimulator { return }
        guard GKLocalPlayer.local.isAuthenticated else { return }
        let ids = [GameCenterConfig.globalLeaderboard, GameCenterConfig.circuitLeaderboardID(circuitID)]
        GKLeaderboard.submitScore(score, context: 0, player: GKLocalPlayer.local, leaderboardIDs: ids) { error in
            if let error {
                Task { @MainActor in self.lastError = error.localizedDescription }
            }
        }
    }

    func showLeaderboard() {
        if SimulatorSupport.isRunningOnSimulator {
            showSimulatorLeaderboard = true
            return
        }
        guard GKLocalPlayer.local.isAuthenticated else {
            authenticate()
            return
        }
        let controller = GKGameCenterViewController(
            leaderboardID: GameCenterConfig.globalLeaderboard,
            playerScope: .global,
            timeScope: .allTime
        )
        controller.gameCenterDelegate = self
        presentGameCenterUI(controller)
    }

    func showAchievements() {
        if SimulatorSupport.isRunningOnSimulator { return }
        guard GKLocalPlayer.local.isAuthenticated else { return }
        let controller = GKGameCenterViewController(state: .achievements)
        controller.gameCenterDelegate = self
        presentGameCenterUI(controller)
    }

    func findMatch(completion: @escaping (Result<GKMatch, Error>) -> Void) {
        if SimulatorSupport.isRunningOnSimulator {
            multiplayerSession.activateSimulatorMode()
            completion(.failure(GameCenterError.simulatorMatch))
            return
        }
        guard GKLocalPlayer.local.isAuthenticated else {
            completion(.failure(GameCenterError.notAuthenticated))
            return
        }
        let request = GKMatchRequest()
        request.minPlayers = 2
        request.maxPlayers = 4
        request.inviteMessage = "Rejoins ma course Cot Cot ! 🐔"
        let matchmaker = GKMatchmakerViewController(matchRequest: request)
        matchmaker?.matchmakerDelegate = MatchmakerDelegate.shared
        MatchmakerDelegate.shared.onComplete = completion
        if let matchmaker { presentGameCenterUI(matchmaker) }
    }

    func attachMatch(_ match: GKMatch) {
        multiplayerSession.attach(match: match)
    }

    func disconnectMultiplayer() {
        multiplayerSession.disconnect()
    }

    private func presentGameCenterUI(_ controller: UIViewController) {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let root = scene.windows.first?.rootViewController
        else { return }
        root.present(controller, animated: true)
    }
}

enum GameCenterError: LocalizedError {
    case notAuthenticated
    case matchCancelled
    case simulatorMatch

    var errorDescription: String? {
        switch self {
        case .notAuthenticated: "Connecte-toi à Game Center pour jouer en ligne."
        case .matchCancelled: "Recherche de partie annulée."
        case .simulatorMatch: "Partie simulateur démarrée."
        }
    }
}

extension GameCenterManager: GKGameCenterControllerDelegate {
    nonisolated func gameCenterViewControllerDidFinish(_ gameCenterViewController: GKGameCenterViewController) {
        gameCenterViewController.dismiss(animated: true)
    }
}

private final class MatchmakerDelegate: NSObject, GKMatchmakerViewControllerDelegate {
    static let shared = MatchmakerDelegate()
    var onComplete: ((Result<GKMatch, Error>) -> Void)?

    func matchmakerViewControllerWasCancelled(_ viewController: GKMatchmakerViewController) {
        viewController.dismiss(animated: true)
        onComplete?(.failure(GameCenterError.matchCancelled))
    }

    func matchmakerViewController(_ viewController: GKMatchmakerViewController, didFailWithError error: Error) {
        viewController.dismiss(animated: true)
        onComplete?(.failure(error))
    }

    func matchmakerViewController(_ viewController: GKMatchmakerViewController, didFind match: GKMatch) {
        viewController.dismiss(animated: true)
        onComplete?(.success(match))
    }
}
