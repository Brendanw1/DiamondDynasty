import SwiftUI

struct ProspectDetailView: View {
    let prospect: Prospect
    @Environment(\.teamColors) var teamColors
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                DynamicBackground()

                ScrollView {
                    VStack(spacing: 20) {
                        // Header
                        ProspectHeaderCard(prospect: prospect)

                        // Scouted Ratings (if available)
                        if prospect.scoutedOverall != nil {
                            ScoutedRatingsCard(prospect: prospect)
                        }

                        // Recruiting Actions
                        RecruitingActionsCard(prospect: prospect)

                        // Interest Level
                        InterestLevelCard()
                    }
                    .padding()
                }
            }
            .navigationTitle(prospect.fullName)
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

struct ProspectHeaderCard: View {
    let prospect: Prospect
    @Environment(\.teamColors) var teamColors

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(prospect.fullName.uppercased())
                        .font(AppTypography.playerNameLarge)

                    StarRatingView(rating: prospect.starRating)
                }

                Spacer()

                if let rank = prospect.nationalRank {
                    VStack {
                        Text("#\(rank)")
                            .font(AppTypography.scoreboardFont)
                            .foregroundColor(teamColors.primary)
                        Text("National")
                            .font(AppTypography.captionFont)
                            .foregroundColor(.secondary)
                    }
                }
            }

            Divider()

            HStack(spacing: 16) {
                BioItem(label: "Position", value: prospect.position.displayName)
                BioItem(label: "State Rank", value: "#\(prospect.stateRank)")
                BioItem(label: "Class", value: "\(prospect.classYear)")
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(prospect.highSchool)
                    .font(AppTypography.bodyFont)
                Text(prospect.location)
                    .font(AppTypography.captionFont)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .cardStyle()
    }
}

struct ScoutedRatingsCard: View {
    let prospect: Prospect
    @Environment(\.teamColors) var teamColors

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("SCOUTED RATINGS")
                    .font(AppTypography.captionBold)
                    .foregroundColor(.secondary)

                Spacer()

                if let overall = prospect.scoutedOverall,
                   let potential = prospect.scoutedPotential {
                    HStack(spacing: 16) {
                        VStack {
                            Text("\(overall)")
                                .font(AppTypography.statsLarge)
                                .foregroundColor(AppColors.ratingColor(for: overall))
                            Text("OVR")
                                .font(AppTypography.captionFont)
                                .foregroundColor(.secondary)
                        }

                        VStack {
                            Text("\(potential)")
                                .font(AppTypography.statsLarge)
                                .foregroundColor(AppColors.ratingColor(for: potential))
                            Text("POT")
                                .font(AppTypography.captionFont)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }

            // Show scouted individual ratings
            ForEach(Array(prospect.scoutedRatings.keys.sorted()), id: \.self) { key in
                if let value = prospect.scoutedRatings[key] {
                    RatingRow(label: key.capitalized, value: value)
                }
            }

            if prospect.scoutedRatings.isEmpty {
                Text("Scout this prospect to reveal ratings")
                    .font(AppTypography.captionFont)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            }
        }
        .cardStyle()
    }
}

struct RecruitingActionsCard: View {
    let prospect: Prospect
    @Environment(\.teamColors) var teamColors

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("RECRUITING ACTIONS")
                .font(AppTypography.captionBold)
                .foregroundColor(.secondary)

            VStack(spacing: 12) {
                RecruitingActionButton(
                    title: "Scout",
                    subtitle: "10 points - Reveal ratings",
                    icon: "magnifyingglass"
                ) {
                    // Scout action
                }

                RecruitingActionButton(
                    title: "Contact",
                    subtitle: "5 points - Build relationship",
                    icon: "phone.fill"
                ) {
                    // Contact action
                }

                RecruitingActionButton(
                    title: "Schedule Visit",
                    subtitle: "20 points - Campus visit",
                    icon: "building.columns.fill"
                ) {
                    // Visit action
                }

                RecruitingActionButton(
                    title: "Offer Scholarship",
                    subtitle: "15 points - Make official offer",
                    icon: "envelope.fill"
                ) {
                    // Offer action
                }
            }
        }
        .cardStyle()
    }
}

struct RecruitingActionButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let action: () -> Void

    @Environment(\.teamColors) var teamColors

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .frame(width: 32)
                    .foregroundColor(teamColors.primary)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(AppTypography.bodyBold)
                        .foregroundColor(.primary)
                    Text(subtitle)
                        .font(AppTypography.captionFont)
                        .foregroundColor(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(10)
        }
    }
}

struct InterestLevelCard: View {
    @Environment(\.teamColors) var teamColors

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("INTEREST LEVEL")
                .font(AppTypography.captionBold)
                .foregroundColor(.secondary)

            VStack(spacing: 8) {
                HStack {
                    Text("Your School")
                        .font(AppTypography.bodyFont)
                    Spacer()
                    Text("Medium")
                        .font(AppTypography.bodyBold)
                        .foregroundColor(.orange)
                }

                RatingBar(value: 55, showValue: false, height: 12)
            }

            Text("Build relationship through contacts and visits to increase interest.")
                .font(AppTypography.captionFont)
                .foregroundColor(.secondary)
        }
        .cardStyle()
    }
}

#Preview {
    ProspectDetailView(prospect: .sample)
}
