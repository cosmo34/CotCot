import SwiftUI
import UIKit

struct AppRouterView: View {
    @EnvironmentObject private var gameModel: GameModel

    var body: some View {
        ZStack {
            CotCotTheme.backgroundGradient
                .ignoresSafeArea()

            switch gameModel.route {
            case .mainMenu:
                MainMenuView(viewModel: gameModel.mainMenuVM)
            case .garage:
                GarageView(viewModel: gameModel.garageVM)
            case .worldSelect(let mode):
                WorldSelectView(viewModel: gameModel.worldSelectVM, mode: mode)
            case .circuitSelect(let world, let mode):
                CircuitSelectView(
                    world: world,
                    mode: mode,
                    progress: gameModel.progressStore.progress,
                    onSelect: { circuit in
                        gameModel.startRace(world: world, circuit: circuit, mode: mode)
                    },
                    onBack: { gameModel.route = .worldSelect(mode) }
                )
            case .race:
                RaceView(viewModel: gameModel.raceVM)
            case .raceResults(let result):
                RaceResultsView(result: result) {
                    gameModel.route = .mainMenu
                }
            case .competition:
                CompetitionView(viewModel: gameModel.competitionVM)
            case .multiplayerLobby:
                MultiplayerLobbyView(viewModel: gameModel.multiplayerVM)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: gameModel.route)
        .sheet(item: authSheetBinding) { wrapper in
            GameCenterAuthHostView(controller: wrapper.controller)
        }
        .sheet(isPresented: Binding(
            get: { gameModel.gameCenterManager.showSimulatorLeaderboard },
            set: { gameModel.gameCenterManager.showSimulatorLeaderboard = $0 }
        )) {
            SimulatorLeaderboardView()
        }
    }

    private var authSheetBinding: Binding<AuthControllerWrapper?> {
        Binding(
            get: {
                guard let vc = gameModel.gameCenterManager.pendingAuthViewController else { return nil }
                return AuthControllerWrapper(controller: vc)
            },
            set: { _ in
                gameModel.gameCenterManager.pendingAuthViewController = nil
            }
        )
    }
}

private struct AuthControllerWrapper: Identifiable {
    let id = UUID()
    let controller: UIViewController
}

private struct GameCenterAuthHostView: UIViewControllerRepresentable {
    let controller: UIViewController

    func makeUIViewController(context: Context) -> UIViewController { controller }
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}
