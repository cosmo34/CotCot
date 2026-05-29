import Foundation

/// Messages réseau échangés entre joueurs via GKMatch.
enum RaceNetworkMessage: Codable {
    case raceStart(hostTime: TimeInterval)
    case playerState(PlayerStatePayload)
    case powerUpUsed(PowerUpPayload)
    case raceFinished(FinishPayload)
    case itemBoxCollected(boxID: Int, playerID: String)

    struct PlayerStatePayload: Codable {
        let playerID: String
        let displayName: String
        let emoji: String
        let x: Float
        let y: Float
        let rotation: Float
        let lap: Int
        let scale: Float
    }

    struct PowerUpPayload: Codable {
        let playerID: String
        let kind: PowerUpKind
    }

    struct FinishPayload: Codable {
        let playerID: String
        let finishTime: TimeInterval
        let position: Int
    }

    static func encode(_ message: RaceNetworkMessage) -> Data? {
        try? JSONEncoder().encode(message)
    }

    static func decode(from data: Data) -> RaceNetworkMessage? {
        try? JSONDecoder().decode(RaceNetworkMessage.self, from: data)
    }
}

struct RemotePlayerState: Identifiable, Equatable {
    let id: String
    var displayName: String
    var emoji: String
    var position: CGPoint
    var rotation: CGFloat
    var lap: Int
    var scale: CGFloat
}
