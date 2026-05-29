import SwiftUI

struct GarageView: View {
    @ObservedObject var viewModel: GarageViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ScreenHeader(title: "Garage", subtitle: "Collectionne et améliore tes poules", onBack: viewModel.back)

                HStack {
                    CurrencyBadge(icon: "🪙", value: viewModel.progress.coins, color: .yellow)
                    CurrencyBadge(icon: "🪶", value: viewModel.progress.feathers, color: .purple)
                }

                if let message = viewModel.message {
                    Text(message)
                        .font(.subheadline)
                        .foregroundStyle(.orange)
                }

                ForEach(viewModel.chickens) { chicken in
                    ChickenCardView(
                        chicken: chicken,
                        ownership: viewModel.ownership(for: chicken),
                        isSelected: viewModel.selectedChickenID == chicken.id,
                        onSelect: { viewModel.select(chicken) },
                        onUpgrade: viewModel.isUnlocked(chicken) ? { viewModel.upgrade(chicken) } : nil,
                        onUnlock: viewModel.isUnlocked(chicken) ? nil : { viewModel.unlock(chicken) }
                    )
                }
            }
            .padding(24)
        }
    }
}
