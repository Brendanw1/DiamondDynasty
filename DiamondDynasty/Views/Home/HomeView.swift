import SwiftUI

struct HomeView: View {
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.teamColors) var teamColors
    @State private var showingGameView = false
    @State private var selectedGame: Game?
    @State private var showingOffseasonView = false

    var body: some View {
        NavigationStack {
            ZStack {
                DynamicBackground()

                ScrollView {
                    VStack(spacing: 20) {
                        // Team Header
                        if let team = gameManager.userTeam {
                            TeamHeaderView(team: team)
                        }

                        // Season Phase Card
                        SeasonPhaseCard(showingOffseasonView: $showingOffseasonView)

                        // Offseason View or Regular Content
                        if gameManager.currentSeason?.phase == .offseason {
                            OffseasonSummaryCard()
                        } else {
                            // Next Game Card
                            if gameManager.currentSeason?.phase.isPlayable == true {
                                NextGameCard(showingGameView: $showingGameView, selectedGame: $selectedGame)
                            }

                            // Season Record Card
                            SeasonRecordCard()

                            // Quick Actions Grid
                            QuickActionsGrid()

                            // Roster Snapshot
                            RosterSnapshotCard()
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle(gameManager.userTeam?.fullName ?? "Diamond Dynasty")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        gameManager.simulateWeek()
                    } label: {
                        Image(systemName: "forward.fill")
                    }
                }
            }
            .sheet(isPresented: $showingGameView) {
                if let game = selectedGame {
                    GameSimulationView(game: game)
                        .environmentObject(gameManager)
                        .environment(\.teamColors, teamColors)
                }
            }
            .sheet(isPresented: $showingOffseasonView) {
                OffseasonView()
                    .environmentObject(gameManager)
                    .environment(\.teamColors, teamColors)
            }
        }
    }
}

// MARK: - Season Phase Card
struct SeasonPhaseCard: View {
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.teamColors) var teamColors
    @Binding var showingOffseasonView: Bool

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("SEASON PHASE")
                        .font(AppTypography.captionBold)
                        .foregroundColor(.secondary)

                    Text(gameManager.currentSeason?.phase.displayName ?? "Preseason")
                        .font(AppTypography.headerSmall)
                        .foregroundColor(teamColors.primary)
                }

                Spacer()

                if let season = gameManager.currentSeason {
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("\(season.year)")
                            .font(AppTypography.scoreboardFont)
                        Text(season.currentDate.shortFormatted)
                            .font(AppTypography.captionFont)
                            .foregroundColor(.secondary)
                    }
                }
            }

            // Phase progress indicator
            PhaseProgressView(currentPhase: gameManager.currentSeason?.phase ?? .preseason)

            // Action button based on phase
            if gameManager.canAdvancePhase() {
                Button(action: {
                    if gameManager.currentSeason?.phase == .offseason {
                        showingOffseasonView = true
                    } else {
                        gameManager.advancePhase()
                    }
                }) {
                    HStack {
                        Image(systemName: phaseActionIcon)
                        Text(phaseActionText)
                    }
                }
                .buttonStyle(.primary)
            } else if gameManager.userTeamEliminated && gameManager.currentSeason?.phase.isTournament == true {
                Text("Eliminated from tournament - waiting for phase to complete")
                    .font(AppTypography.captionFont)
                    .foregroundColor(.secondary)
            }
        }
        .cardStyle()
    }

    private var phaseActionText: String {
        guard let phase = gameManager.currentSeason?.phase else { return "Start Season" }
        switch phase {
        case .preseason:
            return "Start Regular Season"
        case .regularSeason:
            return "Begin Conference Tournament"
        case .conferenceTournament:
            return "Begin NCAA Regionals"
        case .regionals:
            return "Begin Super Regionals"
        case .superRegionals:
            return "Begin College World Series"
        case .collegeWorldSeries:
            return "Enter Offseason"
        case .offseason:
            return "View Offseason Report"
        }
    }

    private var phaseActionIcon: String {
        guard let phase = gameManager.currentSeason?.phase else { return "play.fill" }
        switch phase {
        case .offseason:
            return "doc.text.fill"
        default:
            return "arrow.right.circle.fill"
        }
    }
}

struct PhaseProgressView: View {
    let currentPhase: SeasonPhase
    @Environment(\.teamColors) var teamColors

    private let phases: [SeasonPhase] = [
        .preseason, .regularSeason, .conferenceTournament,
        .regionals, .superRegionals, .collegeWorldSeries, .offseason
    ]

    var body: some View {
        HStack(spacing: 4) {
            ForEach(phases, id: \.self) { phase in
                Circle()
                    .fill(phase.order <= currentPhase.order ? teamColors.primary : Color(.systemGray4))
                    .frame(width: 8, height: 8)
            }
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Offseason Summary Card
struct OffseasonSummaryCard: View {
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.teamColors) var teamColors

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("OFFSEASON SUMMARY")
                .font(AppTypography.captionBold)
                .foregroundColor(.secondary)

            if let report = gameManager.offseasonReport {
                VStack(spacing: 12) {
                    HStack {
                        OffseasonStatBox(
                            title: "Departures",
                            value: "\(report.totalDepartures)",
                            color: .red
                        )
                        OffseasonStatBox(
                            title: "New Recruits",
                            value: "\(report.totalArrivals)",
                            color: .green
                        )
                    }

                    if !report.graduatedHitters.isEmpty || !report.graduatedPitchers.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Graduated Seniors")
                                .font(AppTypography.captionBold)
                                .foregroundColor(.secondary)

                            ForEach(report.graduatedHitters.prefix(3), id: \.id) { player in
                                Text("\(player.fullName) (\(player.position.shortName))")
                                    .font(AppTypography.captionFont)
                            }
                            ForEach(report.graduatedPitchers.prefix(3), id: \.id) { pitcher in
                                Text("\(pitcher.fullName) (\(pitcher.role.shortName))")
                                    .font(AppTypography.captionFont)
                            }
                        }
                    }

                    if !report.newRecruits.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Incoming Freshmen")
                                .font(AppTypography.captionBold)
                                .foregroundColor(.secondary)

                            ForEach(report.newRecruits.prefix(3), id: \.id) { recruit in
                                HStack {
                                    Text("\(recruit.fullName)")
                                        .font(AppTypography.captionFont)
                                    Spacer()
                                    StarRatingView(rating: recruit.starRating)
                                }
                            }
                        }
                    }
                }

                Button("Start New Season") {
                    gameManager.startNewSeason()
                }
                .buttonStyle(.primary)
                .padding(.top, 8)
            } else {
                Text("Processing offseason changes...")
                    .font(AppTypography.bodyFont)
                    .foregroundColor(.secondary)
            }
        }
        .cardStyle()
    }
}

struct OffseasonStatBox: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(AppTypography.scoreboardFont)
                .foregroundColor(color)
            Text(title)
                .font(AppTypography.captionFont)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

// MARK: - Team Header View
struct TeamHeaderView: View {
    let team: Team
    @Environment(\.teamColors) var teamColors

    var body: some View {
        VStack(spacing: 8) {
            Text(team.abbreviation)
                .font(AppTypography.scoreboardLarge)
                .foregroundColor(teamColors.primary)

            Text(team.fullName)
                .font(AppTypography.headerSmall)

            HStack(spacing: 20) {
                StatBadge(label: "Prestige", value: "\(team.prestige)")
                StatBadge(label: "Facilities", value: "\(team.facilitiesRating)")
                StatBadge(label: "Budget", value: "\(team.budgetRating)")
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(teamColors.cardBackground)
        .cornerRadius(Constants.cornerRadius)
    }
}

struct StatBadge: View {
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

struct NextGameCard: View {
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.teamColors) var teamColors
    @Binding var showingGameView: Bool
    @Binding var selectedGame: Game?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("NEXT GAME")
                .font(AppTypography.captionBold)
                .foregroundColor(.secondary)

            if let nextGame = gameManager.getNextGame() {
                let opponent = getOpponent(for: nextGame)
                let isHome = nextGame.homeTeamId == gameManager.userTeam?.id

                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(isHome ? "vs" : "@") \(opponent?.fullName ?? "TBD")")
                            .font(AppTypography.playerName)

                        Text(nextGame.scheduledDate.formatted)
                            .font(AppTypography.captionFont)
                            .foregroundColor(.secondary)

                        Text(nextGame.isConferenceGame ? "Conference Game" : "Non-Conference")
                            .font(AppTypography.captionFont)
                            .foregroundColor(nextGame.isConferenceGame ? teamColors.primary : .secondary)
                    }

                    Spacer()

                    Button("PLAY") {
                        selectedGame = nextGame
                        showingGameView = true
                    }
                    .buttonStyle(.primary)
                    .frame(width: 100)
                }
            } else {
                Text("No upcoming games")
                    .font(AppTypography.bodyFont)
                    .foregroundColor(.secondary)
            }
        }
        .cardStyle()
    }

    private func getOpponent(for game: Game) -> Team? {
        let opponentId = game.homeTeamId == gameManager.userTeam?.id ? game.awayTeamId : game.homeTeamId
        return gameManager.getTeam(by: opponentId)
    }
}

struct SeasonRecordCard: View {
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.teamColors) var teamColors

    var body: some View {
        let record = gameManager.getTeamRecord()

        VStack(spacing: 16) {
            Text("\(gameManager.currentSeason?.year ?? 2026) SEASON")
                .font(AppTypography.captionBold)
                .foregroundColor(.secondary)

            HStack(spacing: 32) {
                RecordColumn(label: "Overall", wins: record.wins, losses: record.losses)
                RecordColumn(label: "Conference", wins: record.confWins, losses: record.confLosses)

                VStack(spacing: 4) {
                    Text("Ranking")
                        .font(AppTypography.captionFont)
                        .foregroundColor(.secondary)

                    if let standing = gameManager.standings.firstIndex(where: { $0.teamId == gameManager.userTeam?.id }) {
                        Text("#\(standing + 1)")
                            .font(AppTypography.scoreboardFont)
                            .foregroundColor(teamColors.primary)
                    } else {
                        Text("-")
                            .font(AppTypography.scoreboardFont)
                    }
                }
            }
        }
        .cardStyle()
    }
}

struct RecordColumn: View {
    let label: String
    let wins: Int
    let losses: Int

    var body: some View {
        VStack(spacing: 4) {
            Text(label)
                .font(AppTypography.captionFont)
                .foregroundColor(.secondary)

            Text("\(wins)-\(losses)")
                .font(AppTypography.scoreboardFont)
        }
    }
}

struct QuickActionsGrid: View {
    @EnvironmentObject var gameManager: GameManager
    @State private var showingStandings = false
    @State private var showingStats = false
    @State private var showingLeague = false

    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            NavigationGridItem(title: "Sim Week", icon: "forward.fill") {
                gameManager.simulateWeek()
            }
            NavigationGridItem(title: "Standings", icon: "list.number") {
                showingStandings = true
            }
            NavigationGridItem(title: "Stats", icon: "chart.bar.fill") {
                showingStats = true
            }
            NavigationGridItem(title: "League", icon: "building.2.fill") {
                showingLeague = true
            }
        }
        .sheet(isPresented: $showingStandings) {
            StandingsView()
                .environmentObject(gameManager)
                .environment(\.teamColors, gameManager.teamColors)
        }
        .sheet(isPresented: $showingStats) {
            StatsView()
                .environmentObject(gameManager)
                .environment(\.teamColors, gameManager.teamColors)
        }
        .sheet(isPresented: $showingLeague) {
            LeagueView()
                .environmentObject(gameManager)
                .environment(\.teamColors, gameManager.teamColors)
        }
    }
}

struct RosterSnapshotCard: View {
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.teamColors) var teamColors

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("ROSTER SNAPSHOT")
                .font(AppTypography.captionBold)
                .foregroundColor(.secondary)

            let hitters = gameManager.getUserHitters()
            let pitchers = gameManager.getUserPitchers()

            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(hitters.count)")
                        .font(AppTypography.scoreboardFont)
                        .foregroundColor(teamColors.primary)
                    Text("Position Players")
                        .font(AppTypography.captionFont)
                        .foregroundColor(.secondary)
                }

                Spacer()

                VStack(alignment: .leading, spacing: 4) {
                    Text("\(pitchers.count)")
                        .font(AppTypography.scoreboardFont)
                        .foregroundColor(teamColors.primary)
                    Text("Pitchers")
                        .font(AppTypography.captionFont)
                        .foregroundColor(.secondary)
                }

                Spacer()

                VStack(alignment: .leading, spacing: 4) {
                    let avgOverall = (hitters.map { $0.overall }.reduce(0, +) + pitchers.map { $0.overall }.reduce(0, +)) / max(1, hitters.count + pitchers.count)
                    Text("\(avgOverall)")
                        .font(AppTypography.scoreboardFont)
                        .foregroundColor(AppColors.ratingColor(for: avgOverall))
                    Text("Team OVR")
                        .font(AppTypography.captionFont)
                        .foregroundColor(.secondary)
                }
            }

            // Top players preview
            if let topHitter = hitters.sorted(by: { $0.overall > $1.overall }).first {
                HStack {
                    Text("Top Hitter:")
                        .font(AppTypography.captionFont)
                        .foregroundColor(.secondary)
                    Text("\(topHitter.fullName) (\(topHitter.position.shortName))")
                        .font(AppTypography.bodyBold)
                    Spacer()
                    Text("\(topHitter.overall)")
                        .font(AppTypography.statsFont)
                        .foregroundColor(AppColors.ratingColor(for: topHitter.overall))
                }
            }

            if let topPitcher = pitchers.sorted(by: { $0.overall > $1.overall }).first {
                HStack {
                    Text("Top Pitcher:")
                        .font(AppTypography.captionFont)
                        .foregroundColor(.secondary)
                    Text("\(topPitcher.fullName) (\(topPitcher.role.shortName))")
                        .font(AppTypography.bodyBold)
                    Spacer()
                    Text("\(topPitcher.overall)")
                        .font(AppTypography.statsFont)
                        .foregroundColor(AppColors.ratingColor(for: topPitcher.overall))
                }
            }
        }
        .cardStyle()
    }
}

// MARK: - Game Simulation View
struct GameSimulationView: View {
    let game: Game
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.dismiss) var dismiss
    @Environment(\.teamColors) var teamColors

    @State private var result: GameResult?
    @State private var isSimulating = false

    var body: some View {
        NavigationStack {
            ZStack {
                DynamicBackground()

                VStack(spacing: 20) {
                    // Matchup Header
                    matchupHeader

                    if let result = result {
                        // Show result
                        resultView(result)
                    } else {
                        // Pre-game
                        preGameView
                    }

                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Game Day")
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

    private var matchupHeader: some View {
        let homeTeam = gameManager.getTeam(by: game.homeTeamId)
        let awayTeam = gameManager.getTeam(by: game.awayTeamId)

        return HStack(spacing: 20) {
            VStack {
                Text(awayTeam?.abbreviation ?? "AWAY")
                    .font(AppTypography.headerLarge)
                Text(awayTeam?.name ?? "Away")
                    .font(AppTypography.captionFont)

                if let result = result {
                    Text("\(result.awayScore)")
                        .font(AppTypography.scoreboardLarge)
                        .foregroundColor(result.awayScore > result.homeScore ? .green : .primary)
                }
            }

            Text("@")
                .font(AppTypography.headerSmall)
                .foregroundColor(.secondary)

            VStack {
                Text(homeTeam?.abbreviation ?? "HOME")
                    .font(AppTypography.headerLarge)
                Text(homeTeam?.name ?? "Home")
                    .font(AppTypography.captionFont)

                if let result = result {
                    Text("\(result.homeScore)")
                        .font(AppTypography.scoreboardLarge)
                        .foregroundColor(result.homeScore > result.awayScore ? .green : .primary)
                }
            }
        }
        .padding()
        .cardStyle()
    }

    private var preGameView: some View {
        VStack(spacing: 20) {
            Text("Ready to play?")
                .font(AppTypography.headerSmall)

            Button(action: simulateGame) {
                if isSimulating {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text("SIMULATE GAME")
                }
            }
            .buttonStyle(.primary)
            .disabled(isSimulating)
        }
        .cardStyle()
    }

    private func resultView(_ result: GameResult) -> some View {
        VStack(spacing: 16) {
            let userWon = didUserWin(result)

            Text(userWon ? "VICTORY!" : "DEFEAT")
                .font(AppTypography.headerLarge)
                .foregroundColor(userWon ? .green : .red)

            Text("Final Score: \(result.awayScore) - \(result.homeScore)")
                .font(AppTypography.bodyFont)

            if result.innings > 9 {
                Text("(\(result.innings) innings)")
                    .font(AppTypography.captionFont)
                    .foregroundColor(.secondary)
            }

            Divider()

            Text("GAME SUMMARY")
                .font(AppTypography.captionBold)
                .foregroundColor(.secondary)

            VStack(alignment: .leading, spacing: 8) {
                Text("Total Hits: \(result.playerStats.reduce(0) { $0 + $1.hits })")
                Text("Total Runs: \(result.homeScore + result.awayScore)")
                Text("Strikeouts: \(result.pitcherStats.reduce(0) { $0 + $1.strikeouts })")
            }
            .font(AppTypography.bodyFont)
        }
        .cardStyle()
    }

    private func simulateGame() {
        isSimulating = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            result = gameManager.simulateGame(game)
            isSimulating = false
        }
    }

    private func didUserWin(_ result: GameResult) -> Bool {
        guard let userTeamId = gameManager.userTeam?.id else { return false }

        if game.homeTeamId == userTeamId {
            return result.homeScore > result.awayScore
        } else {
            return result.awayScore > result.homeScore
        }
    }
}

#Preview {
    HomeView()
        .environmentObject(GameManager())
}
