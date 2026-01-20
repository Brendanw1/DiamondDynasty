import SwiftUI

enum AppColors {
    // Base backgrounds
    static let lightBackground = Color(hex: "#FAF8F5")
    static let darkBackground = Color(hex: "#1C1C1E")

    // Semantic colors
    static let success = Color(hex: "#34C759")
    static let warning = Color(hex: "#FF9500")
    static let negative = Color(hex: "#FF3B30")
    static let neutral = Color.gray

    // Rating colors
    static func ratingColor(for value: Int) -> Color {
        switch value {
        case 80...99:
            return Color(hex: "#34C759")      // Elite
        case 70..<80:
            return Color(hex: "#30D158")      // Great
        case 60..<70:
            return Color(hex: "#5AC8FA")       // Good
        case 50..<60:
            return Color(hex: "#FFD60A")     // Average
        case 40..<50:
            return Color(hex: "#FF9F0A")     // Below Average
        default:
            return Color(hex: "#FF453A")        // Poor
        }
    }

    // Star rating colors
    static let starFilled = Color(hex: "#FFD700")
    static let starEmpty = Color.gray.opacity(0.3)

    // Card styling
    static let cardShadow = Color.black.opacity(0.08)
    static let cardBorder = Color.gray.opacity(0.2)
}

// MARK: - Dynamic Background
struct DynamicBackground: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.teamColors) var teamColors

    var body: some View {
        ZStack {
            colorScheme == .dark ? AppColors.darkBackground : AppColors.lightBackground
            teamColors.backgroundTint
        }
        .ignoresSafeArea()
    }
}
