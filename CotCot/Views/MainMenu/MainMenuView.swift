import SwiftUI

struct MainMenuView: View {
    @ObservedObject var viewModel: MainMenuViewModel

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            VStack(spacing: 8) {
                Text("🐔")
                    .font(.system(size: 80))
                Text("Cot Cot")
                    .font(.system(size: 56, weight: .heavy, design: .rounded))
                    .foregroundStyle(.orange)
                Text("Course de poules blocky")
                    .font(CotCotTheme.bodyFont)
                    .foregroundStyle(.secondary)
                SimulatorBanner()
            }

            if let chicken = viewModel.selectedChicken {
                BlockCard {
                    HStack {
                        Text(chicken.emoji).font(.largeTitle)
                        VStack(alignment: .leading) {
                            Text("Poule active")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(chicken.name)
                                .font(.headline)
                        }
                        Spacer()
                        CurrencyBadge(icon: "🪙", value: viewModel.coins, color: .yellow)
                        CurrencyBadge(icon: "🪶", value: viewModel.feathers, color: .purple)
                    }
                }
                .padding(.horizontal, 24)
            }

            VStack(spacing: 12) {
                if SimulatorSupport.isRunningOnSimulator {
                    CotCotButton(
                        title: "▶ JOUER MAINTENANT",
                        icon: "play.fill",
                        color: .green,
                        action: viewModel.playNow
                    )
                }
                CotCotButton(title: "Course libre", icon: "flag.checkered", color: .green, action: viewModel.playSolo)
                CotCotButton(title: "Compétition", icon: "trophy.fill", color: .orange, action: viewModel.playCompetition)
                CotCotButton(title: "Multijoueur", icon: "person.3.fill", color: .blue, action: viewModel.playMultiplayer)
                CotCotButton(title: "Garage", icon: "wrench.and.screwdriver.fill", color: .brown, action: viewModel.openGarage)
                CotCotButton(title: "Classement", icon: "chart.bar.fill", color: .purple, action: viewModel.showLeaderboard)
                CotCotButton(title: "Succès", icon: "star.fill", color: .pink, action: viewModel.showAchievements)
            }
            .padding(.horizontal, 32)

            Text("Bonjour \(viewModel.playerName) !")
                .font(.footnote)
                .foregroundStyle(.secondary)

            Spacer()
        }
    }
}
