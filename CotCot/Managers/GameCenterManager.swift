import GameKit
import Foundation
import UIKit

@MainActor
final class GameCenterManager: NSObject, ObservableObject {
    @Published private(set) var isAuthenticated = false
    @Published private(set) var localPlayerName: String?
    @Published var lastError: String?

    private let leaderboardID = "cotcot.leaderboard.global"

    override init() {
        super.init()
    }

    func authenticate() {
        GKLocalPlayer.local.authenticateHandler = { [weak self] viewController, error in
            Task { @MainActor in
                if let error {
                    self?.lastError = error.localizedDescription
                    self?.isAuthenticated = false
                    return
                }
                if viewController != nil {
                    // Présentation gérée par la vue via GameCenterAuthView si besoin
                    return
                }
                self?.isAuthenticated = GKLocalPlayer.local.isAuthenticated
                self?.localPlayerName = GKLocalPlayer.local.displayName
            }
        }
    }

    func submitScore(_ score: Int, for circuitID: String) {
        guard GKLocalPlayer.local.isAuthenticated else { return }
        GKLeaderboard.submitScore(
            score,
            context: 0,
            player: GKLocalPlayer.local,
            leaderboardIDs: [leaderboardID]
        ) { error in
            if let error {
                Task { @MainActor in
                    self.lastError = error.localizedDescription
                }
            }
        }
    }

    func showLeaderboard() {
        guard GKLocalPlayer.local.isAuthenticated else {
            authenticate()
            return
        }
        let controller = GKGameCenterViewController(leaderboardID: leaderboardID, playerScope: .global, timeScope: .allTime)
        controller.gameCenterDelegate = self
        presentGameCenterUI(controller)
    }

    func showAchievements() {
        guard GKLocalPlayer.local.isAuthenticated else { return }
        let controller = GKGameCenterViewController(state: .achievements)
        controller.gameCenterDelegate = self
        presentGameCenterUI(controller)
    }

    func findMatch(completion: @escaping (Result<Void, Error>) -> Void) {
        guard GKLocalPlayer.local.isAuthenticated else {
            completion(.failure(GameCenterError.notAuthenticated))
            return
        }
        let request = GKMatchRequest()
        request.minPlayers = 2
        request.maxPlayers = 4
        request.inviteMessage = "Rejoins ma course Cot Cot !"
        let matchmaker = GKMatchmakerViewController(matchRequest: request)
        matchmaker?.matchmakerDelegate = MatchmakerDelegate.shared
        MatchmakerDelegate.shared.onComplete = completion
        if let matchmaker {
            presentGameCenterUI(matchmaker)
        }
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

    var errorDescription: String? {
        switch self {
        case .notAuthenticated: "Connecte-toi à Game Center pour jouer en ligne."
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
    var onComplete: ((Result<Void, Error>) -> Void)?

    func matchmakerViewControllerWasCancelled(_ viewController: GKMatchmakerViewController) {
        viewController.dismiss(animated: true)
        onComplete?(.failure(GameCenterError.notAuthenticated))
    }

    func matchmakerViewController(_ viewController: GKMatchmakerViewController, didFailWithError error: Error) {
        viewController.dismiss(animated: true)
        onComplete?(.failure(error))
    }

    func matchmakerViewController(_ viewController: GKMatchmakerViewController, didFind match: GKMatch) {
        viewController.dismiss(animated: true)
        onComplete?(.success(()))
    }
}
