import Foundation

enum PowerUpKind: String, Codable, CaseIterable, Identifiable {
    case seed
    case worm
    case egg
    case feather
    case corn

    var id: String { rawValue }

    var title: String {
        switch self {
        case .seed: "Graine turbo"
        case .worm: "Ver géant"
        case .egg: "Œuf lanceur"
        case .feather: "Plume bouclier"
        case .corn: "Maïs aimant"
        }
    }

    var emoji: String {
        switch self {
        case .seed: "🌾"
        case .worm: "🪱"
        case .egg: "🥚"
        case .feather: "🪶"
        case .corn: "🌽"
        }
    }

    var description: String {
        switch self {
        case .seed: "Boost de vitesse pendant 3 secondes"
        case .worm: "Ta poule grossit et repousse les adversaires"
        case .egg: "Lance un projectile devant toi"
        case .feather: "Bouclier temporaire contre les attaques"
        case .corn: "Attire les objets sur la piste"
        }
    }

    var duration: TimeInterval {
        switch self {
        case .seed: 3.0
        case .worm: 4.0
        case .egg: 0
        case .feather: 5.0
        case .corn: 4.0
        }
    }
}

struct ActivePowerUp: Equatable {
    let kind: PowerUpKind
    let activatedAt: Date

    var isExpired: Bool {
        kind.duration > 0 && Date().timeIntervalSince(activatedAt) > kind.duration
    }
}
