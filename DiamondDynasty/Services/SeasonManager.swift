import Foundation

class SeasonManager {
    static let shared = SeasonManager()
    private init() {}

    // MARK: - Phase Transitions

    func nextPhase(for phase: SeasonPhase) -> SeasonPhase? {
        switch phase {
        case .preseason:
            return .regularSeason
        case .regularSeason:
            return .conferenceTournament
        case .conferenceTournament:
            return .regionals
        case .regionals:
            return .superRegionals
        case .superRegionals:
            return .collegeWorldSeries
        case .collegeWorldSeries:
            return .offseason
        case .offseason:
            return nil // New season starts fresh
        }
    }

    func canAdvancePhase(
        currentPhase: SeasonPhase,
        schedule: [Game],
        userTeamId: UUID,
        tournamentGames: [Game] = [],
        userTeamEliminated: Bool = false
    ) -> Bool {
        switch currentPhase {
        case .preseason:
            return true // Can always start the season

        case .regularSeason:
            return areAllRegularSeasonGamesComplete(schedule: schedule)

        case .conferenceTournament, .regionals, .superRegionals, .collegeWorldSeries:
            // Can advance if user is eliminated or tournament is complete
            if userTeamEliminated {
                return true
            }
            return areTournamentGamesComplete(games: tournamentGames, phase: currentPhase)

        case .offseason:
            return true // Can always start new season from offseason
        }
    }

    func areAllRegularSeasonGamesComplete(schedule: [Game]) -> Bool {
        let regularSeasonGames = schedule.filter { !$0.isTournamentGame }
        return !regularSeasonGames.isEmpty && regularSeasonGames.allSatisfy { $0.isComplete }
    }

    func areTournamentGamesComplete(games: [Game], phase: SeasonPhase) -> Bool {
        let phaseGames = games.filter { $0.tournamentPhase == phase }
        return !phaseGames.isEmpty && phaseGames.allSatisfy { $0.isComplete }
    }

    // MARK: - Season Start/End Dates

    func getPhaseStartDate(for phase: SeasonPhase, seasonYear: Int) -> Date {
        var components = DateComponents()
        components.year = seasonYear

        switch phase {
        case .preseason:
            components.month = 2
            components.day = 1
        case .regularSeason:
            components.month = 2
            components.day = 14
        case .conferenceTournament:
            components.month = 5
            components.day = 20
        case .regionals:
            components.month = 5
            components.day = 31
        case .superRegionals:
            components.month = 6
            components.day = 7
        case .collegeWorldSeries:
            components.month = 6
            components.day = 14
        case .offseason:
            components.month = 6
            components.day = 25
        }

        return Calendar.current.date(from: components) ?? Date()
    }

    // MARK: - Tournament Qualification

    func getConferenceTournamentTeams(standings: [TeamStanding], conferenceId: UUID, teamCount: Int = 8) -> [TeamStanding] {
        return standings
            .filter { $0.conferenceId == conferenceId }
            .sorted { ($0.conferenceWins, -$0.conferenceLosses, $0.wins) > ($1.conferenceWins, -$1.conferenceLosses, $1.wins) }
            .prefix(teamCount)
            .map { $0 }
    }

    func getNCAATournamentTeams(standings: [TeamStanding], allTeams: [Team], tournamentWinners: [UUID], atLargeBids: Int = 48) -> [TeamStanding] {
        // Auto-bids from conference tournament winners
        var qualifiedTeamIds = Set(tournamentWinners)

        // At-large bids go to best remaining teams
        let atLargeTeams = standings
            .filter { !qualifiedTeamIds.contains($0.teamId) }
            .sorted { ($0.wins, -$0.losses, $0.winPercentage) > ($1.wins, -$1.losses, $1.winPercentage) }
            .prefix(atLargeBids)

        qualifiedTeamIds.formUnion(atLargeTeams.map { $0.teamId })

        return standings.filter { qualifiedTeamIds.contains($0.teamId) }
            .sorted { ($0.wins, -$0.losses) > ($1.wins, -$1.losses) }
    }

    // MARK: - Season Record Summary

    struct SeasonSummary {
        let wins: Int
        let losses: Int
        let conferenceWins: Int
        let conferenceLosses: Int
        let tournamentResult: String
        let finalRanking: Int?
    }

    func createSeasonSummary(
        standing: TeamStanding,
        tournamentPhaseReached: SeasonPhase,
        wonChampionship: Bool
    ) -> SeasonSummary {
        let tournamentResult: String
        switch tournamentPhaseReached {
        case .collegeWorldSeries:
            tournamentResult = wonChampionship ? "National Champions" : "CWS Participant"
        case .superRegionals:
            tournamentResult = "Super Regional"
        case .regionals:
            tournamentResult = "Regional"
        case .conferenceTournament:
            tournamentResult = "Conference Tournament"
        default:
            tournamentResult = "Did Not Qualify"
        }

        return SeasonSummary(
            wins: standing.wins,
            losses: standing.losses,
            conferenceWins: standing.conferenceWins,
            conferenceLosses: standing.conferenceLosses,
            tournamentResult: tournamentResult,
            finalRanking: nil
        )
    }
}

// MARK: - Season Phase Extensions
extension SeasonPhase {
    var order: Int {
        switch self {
        case .preseason: return 0
        case .regularSeason: return 1
        case .conferenceTournament: return 2
        case .regionals: return 3
        case .superRegionals: return 4
        case .collegeWorldSeries: return 5
        case .offseason: return 6
        }
    }

    var isTournament: Bool {
        switch self {
        case .conferenceTournament, .regionals, .superRegionals, .collegeWorldSeries:
            return true
        default:
            return false
        }
    }

    var isPlayable: Bool {
        switch self {
        case .regularSeason, .conferenceTournament, .regionals, .superRegionals, .collegeWorldSeries:
            return true
        default:
            return false
        }
    }
}
