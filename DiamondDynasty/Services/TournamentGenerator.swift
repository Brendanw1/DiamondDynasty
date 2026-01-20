import Foundation

class TournamentGenerator {
    static let shared = TournamentGenerator()
    private init() {}

    // MARK: - Conference Tournament

    func generateConferenceTournament(
        conferenceId: UUID,
        teams: [Team],
        standings: [TeamStanding],
        startDate: Date,
        seasonId: UUID
    ) -> [Game] {
        // Get top 8 teams from conference
        let qualifiedStandings = SeasonManager.shared.getConferenceTournamentTeams(
            standings: standings,
            conferenceId: conferenceId,
            teamCount: 8
        )

        let qualifiedTeams = qualifiedStandings.compactMap { standing in
            teams.first { $0.id == standing.teamId }
        }

        guard qualifiedTeams.count >= 4 else { return [] }

        var games: [Game] = []
        var currentDate = startDate
        let calendar = Calendar.current

        // Double elimination bracket
        // First round (4 games)
        let firstRoundMatchups = [
            (0, 7), // 1 vs 8
            (3, 4), // 4 vs 5
            (1, 6), // 2 vs 7
            (2, 5)  // 3 vs 6
        ]

        for (i, (seed1, seed2)) in firstRoundMatchups.enumerated() {
            guard seed1 < qualifiedTeams.count && seed2 < qualifiedTeams.count else { continue }
            let game = Game(
                id: UUID(),
                seasonId: seasonId,
                homeTeamId: qualifiedTeams[seed1].id,
                awayTeamId: qualifiedTeams[seed2].id,
                scheduledDate: currentDate,
                isConferenceGame: true,
                isTournamentGame: true,
                tournamentPhase: .conferenceTournament,
                tournamentRound: 1
            )
            games.append(game)
        }

        // Later rounds would be generated dynamically after results
        // For now, create placeholder structure

        return games
    }

    // MARK: - NCAA Regionals

    func generateRegionals(
        qualifiedTeams: [TeamStanding],
        allTeams: [Team],
        startDate: Date,
        seasonId: UUID
    ) -> [Game] {
        // 64 teams, 16 regionals of 4 teams each
        // Double elimination format

        var games: [Game] = []
        let calendar = Calendar.current

        // For simplicity, seed teams 1-64 based on record
        let seededTeams = qualifiedTeams.prefix(64)
        let regionalCount = 16
        let teamsPerRegional = 4

        for regional in 0..<min(regionalCount, seededTeams.count / teamsPerRegional) {
            let regionalStartIndex = regional * teamsPerRegional
            let regionalTeams = Array(seededTeams[regionalStartIndex..<min(regionalStartIndex + teamsPerRegional, seededTeams.count)])

            guard regionalTeams.count >= 2 else { continue }

            // Game 1: 1 seed vs 4 seed
            if regionalTeams.count >= 2 {
                let game1 = Game(
                    id: UUID(),
                    seasonId: seasonId,
                    homeTeamId: regionalTeams[0].teamId,
                    awayTeamId: regionalTeams.count > 3 ? regionalTeams[3].teamId : regionalTeams[1].teamId,
                    scheduledDate: startDate,
                    isConferenceGame: false,
                    isTournamentGame: true,
                    tournamentPhase: .regionals,
                    tournamentRound: 1,
                    regionalNumber: regional + 1
                )
                games.append(game1)
            }

            // Game 2: 2 seed vs 3 seed
            if regionalTeams.count >= 4 {
                let game2 = Game(
                    id: UUID(),
                    seasonId: seasonId,
                    homeTeamId: regionalTeams[1].teamId,
                    awayTeamId: regionalTeams[2].teamId,
                    scheduledDate: startDate,
                    isConferenceGame: false,
                    isTournamentGame: true,
                    tournamentPhase: .regionals,
                    tournamentRound: 1,
                    regionalNumber: regional + 1
                )
                games.append(game2)
            }
        }

        return games
    }

    // MARK: - Super Regionals

    func generateSuperRegionals(
        regionalWinners: [UUID],
        allTeams: [Team],
        startDate: Date,
        seasonId: UUID
    ) -> [Game] {
        // 16 teams, 8 matchups, best of 3
        var games: [Game] = []

        let matchupCount = min(8, regionalWinners.count / 2)

        for matchup in 0..<matchupCount {
            let team1Index = matchup * 2
            let team2Index = matchup * 2 + 1

            guard team1Index < regionalWinners.count && team2Index < regionalWinners.count else { continue }

            // Game 1 (and potentially 2-3 for best of 3)
            let game = Game(
                id: UUID(),
                seasonId: seasonId,
                homeTeamId: regionalWinners[team1Index],
                awayTeamId: regionalWinners[team2Index],
                scheduledDate: startDate,
                isConferenceGame: false,
                isTournamentGame: true,
                tournamentPhase: .superRegionals,
                tournamentRound: 1,
                superRegionalNumber: matchup + 1
            )
            games.append(game)
        }

        return games
    }

    // MARK: - College World Series

    func generateCollegeWorldSeries(
        superRegionalWinners: [UUID],
        allTeams: [Team],
        startDate: Date,
        seasonId: UUID
    ) -> [Game] {
        // 8 teams, double elimination bracket
        var games: [Game] = []

        guard superRegionalWinners.count >= 2 else { return [] }

        let calendar = Calendar.current

        // Opening round matchups (seeded 1-8)
        let matchups = [
            (0, 3), // 1 vs 4
            (1, 2), // 2 vs 3
            (4, 7), // 5 vs 8
            (5, 6)  // 6 vs 7
        ]

        for (i, (seed1, seed2)) in matchups.enumerated() {
            guard seed1 < superRegionalWinners.count && seed2 < superRegionalWinners.count else { continue }

            let game = Game(
                id: UUID(),
                seasonId: seasonId,
                homeTeamId: superRegionalWinners[seed1],
                awayTeamId: superRegionalWinners[seed2],
                scheduledDate: calendar.date(byAdding: .day, value: i / 2, to: startDate) ?? startDate,
                isConferenceGame: false,
                isTournamentGame: true,
                tournamentPhase: .collegeWorldSeries,
                tournamentRound: 1,
                cwsBracket: i < 2 ? "A" : "B"
            )
            games.append(game)
        }

        return games
    }

    // MARK: - Dynamic Game Generation

    func generateNextTournamentRound(
        completedGames: [Game],
        phase: SeasonPhase,
        round: Int,
        seasonId: UUID
    ) -> [Game] {
        // Generate next round games based on completed game results
        let phaseGames = completedGames.filter {
            $0.tournamentPhase == phase && $0.tournamentRound == round && $0.isComplete
        }

        var winners: [UUID] = []
        for game in phaseGames {
            if let homeScore = game.homeScore, let awayScore = game.awayScore {
                let winner = homeScore > awayScore ? game.homeTeamId : game.awayTeamId
                winners.append(winner)
            }
        }

        guard winners.count >= 2 else { return [] }

        var nextRoundGames: [Game] = []
        let calendar = Calendar.current
        let baseDate = phaseGames.first?.scheduledDate ?? Date()
        let nextDate = calendar.date(byAdding: .day, value: 1, to: baseDate) ?? baseDate

        // Pair up winners for next round
        for i in stride(from: 0, to: winners.count - 1, by: 2) {
            let game = Game(
                id: UUID(),
                seasonId: seasonId,
                homeTeamId: winners[i],
                awayTeamId: winners[i + 1],
                scheduledDate: nextDate,
                isConferenceGame: false,
                isTournamentGame: true,
                tournamentPhase: phase,
                tournamentRound: round + 1
            )
            nextRoundGames.append(game)
        }

        return nextRoundGames
    }
}
