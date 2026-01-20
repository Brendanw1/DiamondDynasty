import SwiftUI

struct OffseasonView: View {
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.dismiss) var dismiss
    @Environment(\.teamColors) var teamColors

    @State private var selectedTab: OffseasonTab = .summary

    enum OffseasonTab: String, CaseIterable {
        case summary = "Summary"
        case departures = "Departures"
        case development = "Development"
        case recruits = "Recruits"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DynamicBackground()

                VStack(spacing: 0) {
                    // Tab picker
                    Picker("Tab", selection: $selectedTab) {
                        ForEach(OffseasonTab.allCases, id: \.self) { tab in
                            Text(tab.rawValue).tag(tab)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding()

                    ScrollView {
                        VStack(spacing: 16) {
                            switch selectedTab {
                            case .summary:
                                summaryView
                            case .departures:
                                departuresView
                            case .development:
                                developmentView
                            case .recruits:
                                recruitsView
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Offseason Report")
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

    // MARK: - Summary View
    private var summaryView: some View {
        VStack(spacing: 16) {
            if let report = gameManager.offseasonReport {
                // Season results
                seasonResultsCard

                // Roster changes summary
                VStack(alignment: .leading, spacing: 12) {
                    Text("ROSTER CHANGES")
                        .font(AppTypography.captionBold)
                        .foregroundColor(.secondary)

                    HStack(spacing: 20) {
                        VStack {
                            Text("\(report.totalDepartures)")
                                .font(AppTypography.scoreboardFont)
                                .foregroundColor(.red)
                            Text("Departed")
                                .font(AppTypography.captionFont)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)

                        VStack {
                            Text("\(report.totalArrivals)")
                                .font(AppTypography.scoreboardFont)
                                .foregroundColor(.green)
                            Text("Incoming")
                                .font(AppTypography.captionFont)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)

                        VStack {
                            let netChange = report.totalArrivals - report.totalDepartures
                            Text("\(netChange > 0 ? "+" : "")\(netChange)")
                                .font(AppTypography.scoreboardFont)
                                .foregroundColor(netChange >= 0 ? .green : .red)
                            Text("Net")
                                .font(AppTypography.captionFont)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .cardStyle()

                // Start new season button
                Button("Start New Season") {
                    gameManager.startNewSeason()
                    dismiss()
                }
                .buttonStyle(.primary)
                .padding(.top)
            } else {
                Text("No offseason data available")
                    .foregroundColor(.secondary)
            }
        }
    }

    private var seasonResultsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("\(gameManager.currentSeason?.year ?? 2026) SEASON RESULTS")
                .font(AppTypography.captionBold)
                .foregroundColor(.secondary)

            let record = gameManager.getTeamRecord()
            HStack(spacing: 20) {
                VStack {
                    Text("\(record.wins)-\(record.losses)")
                        .font(AppTypography.scoreboardFont)
                    Text("Overall")
                        .font(AppTypography.captionFont)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)

                VStack {
                    Text("\(record.confWins)-\(record.confLosses)")
                        .font(AppTypography.scoreboardFont)
                    Text("Conference")
                        .font(AppTypography.captionFont)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .cardStyle()
    }

    // MARK: - Departures View
    private var departuresView: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let report = gameManager.offseasonReport {
                if !report.graduatedHitters.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("GRADUATED HITTERS")
                            .font(AppTypography.captionBold)
                            .foregroundColor(.secondary)

                        ForEach(report.graduatedHitters, id: \.id) { player in
                            DepartureRow(
                                name: player.fullName,
                                position: player.position.shortName,
                                overall: player.overall,
                                reason: "Graduation"
                            )
                        }
                    }
                    .cardStyle()
                }

                if !report.graduatedPitchers.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("GRADUATED PITCHERS")
                            .font(AppTypography.captionBold)
                            .foregroundColor(.secondary)

                        ForEach(report.graduatedPitchers, id: \.id) { pitcher in
                            DepartureRow(
                                name: pitcher.fullName,
                                position: pitcher.role.shortName,
                                overall: pitcher.overall,
                                reason: "Graduation"
                            )
                        }
                    }
                    .cardStyle()
                }

                if report.graduatedHitters.isEmpty && report.graduatedPitchers.isEmpty {
                    Text("No players departed this offseason")
                        .font(AppTypography.bodyFont)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                        .cardStyle()
                }
            }
        }
    }

    // MARK: - Development View
    private var developmentView: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let report = gameManager.offseasonReport {
                if !report.developedHitters.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("HITTER DEVELOPMENT")
                            .font(AppTypography.captionBold)
                            .foregroundColor(.secondary)

                        ForEach(report.developedHitters.prefix(10), id: \.player.id) { item in
                            DevelopmentRow(
                                name: item.player.fullName,
                                position: item.player.position.shortName,
                                improvements: item.improvements
                            )
                        }
                    }
                    .cardStyle()
                }

                if !report.developedPitchers.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("PITCHER DEVELOPMENT")
                            .font(AppTypography.captionBold)
                            .foregroundColor(.secondary)

                        ForEach(report.developedPitchers.prefix(10), id: \.player.id) { item in
                            DevelopmentRow(
                                name: item.player.fullName,
                                position: item.player.role.shortName,
                                improvements: item.improvements
                            )
                        }
                    }
                    .cardStyle()
                }

                if report.developedHitters.isEmpty && report.developedPitchers.isEmpty {
                    Text("No significant player development this offseason")
                        .font(AppTypography.bodyFont)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                        .cardStyle()
                }
            }
        }
    }

    // MARK: - Recruits View
    private var recruitsView: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let report = gameManager.offseasonReport, !report.newRecruits.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("INCOMING FRESHMEN")
                        .font(AppTypography.captionBold)
                        .foregroundColor(.secondary)

                    ForEach(report.newRecruits, id: \.id) { recruit in
                        RecruitRow(recruit: recruit)
                    }
                }
                .cardStyle()
            } else {
                Text("No new recruits this offseason")
                    .font(AppTypography.bodyFont)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .cardStyle()
            }
        }
    }
}

// MARK: - Supporting Views
struct DepartureRow: View {
    let name: String
    let position: String
    let overall: Int
    let reason: String

    var body: some View {
        HStack {
            Text(position)
                .font(AppTypography.positionLabel)
                .foregroundColor(.white)
                .frame(width: 32, height: 32)
                .background(Color.red.opacity(0.8))
                .cornerRadius(6)

            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(AppTypography.playerName)
                Text(reason)
                    .font(AppTypography.captionFont)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Text("\(overall)")
                .font(AppTypography.statsLarge)
                .foregroundColor(AppColors.ratingColor(for: overall))
        }
        .padding(.vertical, 4)
    }
}

struct DevelopmentRow: View {
    let name: String
    let position: String
    let improvements: [String: Int]
    @Environment(\.teamColors) var teamColors

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(position)
                    .font(AppTypography.positionLabel)
                    .foregroundColor(teamColors.primaryText)
                    .frame(width: 32, height: 32)
                    .background(teamColors.primary)
                    .cornerRadius(6)

                Text(name)
                    .font(AppTypography.playerName)

                Spacer()
            }

            HStack(spacing: 8) {
                ForEach(Array(improvements.keys.sorted()), id: \.self) { key in
                    if let value = improvements[key] {
                        HStack(spacing: 2) {
                            Text(key)
                                .font(AppTypography.captionFont)
                                .foregroundColor(.secondary)
                            Text("+\(value)")
                                .font(AppTypography.captionBold)
                                .foregroundColor(.green)
                        }
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct RecruitRow: View {
    let recruit: Prospect
    @Environment(\.teamColors) var teamColors

    var body: some View {
        HStack {
            Text(recruit.position.shortName)
                .font(AppTypography.positionLabel)
                .foregroundColor(.white)
                .frame(width: 32, height: 32)
                .background(Color.green.opacity(0.8))
                .cornerRadius(6)

            VStack(alignment: .leading, spacing: 2) {
                Text(recruit.fullName)
                    .font(AppTypography.playerName)
                Text(recruit.highSchool)
                    .font(AppTypography.captionFont)
                    .foregroundColor(.secondary)
            }

            Spacer()

            StarRatingView(rating: recruit.starRating)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    OffseasonView()
        .environmentObject(GameManager())
}
