import SwiftUI

// MARK: - Card Style
struct CardStyle: ViewModifier {
    @Environment(\.teamColors) var teamColors

    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(teamColors.cardBackground)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(teamColors.borderColor, lineWidth: 1)
            )
            .shadow(color: AppColors.cardShadow, radius: 8, x: 0, y: 2)
    }
}

extension View {
    func cardStyle() -> some View {
        modifier(CardStyle())
    }
}

// MARK: - Primary Button Style
struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.teamColors) var teamColors
    @Environment(\.isEnabled) var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTypography.bodyBold)
            .foregroundColor(teamColors.accentButton.contrastingTextColor)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(isEnabled ? teamColors.accentButton : Color.gray)
            .cornerRadius(10)
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primary: PrimaryButtonStyle { PrimaryButtonStyle() }
}

// MARK: - Secondary Button Style
struct SecondaryButtonStyle: ButtonStyle {
    @Environment(\.teamColors) var teamColors

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTypography.bodyBold)
            .foregroundColor(teamColors.primary)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(Color.clear)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(teamColors.primary, lineWidth: 2)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == SecondaryButtonStyle {
    static var secondary: SecondaryButtonStyle { SecondaryButtonStyle() }
}

// MARK: - Rating Bar
struct RatingBar: View {
    let value: Int
    let maxValue: Int
    let showValue: Bool
    let height: CGFloat

    @Environment(\.teamColors) var teamColors

    init(value: Int, maxValue: Int = 99, showValue: Bool = true, height: CGFloat = 8) {
        self.value = value
        self.maxValue = maxValue
        self.showValue = showValue
        self.height = height
    }

    var body: some View {
        HStack(spacing: 8) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background
                    RoundedRectangle(cornerRadius: height / 2)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: height)

                    // Fill
                    RoundedRectangle(cornerRadius: height / 2)
                        .fill(teamColors.secondary)
                        .frame(width: geometry.size.width * CGFloat(value) / CGFloat(maxValue), height: height)
                }
            }
            .frame(height: height)

            if showValue {
                Text("\(value)")
                    .font(AppTypography.statsSmall)
                    .foregroundColor(AppColors.ratingColor(for: value))
                    .frame(width: 28, alignment: .trailing)
            }
        }
    }
}

// MARK: - Header Bar
struct HeaderBar<Content: View>: View {
    @Environment(\.teamColors) var teamColors
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        HStack {
            content
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
        .background(teamColors.primary)
        .foregroundColor(teamColors.primaryText)
    }
}

// MARK: - Navigation Grid Item
struct NavigationGridItem: View {
    let title: String
    let icon: String
    let action: () -> Void

    @Environment(\.teamColors) var teamColors

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                Text(title)
                    .font(AppTypography.captionBold)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 80)
            .background(teamColors.cardBackground)
            .foregroundColor(teamColors.primary)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(teamColors.borderColor, lineWidth: 1)
            )
        }
    }
}

// MARK: - Star Rating View
struct StarRatingView: View {
    let rating: Int
    let maxRating: Int

    init(rating: Int, maxRating: Int = 5) {
        self.rating = rating
        self.maxRating = maxRating
    }

    var body: some View {
        HStack(spacing: 2) {
            ForEach(1...maxRating, id: \.self) { index in
                Image(systemName: index <= rating ? "star.fill" : "star")
                    .foregroundColor(index <= rating ? AppColors.starFilled : AppColors.starEmpty)
                    .font(.caption)
            }
        }
    }
}
