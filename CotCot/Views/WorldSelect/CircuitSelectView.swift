import SwiftUI

struct CircuitSelectView: View {
    let world: World
    let mode: GameMode
    let progress: PlayerProgress
    let onSelect: (Circuit) -> Void
    let onBack: () -> Void

    private let catalog = CircuitCatalog()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ScreenHeader(
                    title: world.name,
                    subtitle: "Choisis un circuit",
                    onBack: onBack
                )

                ForEach(catalog.circuits(for: world.id)) { circuit in
                    let unlocked = progress.isCircuitUnlocked(circuit.id)
                    Button {
                        if unlocked { onSelect(circuit) }
                    } label: {
                        BlockCard {
                            HStack {
                                Text(circuit.emoji).font(.largeTitle)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(circuit.name).font(.headline)
                                    Text("\(circuit.difficulty.title) · \(circuit.lengthMeters) m · \(circuit.difficulty.lapCount) tours")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    if !unlocked, let req = circuit.unlockRequirement {
                                        Label(req, systemImage: "lock.fill")
                                            .font(.caption2)
                                            .foregroundStyle(.orange)
                                    }
                                }
                                Spacer()
                                if unlocked {
                                    Image(systemName: "play.circle.fill")
                                        .font(.title)
                                        .foregroundStyle(world.accentColor)
                                }
                            }
                        }
                        .opacity(unlocked ? 1 : 0.5)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(24)
        }
    }
}
