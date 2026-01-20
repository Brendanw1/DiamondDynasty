import SwiftUI

struct PitcherDetailView: View {
    let pitcher: Pitcher
    @Environment(\.teamColors) var teamColors
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                DynamicBackground()

                ScrollView {
                    VStack(spacing: 20) {
                        // Header Card
                        PitcherHeaderCard(pitcher: pitcher)

                        // Season Stats
                        PitcherSeasonStatsCard()

                        // Pitch Arsenal
                        PitchArsenalCard(pitcher: pitcher)

                        // Ratings
                        PitcherRatingsCard(pitcher: pitcher)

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
            .navigationTitle(pitcher.fullName)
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

struct PitcherHeaderCard: View {
    let pitcher: Pitcher
    @Environment(\.teamColors) var teamColors

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("#45")
                    .font(AppTypography.jerseyNumber)
                    .foregroundColor(teamColors.primary)

                VStack(alignment: .leading) {
                    Text(pitcher.fullName.uppercased())
                        .font(AppTypography.playerNameLarge)

                    Text(pitcher.role.displayName)
                        .font(AppTypography.captionFont)
                        .foregroundColor(.secondary)
                }

                Spacer()
            }

            HStack(spacing: 16) {
                BioItem(label: "Year", value: pitcher.year.displayName)
                BioItem(label: "Height", value: pitcher.heightFormatted)
                BioItem(label: "Throws", value: pitcher.throwsHand.displayName)
                BioItem(label: "Velo", value: pitcher.velocityRange)
            }

            Divider()

            HStack(spacing: 32) {
                VStack {
                    Text("OVERALL")
                        .font(AppTypography.captionBold)
                        .foregroundColor(.secondary)
                    Text("\(pitcher.overall)")
                        .font(AppTypography.scoreboardFont)
                        .foregroundColor(AppColors.ratingColor(for: pitcher.overall))
                }

                VStack {
                    Text("STUFF")
                        .font(AppTypography.captionBold)
                        .foregroundColor(.secondary)
                    Text("\(pitcher.stuff)")
                        .font(AppTypography.scoreboardFont)
                        .foregroundColor(AppColors.ratingColor(for: pitcher.stuff))
                }

                VStack {
                    Text("POTENTIAL")
                        .font(AppTypography.captionBold)
                        .foregroundColor(.secondary)
                    Text("\(pitcher.realPotential)")
                        .font(AppTypography.scoreboardFont)
                        .foregroundColor(AppColors.ratingColor(for: pitcher.realPotential))
                }
            }
        }
        .cardStyle()
    }
}

struct PitcherSeasonStatsCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("SEASON STATS")
                .font(AppTypography.captionBold)
                .foregroundColor(.secondary)

            HStack(spacing: 16) {
                StatItem(label: "W-L", value: "8-2")
                StatItem(label: "ERA", value: "2.45")
                StatItem(label: "IP", value: "89.1")
                StatItem(label: "K", value: "112")
                StatItem(label: "WHIP", value: "0.98")
            }
        }
        .cardStyle()
    }
}

struct PitchArsenalCard: View {
    let pitcher: Pitcher
    @Environment(\.teamColors) var teamColors

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("PITCH ARSENAL")
                .font(AppTypography.captionBold)
                .foregroundColor(.secondary)

            VStack(spacing: 12) {
                ForEach(pitcher.pitchArsenal, id: \.name) { pitch in
                    HStack {
                        Text(pitch.name)
                            .font(AppTypography.bodyFont)
                            .frame(width: 100, alignment: .leading)

                        RatingBar(value: pitch.rating)
                    }
                }
            }
        }
        .cardStyle()
    }
}

struct PitcherRatingsCard: View {
    let pitcher: Pitcher

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("RATINGS")
                .font(AppTypography.captionBold)
                .foregroundColor(.secondary)

            VStack(spacing: 12) {
                RatingRow(label: "Control", value: pitcher.control)
                RatingRow(label: "Stamina", value: pitcher.stamina)
                RatingRow(label: "Composure", value: pitcher.composure)
                RatingRow(label: "Hold Runners", value: pitcher.holdRunners)
            }
        }
        .cardStyle()
    }
}

#Preview {
    PitcherDetailView(pitcher: .sample)
}
