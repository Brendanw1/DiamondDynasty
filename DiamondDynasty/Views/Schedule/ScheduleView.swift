import SwiftUI

struct ScheduleView: View {
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.teamColors) var teamColors
    @State private var selectedFilter: ScheduleFilter = .upcoming

    enum ScheduleFilter: String, CaseIterable {
        case upcoming = "Upcoming"
        case completed = "Completed"
        case all = "All"
    }

    var filteredGames: [Game] {
        guard let userTeamId = gameManager.userTeam?.id else { return [] }

        let teamGames = gameManager.schedule.filter {
            $0.homeTeamId == userTeamId || $0.awayTeamId == userTeamId
        }

        switch selectedFilter {
        case .upcoming:
            return teamGames.filter { !$0.isComplete }.sorted { $0.scheduledDate < $1.scheduledDate }
        case .completed:
            return teamGames.filter { $0.isComplete }.sorted { $0.scheduledDate > $1.scheduledDate }
        case .all:
            return teamGames.sorted { $0.scheduledDate < $1.scheduledDate }
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DynamicBackground()

                VStack(spacing: 0) {
                    // Filter picker
                    Picker("Filter", selection: $selectedFilter) {
                        ForEach(ScheduleFilter.allCases, id: \.self) { filter in
                            Text(filter.rawValue).tag(filter)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding()

                    // Schedule header
                    HStack {
                        Text("\(filteredGames.count) games")
                            .font(AppTypography.captionFont)
                            .foregroundColor(.secondary)
                        Spacer()

                        let record = gameManager.getTeamRecord()
                        Text("Record: \(record.wins)-\(record.losses)")
                            .font(AppTypography.captionBold)
                    }
                    .padding(.horizontal)

                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(filteredGames) { game in
                                ScheduleGameCardReal(game: game)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Schedule")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct ScheduleGameCardReal: View {
    let game: Game
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.teamColors) var teamColors
    @State private var showingGameView = false

    private var isHome: Bool {
        game.homeTeamId == gameManager.userTeam?.id
    }

    private var opponent: Team? {
        let opponentId = isHome ? game.awayTeamId : game.homeTeamId
        return gameManager.getTeam(by: opponentId)
    }

    var body: some View {
        Button {
            if !game.isComplete {
                showingGameView = true
            }
        } label: {
            HStack(spacing: 16) {
                // Date column
                VStack(spacing: 2) {
                    Text(game.scheduledDate.shortFormatted)
                        .font(AppTypography.bodyBold)
                    Text(game.scheduledDate.dayOfWeek.prefix(3))
                        .font(AppTypography.captionFont)
                        .foregroundColor(.secondary)
                }
                .frame(width: 60)

                // Game info
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 4) {
                        Text(isHome ? "vs" : "@")
                            .font(AppTypography.captionFont)
                            .foregroundColor(.secondary)

                        Text(opponent?.fullName ?? "TBD")
                            .font(AppTypography.playerName)
                            .foregroundColor(.primary)
                    }

                    HStack(spacing: 8) {
                        Text(game.isConferenceGame ? "Conference" : "Non-Conference")
                            .font(AppTypography.captionFont)
                            .foregroundColor(game.isConferenceGame ? teamColors.primary : .secondary)
                    }
                }

                Spacer()

                // Result or status
                if game.isComplete, let homeScore = game.homeScore, let awayScore = game.awayScore {
                    let userScore = isHome ? homeScore : awayScore
                    let opponentScore = isHome ? awayScore : homeScore
                    let won = userScore > opponentScore

                    VStack(spacing: 2) {
                        Text(won ? "W" : "L")
                            .font(AppTypography.bodyBold)
                            .foregroundColor(won ? AppColors.success : AppColors.negative)
                        Text("\(userScore)-\(opponentScore)")
                            .font(AppTypography.statsFont)
                            .foregroundColor(.primary)
                    }
                } else {
                    HStack(spacing: 4) {
                        Text("PLAY")
                            .font(AppTypography.captionBold)
                            .foregroundColor(teamColors.primary)
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                            .font(.caption)
                    }
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(teamColors.borderColor, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showingGameView) {
            GameSimulationView(game: game)
                .environmentObject(gameManager)
                .environment(\.teamColors, teamColors)
        }
    }
}

#Preview {
    ScheduleView()
        .environmentObject(GameManager())
}
