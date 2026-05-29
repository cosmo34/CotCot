import Foundation

struct ChickenOwnership: Codable, Equatable {
    var chickenID: String
    var upgradeLevel: Int
    var isUnlocked: Bool
}

struct PlayerProgress: Codable, Equatable {
    var coins: Int
    var feathers: Int
    var selectedChickenID: String?
    var ownedChickens: [ChickenOwnership]
    var unlockedCircuitIDs: Set<String>
    var unlockedWorldIDs: Set<String>
    var earnedTrophyIDs: Set<String>
    var bestTimes: [String: TimeInterval]
    var totalRaces: Int
    var totalWins: Int
    var wormsUsed: Int

    static let initial = PlayerProgress(
        coins: 500,
        feathers: 0,
        selectedChickenID: "coco",
        ownedChickens: [
            ChickenOwnership(chickenID: "coco", upgradeLevel: 0, isUnlocked: true)
        ],
        unlockedCircuitIDs: ["farm-coop"],
        unlockedWorldIDs: ["farm"],
        earnedTrophyIDs: [],
        bestTimes: [:],
        totalRaces: 0,
        totalWins: 0,
        wormsUsed: 0
    )

    func ownership(for chickenID: String) -> ChickenOwnership? {
        ownedChickens.first { $0.chickenID == chickenID }
    }

    func isCircuitUnlocked(_ circuitID: String) -> Bool {
        unlockedCircuitIDs.contains(circuitID)
    }

    func isWorldUnlocked(_ worldID: String) -> Bool {
        unlockedWorldIDs.contains(worldID)
    }
}
