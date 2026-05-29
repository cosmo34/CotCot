import SwiftUI

struct CompetitionView: View {
    @ObservedObject var viewModel: CompetitionViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ScreenHeader(
                    title: "Compétition",
                    subtitle: "Gagne des trophées pour débloquer circuits et mondes",
                    onBack: viewModel.back
                )

                ForEach(viewModel.circuits) { circuit in
                    let hasTrophy = viewModel.hasTrophy(for: circuit)
                    let canRace = viewModel.canRace(circuit)

                    BlockCard {
                        HStack {
                            Text(circuit.emoji).font(.largeTitle)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(circuit.name).font(.headline)
                                Text(circuit.difficulty.title)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if hasTrophy {
                                Label("Trophée", systemImage: "trophy.fill")
                                    .font(.caption.bold())
                                    .foregroundStyle(.orange)
                            } else if canRace {
                                Button("Coure !") {
                                    viewModel.startCompetition(on: circuit)
                                }
                                .buttonStyle(.borderedProminent)
                            } else {
                                Label("Verrouillé", systemImage: "lock.fill")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .padding(24)
        }
    }
}
