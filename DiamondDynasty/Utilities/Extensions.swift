import Foundation
import SwiftUI

// MARK: - Color Extensions
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }

    var luminance: Double {
        let components = UIColor(self).cgColor.components ?? [0, 0, 0]
        let r = components[0]
        let g = components.count > 1 ? components[1] : r
        let b = components.count > 2 ? components[2] : r
        return 0.299 * r + 0.587 * g + 0.114 * b
    }

    var contrastingTextColor: Color {
        luminance > 0.5 ? .black : .white
    }
}

// MARK: - Double Extensions
extension Double {
    func formatted(decimals: Int) -> String {
        String(format: "%.\(decimals)f", self)
    }

    var battingAverageFormatted: String {
        if self >= 1.0 {
            return String(format: "%.3f", self)
        }
        return String(format: ".%03d", Int(self * 1000))
    }

    var eraFormatted: String {
        String(format: "%.2f", self)
    }

    func clamped(to range: ClosedRange<Double>) -> Double {
        min(max(self, range.lowerBound), range.upperBound)
    }
}

// MARK: - Int Extensions
extension Int {
    func clamped(to range: ClosedRange<Int>) -> Int {
        Swift.min(Swift.max(self, range.lowerBound), range.upperBound)
    }

    var ratingGrade: String {
        switch self {
        case 80...: return "A+"
        case 75..<80: return "A"
        case 70..<75: return "A-"
        case 65..<70: return "B+"
        case 60..<65: return "B"
        case 55..<60: return "B-"
        case 50..<55: return "C+"
        case 45..<50: return "C"
        case 40..<45: return "C-"
        case 35..<40: return "D"
        default: return "F"
        }
    }

    var ratingColor: Color {
        switch self {
        case 80...: return .green
        case 65..<80: return .blue
        case 50..<65: return .orange
        case 35..<50: return .red
        default: return .gray
        }
    }
}

// MARK: - Array Extensions
extension Array where Element: Numeric {
    func sum() -> Element {
        reduce(0, +)
    }
}

extension Array where Element == Double {
    func average() -> Double {
        isEmpty ? 0 : sum() / Double(count)
    }
}

extension Array where Element == Int {
    func average() -> Double {
        isEmpty ? 0 : Double(sum()) / Double(count)
    }
}

extension Array {
    func weightedRandomSelect(weights: [Double]) -> Element? {
        guard !isEmpty, weights.count == count else { return randomElement() }

        let totalWeight = weights.reduce(0, +)
        guard totalWeight > 0 else { return randomElement() }

        var random = Double.random(in: 0..<totalWeight)

        for (index, weight) in weights.enumerated() {
            random -= weight
            if random < 0 {
                return self[index]
            }
        }

        return last
    }
}

// MARK: - String Extensions
extension String {
    var initials: String {
        let components = self.components(separatedBy: " ")
        return components.compactMap { $0.first }.map { String($0) }.joined()
    }
}

// MARK: - Date Extensions
extension Date {
    var formatted: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: self)
    }

    var shortFormatted: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: self)
    }

    var dayOfWeek: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter.string(from: self)
    }
}

// MARK: - View Extensions
extension View {
    func teamHeaderStyle(color: Color) -> some View {
        self
            .padding()
            .frame(maxWidth: .infinity)
            .background(color)
            .foregroundColor(color.contrastingTextColor)
    }
}

// MARK: - Height Formatting
func formatHeight(_ inches: Int) -> String {
    let feet = inches / 12
    let remainingInches = inches % 12
    return "\(feet)'\(remainingInches)\""
}

// MARK: - Innings Pitched Formatting
func formatInningsPitched(_ thirds: Int) -> String {
    let fullInnings = thirds / 3
    let remainder = thirds % 3
    if remainder == 0 {
        return "\(fullInnings).0"
    }
    return "\(fullInnings).\(remainder)"
}
