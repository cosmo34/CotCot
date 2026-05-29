import Foundation

enum CircuitDifficulty: String, Codable, CaseIterable {
    case easy, medium, hard, expert

    var title: String {
        switch self {
        case .easy: "Facile"
        case .medium: "Moyen"
        case .hard: "Difficile"
        case .expert: "Expert"
        }
    }

    var lapCount: Int {
        switch self {
        case .easy: 2
        case .medium: 3
        case .hard: 3
        case .expert: 4
        }
    }
}

struct Circuit: Identifiable, Codable, Equatable {
    let id: String
    let worldID: String
    let name: String
    let emoji: String
    let difficulty: CircuitDifficulty
    let lengthMeters: Int
    let unlockRequirement: String?
    let competitionTrophyID: String?
    let trackLayout: TrackLayout
}

/// Description procédurale d'un circuit (tuiles blocky style Minecraft).
struct TrackLayout: Codable, Equatable {
    let tileSize: Int
    let path: [TrackPoint]
    let itemBoxPositions: [TrackPoint]
    let hazardPositions: [TrackPoint]
}

struct TrackPoint: Codable, Equatable {
    let x: Int
    let y: Int
}
