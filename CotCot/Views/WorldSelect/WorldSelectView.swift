import SwiftUI

struct WorldSelectView: View {
    @ObservedObject var viewModel: WorldSelectViewModel
    let mode: GameMode

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ScreenHeader(
                    title: "Mondes",
                    subtitle: mode.title,
                    onBack: viewModel.back
                )

                ForEach(viewModel.worlds) { world in
                    let unlocked = viewModel.isUnlocked(world)
                    Button {
                        if unlocked { viewModel.select(world, mode: mode) }
                    } label: {
                        BlockCard {
                            HStack(spacing: 16) {
                                Text(world.emoji).font(.system(size: 44))
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(world.name).font(CotCotTheme.headlineFont)
                                    Text(world.subtitle).font(.subheadline).foregroundStyle(.secondary)
                                    if !unlocked, let req = world.unlockRequirement {
                                        Label(req, systemImage: "lock.fill")
                                            .font(.caption)
                                            .foregroundStyle(.orange)
                                    }
                                }
                                Spacer()
                                if unlocked {
                                    Image(systemName: "chevron.right.circle.fill")
                                        .font(.title2)
                                }
                            }
                        }
                        .opacity(unlocked ? 1 : 0.55)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(24)
        }
    }
}
