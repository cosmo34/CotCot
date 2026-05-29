import SwiftUI

struct SimulatorBanner: View {
    var body: some View {
        if SimulatorSupport.isRunningOnSimulator {
            HStack(spacing: 8) {
                Image(systemName: "desktopcomputer")
                Text("Mode simulateur — Game Center désactivé, contrôles clavier OK")
                    .font(.caption.bold())
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Color.blue.gradient, in: Capsule())
            .shadow(radius: 2)
        }
    }
}

struct SimulatorLeaderboardView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("Classement démo (simulateur)") {
                    leaderboardRow(1, "Joueur Simulateur", 4200)
                    leaderboardRow(2, "Poule Bot 1", 3800)
                    leaderboardRow(3, "Cluck Norris", 3500)
                    leaderboardRow(4, "Eggbert", 3100)
                }
                Section {
                    Text("Le vrai classement Game Center est disponible sur un appareil réel.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Classement")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("OK") { dismiss() }
                }
            }
        }
    }

    private func leaderboardRow(_ rank: Int, _ name: String, _ score: Int) -> some View {
        HStack {
            Text("#\(rank)").font(.headline.monospacedDigit()).frame(width: 36)
            Text("🐔")
            Text(name)
            Spacer()
            Text("\(score)").font(.subheadline.monospacedDigit())
        }
    }
}
