import SwiftUI
import UIKit

enum GameConstants {
    static let maxUpgradeLevel = 10
    static let itemBoxRespawnSeconds: TimeInterval = 4
    static let seedBoostMultiplier: CGFloat = 1.6
    static let wormScaleMultiplier: CGFloat = 1.8
    static let defaultLapCount = 3
}

extension Color {
    init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        guard hexSanitized.count == 6,
              let int = UInt64(hexSanitized, radix: 16)
        else { return nil }
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8) & 0xFF) / 255
        let b = Double(int & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }

    var uiColor: UIColor { UIColor(self) }
}

extension TimeInterval {
    var raceFormatted: String {
        let minutes = Int(self) / 60
        let seconds = Int(self) % 60
        let millis = Int((self.truncatingRemainder(dividingBy: 1)) * 100)
        return String(format: "%d:%02d.%02d", minutes, seconds, millis)
    }
}
