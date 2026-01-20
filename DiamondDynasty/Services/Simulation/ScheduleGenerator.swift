import Foundation

class ScheduleGenerator {
    static let shared = ScheduleGenerator()

    private init() {}

    /// Generates a complete season schedule for all teams
    func generateSeasonSchedule(
        teams: [Team],
        seasonId: UUID,
        startDate: Date
    ) -> [Game] {
        var games: [Game] = []
        var currentDate = startDate

        // Group teams by conference
        let teamsByConference = Dictionary(grouping: teams) { $0.conference.id }

        // Generate conference schedules (3-game weekend series)
        for (_, conferenceTeams) in teamsByConference {
            let conferenceGames = generateConferenceSchedule(
                teams: conferenceTeams,
                seasonId: seasonId,
                startDate: currentDate
            )
            games.append(contentsOf: conferenceGames)
        }

        // Generate non-conference games
        let nonConferenceGames = generateNonConferenceSchedule(
            teams: teams,
            seasonId: seasonId,
            startDate: currentDate
        )
        games.append(contentsOf: nonConferenceGames)

        // Sort by date
        games.sort { $0.scheduledDate < $1.scheduledDate }

        return games
    }

    /// Generates conference games (each team plays each other team in conference 3 times)
    private func generateConferenceSchedule(
        teams: [Team],
        seasonId: UUID,
        startDate: Date
    ) -> [Game] {
        var games: [Game] = []
        var gameDate = startDate

        // Create round-robin matchups
        let matchups = generateRoundRobinMatchups(teams: teams)

        // Schedule 3-game series for each matchup
        for (homeTeam, awayTeam) in matchups {
            // Weekend series: Friday, Saturday, Sunday
            for dayOffset in 0..<3 {
                let gameDay = Calendar.current.date(byAdding: .day, value: dayOffset, to: gameDate)!
                games.append(Game(
                    seasonId: seasonId,
                    homeTeamId: homeTeam.id,
                    awayTeamId: awayTeam.id,
                    scheduledDate: gameDay,
                    isConferenceGame: true
                ))
            }

            // Move to next week
            gameDate = Calendar.current.date(byAdding: .day, value: 7, to: gameDate)!
        }

        return games
    }

    /// Generates non-conference games
    private func generateNonConferenceSchedule(
        teams: [Team],
        seasonId: UUID,
        startDate: Date
    ) -> [Game] {
        var games: [Game] = []
        var gameDate = startDate

        // Each team plays ~20 non-conference games
        for team in teams {
            // Find opponents from other conferences
            let otherTeams = teams.filter { $0.conference.id != team.conference.id }

            // Schedule midweek games (Tuesday/Wednesday)
            for i in 0..<10 {
                guard let opponent = otherTeams.randomElement() else { continue }

                let weekOffset = i * 2
                let midweekDate = Calendar.current.date(byAdding: .day, value: (weekOffset * 7) + 2, to: gameDate)!

                // Alternate home/away
                let isHome = i % 2 == 0

                games.append(Game(
                    seasonId: seasonId,
                    homeTeamId: isHome ? team.id : opponent.id,
                    awayTeamId: isHome ? opponent.id : team.id,
                    scheduledDate: midweekDate,
                    isConferenceGame: false
                ))
            }
        }

        // Remove duplicate matchups (same teams, same day)
        var seen = Set<String>()
        games = games.filter { game in
            let key = "\(min(game.homeTeamId.uuidString, game.awayTeamId.uuidString))-\(max(game.homeTeamId.uuidString, game.awayTeamId.uuidString))-\(game.scheduledDate.timeIntervalSince1970)"
            if seen.contains(key) { return false }
            seen.insert(key)
            return true
        }

        return games
    }

    /// Creates round-robin matchups where each team plays each other team once as home
    private func generateRoundRobinMatchups(teams: [Team]) -> [(Team, Team)] {
        var matchups: [(Team, Team)] = []

        for i in 0..<teams.count {
            for j in 0..<teams.count {
                if i != j {
                    // Each team hosts each other team once
                    matchups.append((teams[i], teams[j]))
                }
            }
        }

        // Shuffle for variety
        matchups.shuffle()

        return matchups
    }

    /// Gets upcoming games for a specific team
    func getUpcomingGames(for teamId: UUID, from games: [Game], limit: Int = 10) -> [Game] {
        return games
            .filter { ($0.homeTeamId == teamId || $0.awayTeamId == teamId) && !$0.isComplete }
            .sorted { $0.scheduledDate < $1.scheduledDate }
            .prefix(limit)
            .map { $0 }
    }

    /// Gets the next game for a specific team
    func getNextGame(for teamId: UUID, from games: [Game]) -> Game? {
        getUpcomingGames(for: teamId, from: games, limit: 1).first
    }

    /// Gets completed games for a specific team
    func getCompletedGames(for teamId: UUID, from games: [Game]) -> [Game] {
        return games
            .filter { ($0.homeTeamId == teamId || $0.awayTeamId == teamId) && $0.isComplete }
            .sorted { $0.scheduledDate > $1.scheduledDate }
    }

    /// Calculates team record from games
    func calculateRecord(for teamId: UUID, from games: [Game]) -> (wins: Int, losses: Int, confWins: Int, confLosses: Int) {
        var wins = 0
        var losses = 0
        var confWins = 0
        var confLosses = 0

        for game in games where game.isComplete {
            guard let homeScore = game.homeScore, let awayScore = game.awayScore else { continue }

            let isHome = game.homeTeamId == teamId
            let teamScore = isHome ? homeScore : awayScore
            let opponentScore = isHome ? awayScore : homeScore

            if teamScore > opponentScore {
                wins += 1
                if game.isConferenceGame { confWins += 1 }
            } else {
                losses += 1
                if game.isConferenceGame { confLosses += 1 }
            }
        }

        return (wins, losses, confWins, confLosses)
    }
}
