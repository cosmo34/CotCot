import SwiftUI

enum ChickenRarity: String, Codable, CaseIterable {
    case common, rare, epic, legendary

    var title: String {
        switch self {
        case .common: "Commune"
        case .rare: "Rare"
        case .epic: "Épique"
        case .legendary: "Légendaire"
        }
    }

    var color: Color {
        switch self {
        case .common: .gray
        case .rare: .blue
        case .epic: .purple
        case .legendary: .orange
        }
    }
}

struct Chicken: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let emoji: String
    let description: String
    let rarity: ChickenRarity
    let baseStats: ChickenStats
    let unlockRequirement: String?
    let accentHex: String

    var accentColor: Color { Color(hex: accentHex) ?? .orange }

    func stats(at upgradeLevel: Int) -> ChickenStats {
        baseStats.upgraded(level: upgradeLevel)
    }
}
