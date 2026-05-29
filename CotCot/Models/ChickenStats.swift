import Foundation

/// Statistiques de base d'une poule, modifiables via améliorations.
struct ChickenStats: Codable, Equatable {
    var speed: Double
    var acceleration: Double
    var handling: Double
    var weight: Double
    var luck: Double

    static let balanced = ChickenStats(
        speed: 5, acceleration: 5, handling: 5, weight: 5, luck: 5
    )

    func upgraded(level: Int) -> ChickenStats {
        let bonus = Double(level) * 0.4
        return ChickenStats(
            speed: min(10, speed + bonus),
            acceleration: min(10, acceleration + bonus * 0.8),
            handling: min(10, handling + bonus * 0.6),
            weight: weight,
            luck: min(10, luck + bonus * 0.3)
        )
    }

    var raceSpeedMultiplier: CGFloat {
        CGFloat(0.7 + speed / 12.0)
    }

    var raceAccelerationMultiplier: CGFloat {
        CGFloat(0.7 + acceleration / 12.0)
    }

    var raceTurnMultiplier: CGFloat {
        CGFloat(0.7 + handling / 12.0)
    }
}
