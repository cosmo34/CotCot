import Foundation

/// Catalogue des poules jouables et collectionnables.
struct ChickenCatalog {
    let allChickens: [Chicken]

    init() {
        allChickens = [
            Chicken(
                id: "coco",
                name: "Coco",
                emoji: "🐔",
                description: "Poule équilibrée, parfaite pour débuter.",
                rarity: .common,
                baseStats: .balanced,
                unlockRequirement: nil,
                accentHex: "#F5A623"
            ),
            Chicken(
                id: "pepper",
                name: "Pepper",
                emoji: "🐓",
                description: "Vitesse max, virages un peu instables.",
                rarity: .rare,
                baseStats: ChickenStats(speed: 8, acceleration: 6, handling: 4, weight: 4, luck: 5),
                unlockRequirement: "Gagner 3 courses",
                accentHex: "#E74C3C"
            ),
            Chicken(
                id: "berta",
                name: "Berta",
                emoji: "🪶",
                description: "Lourde et stable, le ver dure plus longtemps.",
                rarity: .rare,
                baseStats: ChickenStats(speed: 4, acceleration: 5, handling: 6, weight: 9, luck: 4),
                unlockRequirement: "Utiliser 10 vers en course",
                accentHex: "#8E44AD"
            ),
            Chicken(
                id: "flash",
                name: "Flash",
                emoji: "⚡️",
                description: "Départ fulgurant, idéal pour les circuits techniques.",
                rarity: .epic,
                baseStats: ChickenStats(speed: 6, acceleration: 9, handling: 6, weight: 4, luck: 5),
                unlockRequirement: "Débloquer le monde Forêt",
                accentHex: "#3498DB"
            ),
            Chicken(
                id: "pixel",
                name: "Pixel",
                emoji: "🟫",
                description: "Style bloc Minecraft, stats polyvalentes.",
                rarity: .epic,
                baseStats: ChickenStats(speed: 6, acceleration: 6, handling: 7, weight: 5, luck: 6),
                unlockRequirement: "Collectionner 5 trophées",
                accentHex: "#27AE60"
            ),
            Chicken(
                id: "golden",
                name: "Dorée",
                emoji: "✨",
                description: "Légendaire — chance élevée sur les caisses à objets.",
                rarity: .legendary,
                baseStats: ChickenStats(speed: 7, acceleration: 7, handling: 7, weight: 6, luck: 10),
                unlockRequirement: "Terminer toutes les compétitions",
                accentHex: "#F1C40F"
            )
        ]
    }

    var starterChicken: Chicken { allChickens[0] }

    func chicken(id: String) -> Chicken? {
        allChickens.first { $0.id == id }
    }
}
