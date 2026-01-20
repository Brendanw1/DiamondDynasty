import SwiftUI

struct TeamColorScheme {
    let primary: Color
    let secondary: Color

    var primaryText: Color {
        primary.contrastingTextColor
    }

    var secondaryText: Color {
        secondary.contrastingTextColor
    }

    var backgroundTint: Color {
        primary.opacity(0.05)
    }

    var cardBackground: Color {
        primary.opacity(0.08)
    }

    var accentButton: Color {
        secondary.luminance > 0.9 ? primary : secondary
    }

    var borderColor: Color {
        primary.opacity(0.2)
    }

    // MARK: - Default
    static let `default` = TeamColorScheme(
        primary: Color(hex: "#003087"),
        secondary: Color(hex: "#C8102E")
    )

    // MARK: - Preset Teams
    static let virginiatech = TeamColorScheme(
        primary: Color(hex: "#861F41"),
        secondary: Color(hex: "#E5751F")
    )

    static let unc = TeamColorScheme(
        primary: Color(hex: "#7BAFD4"),
        secondary: Color(hex: "#FFFFFF")
    )

    static let lsu = TeamColorScheme(
        primary: Color(hex: "#461D7C"),
        secondary: Color(hex: "#FDD023")
    )

    static let texas = TeamColorScheme(
        primary: Color(hex: "#BF5700"),
        secondary: Color(hex: "#FFFFFF")
    )

    static let vanderbilt = TeamColorScheme(
        primary: Color(hex: "#CFAE70"),
        secondary: Color(hex: "#000000")
    )

    static let florida = TeamColorScheme(
        primary: Color(hex: "#0021A5"),
        secondary: Color(hex: "#FA4616")
    )

    static let olemiss = TeamColorScheme(
        primary: Color(hex: "#CE1126"),
        secondary: Color(hex: "#14213D")
    )

    static let arkansas = TeamColorScheme(
        primary: Color(hex: "#9D2235"),
        secondary: Color(hex: "#FFFFFF")
    )

    static let tennessee = TeamColorScheme(
        primary: Color(hex: "#FF8200"),
        secondary: Color(hex: "#FFFFFF")
    )

    static let wakeForest = TeamColorScheme(
        primary: Color(hex: "#9E7E38"),
        secondary: Color(hex: "#000000")
    )
}
