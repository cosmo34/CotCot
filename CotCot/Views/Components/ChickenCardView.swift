import SwiftUI

struct ChickenCardView: View {
    let chicken: Chicken
    let ownership: ChickenOwnership?
    let isSelected: Bool
    let onSelect: () -> Void
    let onUpgrade: (() -> Void)?
    let onUnlock: (() -> Void)?

    var body: some View {
        BlockCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(chicken.emoji).font(.system(size: 48))
                    VStack(alignment: .leading) {
                        Text(chicken.name).font(CotCotTheme.headlineFont)
                        Text(chicken.rarity.title)
                            .font(.caption.bold())
                            .foregroundStyle(chicken.rarity.color)
                    }
                    Spacer()
                    if isSelected {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundStyle(chicken.accentColor)
                            .font(.title2)
                    }
                }

                Text(chicken.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                if let ownership, ownership.isUnlocked {
                    StatBarsView(stats: chicken.stats(at: ownership.upgradeLevel))
                    HStack {
                        Text("Niv. \(ownership.upgradeLevel)")
                            .font(.caption.bold())
                        Spacer()
                        if let onUpgrade {
                            Button("Améliorer", action: onUpgrade)
                                .buttonStyle(.borderedProminent)
                                .tint(chicken.accentColor)
                        }
                        Button("Choisir", action: onSelect)
                            .buttonStyle(.bordered)
                    }
                } else {
                    if let requirement = chicken.unlockRequirement {
                        Text(requirement)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if let onUnlock {
                        Button("Débloquer", action: onUnlock)
                            .buttonStyle(.borderedProminent)
                            .tint(chicken.accentColor)
                    }
                }
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(isSelected ? chicken.accentColor : .clear, lineWidth: 3)
        )
    }
}

struct StatBarsView: View {
    let stats: ChickenStats

    var body: some View {
        VStack(spacing: 6) {
            statRow("Vitesse", value: stats.speed)
            statRow("Accél.", value: stats.acceleration)
            statRow("Virage", value: stats.handling)
            statRow("Chance", value: stats.luck)
        }
    }

    private func statRow(_ label: String, value: Double) -> some View {
        HStack {
            Text(label).font(.caption2).frame(width: 52, alignment: .leading)
            GeometryReader { geo in
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.orange.opacity(0.25))
                    .overlay(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.orange)
                            .frame(width: geo.size.width * value / 10)
                    }
            }
            .frame(height: 8)
        }
    }
}
