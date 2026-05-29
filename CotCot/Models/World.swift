import SwiftUI

struct World: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let subtitle: String
    let emoji: String
    let themeDescription: String
    let backgroundHex: String
    let accentHex: String
    let circuitIDs: [String]
    let unlockRequirement: String?

    var backgroundColor: Color { Color(hex: backgroundHex) ?? .green }
    var accentColor: Color { Color(hex: accentHex) ?? .yellow }
}
