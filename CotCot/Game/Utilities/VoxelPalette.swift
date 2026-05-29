import SpriteKit
import UIKit

/// Palette de couleurs voxel par monde.
struct VoxelPalette {
    let trackPrimary: UIColor
    let trackSecondary: UIColor
    let grass: UIColor
    let border: UIColor
    let decoration: UIColor
    let sky: UIColor

    static func forWorld(_ worldID: String) -> VoxelPalette {
        switch worldID {
        case "forest":
            return VoxelPalette(
                trackPrimary: UIColor(hex: "#558B2F")!,
                trackSecondary: UIColor(hex: "#33691E")!,
                grass: UIColor(hex: "#1B5E20")!,
                border: UIColor(hex: "#4E342E")!,
                decoration: UIColor(hex: "#C62828")!,
                sky: UIColor(hex: "#B3E5FC")!
            )
        case "mountain":
            return VoxelPalette(
                trackPrimary: UIColor(hex: "#ECEFF1")!,
                trackSecondary: UIColor(hex: "#B0BEC5")!,
                grass: UIColor(hex: "#78909C")!,
                border: UIColor(hex: "#37474F")!,
                decoration: UIColor(hex: "#0288D1")!,
                sky: UIColor(hex: "#E1F5FE")!
            )
        case "desert":
            return VoxelPalette(
                trackPrimary: UIColor(hex: "#FFE082")!,
                trackSecondary: UIColor(hex: "#FFB74D")!,
                grass: UIColor(hex: "#FF8F00")!,
                border: UIColor(hex: "#BF360C")!,
                decoration: UIColor(hex: "#2E7D32")!,
                sky: UIColor(hex: "#FFF3E0")!
            )
        default:
            return VoxelPalette(
                trackPrimary: UIColor(hex: "#A1887F")!,
                trackSecondary: UIColor(hex: "#8D6E63")!,
                grass: UIColor(hex: "#7CB342")!,
                border: UIColor(hex: "#33691E")!,
                decoration: UIColor(hex: "#FDD835")!,
                sky: UIColor(hex: "#87CEEB")!
            )
        }
    }
}

extension UIColor {
    convenience init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        guard hexSanitized.count == 6, let int = UInt64(hexSanitized, radix: 16) else { return nil }
        let r = CGFloat((int >> 16) & 0xFF) / 255
        let g = CGFloat((int >> 8) & 0xFF) / 255
        let b = CGFloat(int & 0xFF) / 255
        self.init(red: r, green: g, blue: b, alpha: 1)
    }
}
