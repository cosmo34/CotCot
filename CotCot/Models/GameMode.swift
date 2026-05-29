import Foundation

enum GameMode: String, Codable, CaseIterable, Identifiable {
    case solo
    case competition
    case multiplayer

    var id: String { rawValue }

    var title: String {
        switch self {
        case .solo: "Course libre"
        case .competition: "Compétition"
        case .multiplayer: "Multijoueur"
        }
    }

    var subtitle: String {
        switch self {
        case .solo: "Entraîne-toi et découvre les circuits"
        case .competition: "Gagne des trophées et débloque des pistes"
        case .multiplayer: "Affronte tes amis via Game Center"
        }
    }

    var systemImage: String {
        switch self {
        case .solo: "flag.checkered"
        case .competition: "trophy.fill"
        case .multiplayer: "person.3.fill"
        }
    }
}
