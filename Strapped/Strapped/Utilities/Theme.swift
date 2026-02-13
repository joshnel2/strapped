import SwiftUI

// MARK: - Strapped Color Palette
extension Color {
    // Primary green — traffic light green
    static let strappedGreen = Color(red: 0.0, green: 0.85, blue: 0.35)
    static let strappedGreenDark = Color(red: 0.0, green: 0.65, blue: 0.25)
    static let strappedGreenLight = Color(red: 0.3, green: 1.0, blue: 0.55)

    // Backgrounds
    static let strappedBlack = Color(red: 0.06, green: 0.06, blue: 0.08)
    static let strappedDarkGray = Color(red: 0.12, green: 0.12, blue: 0.14)
    static let strappedCardBg = Color(red: 0.15, green: 0.15, blue: 0.17)

    // Text
    static let strappedWhite = Color.white
    static let strappedGray = Color(red: 0.6, green: 0.6, blue: 0.62)
    static let strappedLightGray = Color(red: 0.85, green: 0.85, blue: 0.87)

    // Accent
    static let strappedRed = Color(red: 1.0, green: 0.3, blue: 0.3)
    static let strappedYellow = Color(red: 1.0, green: 0.85, blue: 0.2)
    static let strappedBlue = Color(red: 0.3, green: 0.6, blue: 1.0)
}

// MARK: - Strapped Typography
struct StrappedFont {
    static func bold(_ size: CGFloat) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }

    static func semibold(_ size: CGFloat) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }

    static func medium(_ size: CGFloat) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }

    static func regular(_ size: CGFloat) -> Font {
        .system(size: size, weight: .regular, design: .rounded)
    }

    // Presets
    static let largeTitle = bold(34)
    static let title = bold(28)
    static let title2 = semibold(22)
    static let title3 = semibold(20)
    static let headline = semibold(17)
    static let body = regular(17)
    static let callout = regular(16)
    static let subheadline = regular(15)
    static let footnote = regular(13)
    static let caption = regular(12)
}

// MARK: - Strapped Spacing
struct StrappedSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
}

// MARK: - Strapped Corner Radius
struct StrappedRadius {
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 24
    static let full: CGFloat = 100
}
