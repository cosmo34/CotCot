import SwiftUI

enum CotCotTheme {
    static let backgroundGradient = LinearGradient(
        colors: [Color(hex: "#87CEEB") ?? .blue, Color(hex: "#FFF8E1") ?? .yellow],
        startPoint: .top,
        endPoint: .bottom
    )

    static let cardBackground = Color.white.opacity(0.92)
    static let blockShadow = Color.black.opacity(0.18)
    static let titleFont = Font.system(.largeTitle, design: .rounded).weight(.heavy)
    static let headlineFont = Font.system(.title2, design: .rounded).weight(.bold)
    static let bodyFont = Font.system(.body, design: .rounded)
}
