import SwiftUI

struct MultiplayerLobbyView: View {
    @ObservedObject var viewModel: MultiplayerViewModel

    var body: some View {
        VStack(spacing: 24) {
            ScreenHeader(
                title: "Multijoueur",
                subtitle: viewModel.isSimulator ? "Mode simulateur" : "Game Center",
                onBack: viewModel.back
            )
            .padding(.horizontal, 24)

            SimulatorBanner()

            BlockCard {
                VStack(spacing: 16) {
                    Image(systemName: viewModel.isAuthenticated ? "checkmark.circle.fill" : "gamecontroller.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(viewModel.isAuthenticated ? .green : .orange)
                    Text(viewModel.statusMessage)
                        .multilineTextAlignment(.center)
                        .font(CotCotTheme.bodyFont)
                }
            }
            .padding(.horizontal, 24)

            VStack(spacing: 12) {
                if viewModel.isSimulator {
                    CotCotButton(
                        title: "Course simulateur (recommandé)",
                        icon: "desktopcomputer",
                        color: .blue,
                        action: viewModel.startSimulatorMultiplayer
                    )
                    CotCotButton(
                        title: "Course rapide Poulailler",
                        icon: "bolt.fill",
                        color: .orange,
                        action: viewModel.quickRace
                    )
                } else {
                    if !viewModel.isAuthenticated {
                        CotCotButton(title: "Se connecter", icon: "person.crop.circle", color: .blue, action: viewModel.authenticate)
                    }
                    CotCotButton(
                        title: viewModel.isSearching ? "Recherche..." : "Trouver une partie",
                        icon: "antenna.radiowaves.left.and.right",
                        color: .green,
                        action: viewModel.findMatch
                    )
                    .disabled(viewModel.isSearching)
                    CotCotButton(title: "Course rapide locale", icon: "bolt.fill", color: .orange, action: viewModel.quickRace)
                }
            }
            .padding(.horizontal, 32)

            if viewModel.isSimulator {
                Text("Contrôles : clic souris ou flèches / ZQSD · Espace = objet")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }

            Spacer()
        }
        .padding(.top, 24)
    }
}
