import SwiftUI

struct PlayerDetailView: View {
    let player: PositionPlayer
    @Environment(\.teamColors) var teamColors
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                DynamicBackground()

                ScrollView {
                    VStack(spacing: 20) {
                        // Header Card
                        PlayerHeaderCard(player: player)

                        // Season Stats
                        SeasonStatsCard()

                        // Ratings
                        RatingsCard(player: player)

                        // Analytics Button
                        Button("VIEW ANALYTICS") {
                            // Show detailed analytics
                        }
                        .buttonStyle(.secondary)
                        .padding(.horizontal)
                    }
                    .padding()
                }
            }
            .navigationTitle(player.fullName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct PlayerHeaderCard: View {
    let player: PositionPlayer
    @Environment(\.teamColors) var teamColors

    var body: some View {
        VStack(spacing: 16) {
            // Top row: Position and name
            HStack {
                Text("#24")
                    .font(AppTypography.jerseyNumber)
                    .foregroundColor(teamColors.primary)

                VStack(alignment: .leading) {
                    Text(player.fullName.uppercased())
                        .font(AppTypography.playerNameLarge)

                    Text(player.position.displayName)
                        .font(AppTypography.captionFont)
                        .foregroundColor(.secondary)
                }

                Spacer()
            }

            // Bio row
            HStack(spacing: 16) {
                BioItem(label: "Year", value: player.year.displayName)
                BioItem(label: "Height", value: player.heightFormatted)
                BioItem(label: "Weight", value: "\(player.weightPounds)")
                BioItem(label: "B/T", value: player.batsThrows)
            }

            Divider()

            // Overall ratings
            HStack(spacing: 32) {
                VStack {
                    Text("OVERALL")
                        .font(AppTypography.captionBold)
                        .foregroundColor(.secondary)
                    Text("\(player.overall)")
                        .font(AppTypography.scoreboardFont)
                        .foregroundColor(AppColors.ratingColor(for: player.overall))
                }

                VStack {
                    Text("POTENTIAL")
                        .font(AppTypography.captionBold)
                        .foregroundColor(.secondary)
                    Text("\(player.realPotential)")
                        .font(AppTypography.scoreboardFont)
                        .foregroundColor(AppColors.ratingColor(for: player.realPotential))
                }
            }
        }
        .cardStyle()
    }
}

struct BioItem: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 2) {
            Text(label)
                .font(AppTypography.captionFont)
                .foregroundColor(.secondary)
            Text(value)
                .font(AppTypography.bodyBold)
        }
    }
}

struct SeasonStatsCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("SEASON STATS")
                .font(AppTypography.captionBold)
                .foregroundColor(.secondary)

            HStack(spacing: 20) {
                StatItem(label: "AVG", value: ".318")
                StatItem(label: "HR", value: "12")
                StatItem(label: "RBI", value: "48")
                StatItem(label: "SB", value: "15")
                StatItem(label: "OPS", value: ".921")
            }
        }
        .cardStyle()
    }
}

struct StatItem: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(AppTypography.statsLarge)
            Text(label)
                .font(AppTypography.captionFont)
                .foregroundColor(.secondary)
        }
    }
}

struct RatingsCard: View {
    let player: PositionPlayer

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("RATINGS")
                .font(AppTypography.captionBold)
                .foregroundColor(.secondary)

            VStack(spacing: 12) {
                RatingRow(label: "Contact", value: player.contact)
                RatingRow(label: "Power", value: player.power)
                RatingRow(label: "Eye", value: player.eye)
                RatingRow(label: "Speed", value: player.speed)
                RatingRow(label: "Fielding", value: player.fielding)
                RatingRow(label: "Arm", value: player.armStrength)
            }
        }
        .cardStyle()
    }
}

struct RatingRow: View {
    let label: String
    let value: Int

    var body: some View {
        HStack {
            Text(label)
                .font(AppTypography.bodyFont)
                .frame(width: 80, alignment: .leading)

            RatingBar(value: value)
        }
    }
}

#Preview {
    PlayerDetailView(player: .sample)
}
