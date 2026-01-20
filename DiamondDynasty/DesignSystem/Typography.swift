import SwiftUI

enum AppTypography {
    // Headers: Athletic/block feel
    static let headerFont = Font.system(.title, design: .rounded, weight: .heavy)
    static let headerLarge = Font.system(.largeTitle, design: .rounded, weight: .heavy)
    static let headerSmall = Font.system(.title3, design: .rounded, weight: .bold)

    // Scoreboard numbers
    static let scoreboardFont = Font.system(.largeTitle, design: .monospaced, weight: .bold)
    static let scoreboardLarge = Font.system(size: 48, weight: .bold, design: .monospaced)
    static let scoreboardSmall = Font.system(.title2, design: .monospaced, weight: .bold)

    // Stats display
    static let statsFont = Font.system(.body, design: .monospaced)
    static let statsSmall = Font.system(.caption, design: .monospaced)
    static let statsLarge = Font.system(.title3, design: .monospaced, weight: .semibold)

    // Body text
    static let bodyFont = Font.system(.body)
    static let bodyBold = Font.system(.body, weight: .semibold)
    static let bodySmall = Font.system(.subheadline)

    // Captions
    static let captionFont = Font.system(.caption)
    static let captionBold = Font.system(.caption, weight: .semibold)

    // Player names
    static let playerName = Font.system(.headline, design: .rounded, weight: .bold)
    static let playerNameLarge = Font.system(.title2, design: .rounded, weight: .bold)

    // Position/Jersey
    static let jerseyNumber = Font.system(.title, design: .monospaced, weight: .bold)
    static let positionLabel = Font.system(.caption, design: .rounded, weight: .semibold)
}

// MARK: - View Modifier for Typography
struct AppFontModifier: ViewModifier {
    let font: Font

    func body(content: Content) -> some View {
        content.font(font)
    }
}

extension View {
    func appFont(_ font: Font) -> some View {
        modifier(AppFontModifier(font: font))
    }
}
