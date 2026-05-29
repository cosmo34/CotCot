import Foundation

struct RaceParticipantResult: Identifiable, Equatable {
    let id: String
    let name: String
    let emoji: String
    let position: Int
    let finishTime: TimeInterval
    let isPlayer: Bool
}

struct RaceResult: Equatable {
    let circuitID: String
    let worldID: String
    let mode: GameMode
    let position: Int
    let finishTime: TimeInterval
    let participants: [RaceParticipantResult]
    let coinsEarned: Int
    let feathersEarned: Int
    let unlockedCircuitID: String?
    let earnedTrophyID: String?

    var isWin: Bool { position == 1 }

    var totalScore: Int {
        let base = max(0, 1000 - Int(finishTime * 10))
        let positionBonus = max(0, (5 - position) * 200)
        return base + positionBonus
    }
}
