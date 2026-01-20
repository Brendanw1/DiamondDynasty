import SwiftUI

struct LeagueView: View {
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.teamColors) var teamColors
    @Environment(\.dismiss) var dismiss
    @State private var selectedTab: LeagueTab = .overview

    enum LeagueTab: String, CaseIterable {
        case overview = "Overview"
        case leaders = "Leaders"
        case teams = "Teams"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DynamicBackground()

                VStack(spacing: 0) {
                    Picker("Tab", selection: $selectedTab) {
                        ForEach(LeagueTab.allCases, id: \.self) { tab in
                            Text(tab.rawValue).tag(tab)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding()

                    ScrollView {
                        switch selectedTab {
                        case .overview:
                            overviewTab
                        case .leaders:
                            leadersTab
                        case .teams:
                            teamsTab
                        }
                    }
                }
            }
            .navigationTitle("League")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    // MARK: - Overview Tab
    private var overviewTab: some View {
        VStack(spacing: 16) {
            // Season Progress
            VStack(alignment: .leading, spacing: 12) {
                Text("SEASON PROGRESS")
                    .font(AppTypography.captionBold)
                    .foregroundColor(.secondary)

                if let season = gameManager.currentSeason {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(season.phase.displayName)
                                .font(AppTypography.headerSmall)
                            Text("\(season.year) Season")
                                .font(AppTypography.captionFont)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Text(season.currentDate.formatted)
                            .font(AppTypography.bodyFont)
                            .foregroundColor(.secondary)
                    }

                    // Games played progress
                    let completed = gameManager.schedule.filter { $0.isComplete }.count
                    let total = gameManager.schedule.count
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("Games Completed")
                                .font(AppTypography.captionFont)
                            Spacer()
                            Text("\(completed)/\(total)")
                                .font(AppTypography.bodyBold)
                        }
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Rectangle()
                                    .fill(Color(.systemGray5))
                                    .frame(height: 8)
                                    .cornerRadius(4)
                                Rectangle()
                                    .fill(teamColors.primary)
                                    .frame(width: geo.size.width * CGFloat(completed) / CGFloat(max(1, total)), height: 8)
                                    .cornerRadius(4)
                            }
                        }
                        .frame(height: 8)
                    }
                }
            }
            .cardStyle()

            // Top 10 Teams
            VStack(alignment: .leading, spacing: 12) {
                Text("TOP 10 TEAMS")
                    .font(AppTypography.captionBold)
                    .foregroundColor(.secondary)

                let topTeams = gameManager.standings
                    .sorted { ($0.wins, -$0.losses) > ($1.wins, -$1.losses) }
                    .prefix(10)

                ForEach(Array(topTeams.enumerated()), id: \.element.teamId) { index, standing in
                    if let team = gameManager.getTeam(by: standing.teamId) {
                        HStack {
                            Text("\(index + 1)")
                                .font(AppTypography.captionFont)
                                .foregroundColor(.secondary)
                                .frame(width: 25)

                            Text(team.abbreviation)
                                .font(team.id == gameManager.userTeam?.id ? AppTypography.bodyBold : AppTypography.bodyFont)
                                .foregroundColor(team.id == gameManager.userTeam?.id ? teamColors.primary : .primary)

                            Text(team.name)
                                .font(AppTypography.captionFont)
                                .foregroundColor(.secondary)
                                .lineLimit(1)

                            Spacer()

                            Text("\(standing.wins)-\(standing.losses)")
                                .font(AppTypography.statsFont)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .cardStyle()
        }
        .padding()
    }

    // MARK: - Leaders Tab
    private var leadersTab: some View {
        VStack(spacing: 16) {
            // Batting Leaders
            VStack(alignment: .leading, spacing: 12) {
                Text("BATTING LEADERS")
                    .font(AppTypography.captionBold)
                    .foregroundColor(.secondary)

                let hitterStats = Array(gameManager.playerSeasonStats.values)
                    .filter { $0.atBats >= 10 }
                    .sorted { $0.average > $1.average }
                    .prefix(5)

                if hitterStats.isEmpty {
                    Text("Play games to see batting leaders")
                        .font(AppTypography.bodyFont)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding()
                } else {
                    ForEach(Array(hitterStats.enumerated()), id: \.element.playerId) { index, stats in
                        if let player = findHitter(by: stats.playerId) {
                            HStack {
                                Text("\(index + 1)")
                                    .font(AppTypography.captionFont)
                                    .foregroundColor(.secondary)
                                    .frame(width: 20)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(player.fullName)
                                        .font(AppTypography.bodyFont)
                                    if let team = gameManager.getTeam(by: player.teamId ?? UUID()) {
                                        Text(team.abbreviation)
                                            .font(AppTypography.captionFont)
                                            .foregroundColor(.secondary)
                                    }
                                }

                                Spacer()

                                Text(stats.averageFormatted)
                                    .font(AppTypography.statsLarge)
                                    .foregroundColor(teamColors.primary)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .cardStyle()

            // Home Run Leaders
            VStack(alignment: .leading, spacing: 12) {
                Text("HOME RUN LEADERS")
                    .font(AppTypography.captionBold)
                    .foregroundColor(.secondary)

                let hrLeaders = Array(gameManager.playerSeasonStats.values)
                    .sorted { $0.homeRuns > $1.homeRuns }
                    .prefix(5)

                if hrLeaders.isEmpty || hrLeaders.first?.homeRuns == 0 {
                    Text("Play games to see HR leaders")
                        .font(AppTypography.bodyFont)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding()
                } else {
                    ForEach(Array(hrLeaders.enumerated()), id: \.element.playerId) { index, stats in
                        if let player = findHitter(by: stats.playerId) {
                            HStack {
                                Text("\(index + 1)")
                                    .font(AppTypography.captionFont)
                                    .foregroundColor(.secondary)
                                    .frame(width: 20)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(player.fullName)
                                        .font(AppTypography.bodyFont)
                                    if let team = gameManager.getTeam(by: player.teamId ?? UUID()) {
                                        Text(team.abbreviation)
                                            .font(AppTypography.captionFont)
                                            .foregroundColor(.secondary)
                                    }
                                }

                                Spacer()

                                Text("\(stats.homeRuns)")
                                    .font(AppTypography.statsLarge)
                                    .foregroundColor(teamColors.primary)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .cardStyle()

            // ERA Leaders
            VStack(alignment: .leading, spacing: 12) {
                Text("ERA LEADERS")
                    .font(AppTypography.captionBold)
                    .foregroundColor(.secondary)

                let eraLeaders = Array(gameManager.pitcherSeasonStats.values)
                    .filter { $0.inningsPitched >= 5 }
                    .sorted { $0.era < $1.era }
                    .prefix(5)

                if eraLeaders.isEmpty {
                    Text("Play games to see ERA leaders")
                        .font(AppTypography.bodyFont)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding()
                } else {
                    ForEach(Array(eraLeaders.enumerated()), id: \.element.pitcherId) { index, stats in
                        if let pitcher = findPitcher(by: stats.pitcherId) {
                            HStack {
                                Text("\(index + 1)")
                                    .font(AppTypography.captionFont)
                                    .foregroundColor(.secondary)
                                    .frame(width: 20)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(pitcher.fullName)
                                        .font(AppTypography.bodyFont)
                                    if let team = gameManager.getTeam(by: pitcher.teamId ?? UUID()) {
                                        Text(team.abbreviation)
                                            .font(AppTypography.captionFont)
                                            .foregroundColor(.secondary)
                                    }
                                }

                                Spacer()

                                Text(stats.eraFormatted)
                                    .font(AppTypography.statsLarge)
                                    .foregroundColor(teamColors.primary)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .cardStyle()
        }
        .padding()
    }

    // MARK: - Teams Tab
    private var teamsTab: some View {
        VStack(spacing: 16) {
            ForEach(Conference.allConferences, id: \.id) { conference in
                VStack(alignment: .leading, spacing: 12) {
                    Text(conference.name.uppercased())
                        .font(AppTypography.captionBold)
                        .foregroundColor(.secondary)

                    let confTeams = gameManager.allTeams
                        .filter { $0.conference.id == conference.id }
                        .sorted { $0.prestige > $1.prestige }

                    ForEach(confTeams) { team in
                        HStack {
                            Text(team.abbreviation)
                                .font(team.id == gameManager.userTeam?.id ? AppTypography.bodyBold : AppTypography.bodyFont)
                                .foregroundColor(team.id == gameManager.userTeam?.id ? teamColors.primary : .primary)
                                .frame(width: 50, alignment: .leading)

                            Text(team.name)
                                .font(AppTypography.bodyFont)
                                .lineLimit(1)

                            Spacer()

                            // Prestige indicator
                            HStack(spacing: 2) {
                                ForEach(0..<5) { star in
                                    Image(systemName: star < team.prestige / 20 ? "star.fill" : "star")
                                        .font(.system(size: 10))
                                        .foregroundColor(star < team.prestige / 20 ? .yellow : .gray)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                .cardStyle()
            }
        }
        .padding()
    }

    // MARK: - Helpers
    private func findHitter(by id: UUID) -> PositionPlayer? {
        for (_, hitters) in gameManager.teamHitters {
            if let hitter = hitters.first(where: { $0.id == id }) {
                return hitter
            }
        }
        return nil
    }

    private func findPitcher(by id: UUID) -> Pitcher? {
        for (_, pitchers) in gameManager.teamPitchers {
            if let pitcher = pitchers.first(where: { $0.id == id }) {
                return pitcher
            }
        }
        return nil
    }
}

#Preview {
    LeagueView()
        .environmentObject(GameManager())
}
