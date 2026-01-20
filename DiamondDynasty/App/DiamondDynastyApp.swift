import SwiftUI

@main
struct DiamondDynastyApp: App {
    let persistenceController = PersistenceController.shared
    @StateObject private var gameManager = GameManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .environmentObject(gameManager)
        }
    }
}

// MARK: - Game Manager
class GameManager: ObservableObject {
    // Core state
    @Published var currentSeason: Season?
    @Published var userTeam: Team?
    @Published var teamColors: TeamColorScheme = .default
    @Published var isLoading = false
    @Published var hasExistingSave = false

    // League data
    @Published var allTeams: [Team] = []
    @Published var schedule: [Game] = []
    @Published var standings: [TeamStanding] = []

    // Rosters (keyed by team ID)
    @Published var teamHitters: [UUID: [PositionPlayer]] = [:]
    @Published var teamPitchers: [UUID: [Pitcher]] = [:]

    // Recruiting
    @Published var recruitingClass: [Prospect] = []
    @Published var recruitingPoints: Int = 100
    @Published var signedRecruits: [Prospect] = []

    // Tournament tracking
    @Published var tournamentGames: [Game] = []
    @Published var conferenceTournamentWinners: [UUID] = []
    @Published var regionalWinners: [UUID] = []
    @Published var superRegionalWinners: [UUID] = []
    @Published var userTeamEliminated: Bool = false

    // Offseason state
    @Published var offseasonReport: OffseasonManager.OffseasonReport?

    // Season stats tracking
    @Published var playerSeasonStats: [UUID: PlayerSeasonStats] = [:]
    @Published var pitcherSeasonStats: [UUID: PitcherSeasonStats] = [:]

    // Simulation
    let simulationEngine = BaseballSimulationEngine()

    private let dataManager = DataManager.shared
    private let playerGenerator = PlayerGenerator.shared
    private let scheduleGenerator = ScheduleGenerator.shared
    private let seasonManager = SeasonManager.shared
    private let offseasonManager = OffseasonManager.shared
    private let tournamentGenerator = TournamentGenerator.shared

    init() {
        checkForExistingSave()
    }

    func checkForExistingSave() {
        hasExistingSave = dataManager.hasExistingSave()
        if hasExistingSave {
            loadGame()
        }
    }

    func newGame(teamId: UUID) {
        isLoading = true

        Task {
            // Find the selected team from sample teams
            guard let selectedTeam = Team.sampleTeams.first(where: { $0.id == teamId }) else {
                await MainActor.run { self.isLoading = false }
                return
            }

            // Create all teams with the user's selection marked
            var teams = Team.sampleTeams.map { team -> Team in
                var mutableTeam = team
                if team.id == teamId {
                    return Team(
                        id: team.id,
                        name: team.name,
                        mascot: team.mascot,
                        abbreviation: team.abbreviation,
                        city: team.city,
                        state: team.state,
                        conference: team.conference,
                        primaryColor: team.primaryColor,
                        secondaryColor: team.secondaryColor,
                        prestige: team.prestige,
                        facilitiesRating: team.facilitiesRating,
                        academicsRating: team.academicsRating,
                        budgetRating: team.budgetRating,
                        isUserTeam: true
                    )
                }
                return team
            }

            // Generate rosters for all teams
            var hitters: [UUID: [PositionPlayer]] = [:]
            var pitchers: [UUID: [Pitcher]] = [:]

            for team in teams {
                let roster = playerGenerator.generateTeamRoster(teamId: team.id, prestige: team.prestige)
                hitters[team.id] = roster.hitters
                pitchers[team.id] = roster.pitchers
            }

            // Create season
            let season = Season(
                id: UUID(),
                year: 2026,
                currentDate: createSeasonStartDate(),
                phase: .preseason,
                userTeamId: teamId,
                weeklyRecruitingPoints: 100,
                remainingRecruitingPoints: 100
            )

            // Generate schedule
            let games = scheduleGenerator.generateSeasonSchedule(
                teams: teams,
                seasonId: season.id,
                startDate: season.currentDate
            )

            // Generate recruiting class
            let prospects = playerGenerator.generateRecruitingClass(quality: .average, year: 2027)

            // Calculate initial standings
            let initialStandings = teams.map { team in
                TeamStanding(
                    teamId: team.id,
                    teamName: team.fullName,
                    conferenceId: team.conference.id,
                    wins: 0,
                    losses: 0,
                    conferenceWins: 0,
                    conferenceLosses: 0,
                    runsScored: 0,
                    runsAllowed: 0,
                    streak: 0
                )
            }

            await MainActor.run {
                self.allTeams = teams
                self.teamHitters = hitters
                self.teamPitchers = pitchers
                self.currentSeason = season
                self.schedule = games
                self.recruitingClass = prospects
                self.standings = initialStandings

                if let userTeam = teams.first(where: { $0.isUserTeam }) {
                    self.userTeam = userTeam
                    self.teamColors = TeamColorScheme(
                        primary: Color(hex: userTeam.primaryColor),
                        secondary: Color(hex: userTeam.secondaryColor)
                    )
                }

                self.hasExistingSave = true
                self.isLoading = false
            }
        }
    }

    private func createSeasonStartDate() -> Date {
        var components = DateComponents()
        components.year = 2026
        components.month = 2
        components.day = 14
        return Calendar.current.date(from: components) ?? Date()
    }

    func loadGame() {
        // For now, just load from memory if we have data
        // In production, this would load from Core Data
        if let team = allTeams.first(where: { $0.isUserTeam }) {
            userTeam = team
            teamColors = TeamColorScheme(
                primary: Color(hex: team.primaryColor),
                secondary: Color(hex: team.secondaryColor)
            )
        }
    }

    func saveGame() {
        dataManager.save()
    }

    // MARK: - Roster Access

    func getHitters(for teamId: UUID) -> [PositionPlayer] {
        teamHitters[teamId] ?? []
    }

    func getPitchers(for teamId: UUID) -> [Pitcher] {
        teamPitchers[teamId] ?? []
    }

    func getUserHitters() -> [PositionPlayer] {
        guard let teamId = userTeam?.id else { return [] }
        return getHitters(for: teamId)
    }

    func getUserPitchers() -> [Pitcher] {
        guard let teamId = userTeam?.id else { return [] }
        return getPitchers(for: teamId)
    }

    // MARK: - Schedule Access

    func getUpcomingGames(limit: Int = 5) -> [Game] {
        guard let teamId = userTeam?.id else { return [] }
        return scheduleGenerator.getUpcomingGames(for: teamId, from: schedule, limit: limit)
    }

    func getNextGame() -> Game? {
        guard let teamId = userTeam?.id else { return nil }
        return scheduleGenerator.getNextGame(for: teamId, from: schedule)
    }

    func getTeamRecord() -> (wins: Int, losses: Int, confWins: Int, confLosses: Int) {
        guard let teamId = userTeam?.id else { return (0, 0, 0, 0) }
        return scheduleGenerator.calculateRecord(for: teamId, from: schedule)
    }

    func getTeam(by id: UUID) -> Team? {
        allTeams.first { $0.id == id }
    }

    // MARK: - Game Simulation

    func simulateGame(_ game: Game) -> GameResult? {
        guard let homeTeam = getTeam(by: game.homeTeamId),
              let awayTeam = getTeam(by: game.awayTeamId) else {
            return nil
        }

        let homeHitters = getHitters(for: homeTeam.id)
        let homePitchers = getPitchers(for: homeTeam.id)
        let awayHitters = getHitters(for: awayTeam.id)
        let awayPitchers = getPitchers(for: awayTeam.id)

        let result = simulationEngine.simulateGame(
            homeTeam: homeTeam,
            homeLineup: Array(homeHitters.prefix(9)),
            homePitchers: homePitchers,
            awayTeam: awayTeam,
            awayLineup: Array(awayHitters.prefix(9)),
            awayPitchers: awayPitchers
        )

        // Update game with result
        if let index = schedule.firstIndex(where: { $0.id == game.id }) {
            schedule[index].homeScore = result.homeScore
            schedule[index].awayScore = result.awayScore
            schedule[index].isComplete = true
            schedule[index].innings = result.innings

            // Update standings
            updateStandings(game: schedule[index], result: result)
        }

        // Accumulate season stats
        accumulatePlayerStats(result: result)
        accumulatePitcherStats(result: result)

        return result
    }

    private func accumulatePlayerStats(result: GameResult) {
        for gameStats in result.playerStats {
            if playerSeasonStats[gameStats.playerId] == nil {
                playerSeasonStats[gameStats.playerId] = PlayerSeasonStats(playerId: gameStats.playerId)
            }

            playerSeasonStats[gameStats.playerId]?.games += 1
            playerSeasonStats[gameStats.playerId]?.atBats += gameStats.atBats
            playerSeasonStats[gameStats.playerId]?.runs += gameStats.runs
            playerSeasonStats[gameStats.playerId]?.hits += gameStats.hits
            playerSeasonStats[gameStats.playerId]?.doubles += gameStats.doubles
            playerSeasonStats[gameStats.playerId]?.triples += gameStats.triples
            playerSeasonStats[gameStats.playerId]?.homeRuns += gameStats.homeRuns
            playerSeasonStats[gameStats.playerId]?.rbi += gameStats.rbi
            playerSeasonStats[gameStats.playerId]?.walks += gameStats.walks
            playerSeasonStats[gameStats.playerId]?.strikeouts += gameStats.strikeouts
            playerSeasonStats[gameStats.playerId]?.stolenBases += gameStats.stolenBases
            playerSeasonStats[gameStats.playerId]?.caughtStealing += gameStats.caughtStealing
        }
    }

    private func accumulatePitcherStats(result: GameResult) {
        for gameStats in result.pitcherStats {
            if pitcherSeasonStats[gameStats.pitcherId] == nil {
                pitcherSeasonStats[gameStats.pitcherId] = PitcherSeasonStats(pitcherId: gameStats.pitcherId)
            }

            pitcherSeasonStats[gameStats.pitcherId]?.games += 1
            pitcherSeasonStats[gameStats.pitcherId]?.inningsPitched += gameStats.inningsPitched
            pitcherSeasonStats[gameStats.pitcherId]?.hitsAllowed += gameStats.hitsAllowed
            pitcherSeasonStats[gameStats.pitcherId]?.runsAllowed += gameStats.runsAllowed
            pitcherSeasonStats[gameStats.pitcherId]?.earnedRuns += gameStats.earnedRuns
            pitcherSeasonStats[gameStats.pitcherId]?.walksAllowed += gameStats.walksAllowed
            pitcherSeasonStats[gameStats.pitcherId]?.strikeouts += gameStats.strikeouts
            pitcherSeasonStats[gameStats.pitcherId]?.homeRunsAllowed += gameStats.homeRunsAllowed

            if gameStats.isWin {
                pitcherSeasonStats[gameStats.pitcherId]?.wins += 1
            }
            if gameStats.isLoss {
                pitcherSeasonStats[gameStats.pitcherId]?.losses += 1
            }
            if gameStats.isSave {
                pitcherSeasonStats[gameStats.pitcherId]?.saves += 1
            }
        }
    }

    private func updateStandings(game: Game, result: GameResult) {
        // Update home team
        if let homeIndex = standings.firstIndex(where: { $0.teamId == game.homeTeamId }) {
            if result.homeScore > result.awayScore {
                standings[homeIndex].wins += 1
                standings[homeIndex].streak = max(1, standings[homeIndex].streak + 1)
                if game.isConferenceGame { standings[homeIndex].conferenceWins += 1 }
            } else {
                standings[homeIndex].losses += 1
                standings[homeIndex].streak = min(-1, standings[homeIndex].streak - 1)
                if game.isConferenceGame { standings[homeIndex].conferenceLosses += 1 }
            }
            standings[homeIndex].runsScored += result.homeScore
            standings[homeIndex].runsAllowed += result.awayScore
        }

        // Update away team
        if let awayIndex = standings.firstIndex(where: { $0.teamId == game.awayTeamId }) {
            if result.awayScore > result.homeScore {
                standings[awayIndex].wins += 1
                standings[awayIndex].streak = max(1, standings[awayIndex].streak + 1)
                if game.isConferenceGame { standings[awayIndex].conferenceWins += 1 }
            } else {
                standings[awayIndex].losses += 1
                standings[awayIndex].streak = min(-1, standings[awayIndex].streak - 1)
                if game.isConferenceGame { standings[awayIndex].conferenceLosses += 1 }
            }
            standings[awayIndex].runsScored += result.awayScore
            standings[awayIndex].runsAllowed += result.homeScore
        }

        // Sort standings by wins
        standings.sort { ($0.wins, -$0.losses) > ($1.wins, -$1.losses) }
    }

    // MARK: - Recruiting

    func scoutProspect(_ prospect: Prospect) -> Prospect? {
        guard recruitingPoints >= 10 else { return nil }

        recruitingPoints -= 10

        if let index = recruitingClass.firstIndex(where: { $0.id == prospect.id }) {
            // Reveal scouted ratings
            recruitingClass[index].scoutedOverall = recruitingClass[index].trueOverall + Int.random(in: -5...5)
            recruitingClass[index].scoutedPotential = recruitingClass[index].truePotential + Int.random(in: -8...8)

            // Reveal some individual ratings
            let keysToReveal = Array(recruitingClass[index].trueRatings.keys.shuffled().prefix(3))
            for key in keysToReveal {
                if let trueValue = recruitingClass[index].trueRatings[key] {
                    recruitingClass[index].scoutedRatings[key] = trueValue + Int.random(in: -3...3)
                }
            }

            return recruitingClass[index]
        }

        return nil
    }

    func contactProspect(_ prospect: Prospect) -> Bool {
        guard recruitingPoints >= 5, let teamId = userTeam?.id else { return false }

        recruitingPoints -= 5

        if let index = recruitingClass.firstIndex(where: { $0.id == prospect.id }) {
            let currentInterest = recruitingClass[index].interestLevels[teamId] ?? 30
            let boost = Int.random(in: 3...8)
            recruitingClass[index].interestLevels[teamId] = min(100, currentInterest + boost)
            return true
        }

        return false
    }

    func offerScholarship(to prospect: Prospect) -> Bool {
        guard let teamId = userTeam?.id else { return false }

        if let index = recruitingClass.firstIndex(where: { $0.id == prospect.id }) {
            recruitingClass[index].offeredBy.insert(teamId)
            return true
        }

        return false
    }

    func advanceWeek() {
        // Replenish recruiting points
        recruitingPoints = min(recruitingPoints + 25, 100)

        // Advance date
        if var season = currentSeason {
            season.currentDate = Calendar.current.date(byAdding: .day, value: 7, to: season.currentDate) ?? season.currentDate
            currentSeason = season
        }

        // Process prospect commitments each week
        processWeeklyRecruitingUpdates()
    }

    // MARK: - Season Phase Management

    func canAdvancePhase() -> Bool {
        guard let season = currentSeason else { return false }

        return seasonManager.canAdvancePhase(
            currentPhase: season.phase,
            schedule: schedule,
            userTeamId: season.userTeamId,
            tournamentGames: tournamentGames,
            userTeamEliminated: userTeamEliminated
        )
    }

    func advancePhase() {
        guard var season = currentSeason,
              let nextPhase = seasonManager.nextPhase(for: season.phase) else { return }

        season.phase = nextPhase
        season.currentDate = seasonManager.getPhaseStartDate(for: nextPhase, seasonYear: season.year)
        currentSeason = season

        // Handle phase-specific logic
        switch nextPhase {
        case .regularSeason:
            // Season starts - reset userTeamEliminated
            userTeamEliminated = false

        case .conferenceTournament:
            generateConferenceTournaments()

        case .regionals:
            generateRegionals()

        case .superRegionals:
            generateSuperRegionals()

        case .collegeWorldSeries:
            generateCollegeWorldSeries()

        case .offseason:
            processOffseason()

        default:
            break
        }
    }

    // MARK: - Tournament Generation

    private func generateConferenceTournaments() {
        guard let season = currentSeason else { return }

        // Get unique conferences
        let conferences = Set(allTeams.map { $0.conference.id })

        var allTournamentGames: [Game] = []

        for conferenceId in conferences {
            let games = tournamentGenerator.generateConferenceTournament(
                conferenceId: conferenceId,
                teams: allTeams,
                standings: standings,
                startDate: season.currentDate,
                seasonId: season.id
            )
            allTournamentGames.append(contentsOf: games)
        }

        tournamentGames = allTournamentGames
    }

    private func generateRegionals() {
        guard let season = currentSeason else { return }

        // Get qualified teams (conference champs + at-large bids)
        let qualified = seasonManager.getNCAATournamentTeams(
            standings: standings,
            allTeams: allTeams,
            tournamentWinners: conferenceTournamentWinners
        )

        let games = tournamentGenerator.generateRegionals(
            qualifiedTeams: qualified,
            allTeams: allTeams,
            startDate: season.currentDate,
            seasonId: season.id
        )

        tournamentGames.append(contentsOf: games)

        // Check if user team qualified
        if let userTeamId = userTeam?.id {
            userTeamEliminated = !qualified.contains { $0.teamId == userTeamId }
        }
    }

    private func generateSuperRegionals() {
        guard let season = currentSeason else { return }

        let games = tournamentGenerator.generateSuperRegionals(
            regionalWinners: regionalWinners,
            allTeams: allTeams,
            startDate: season.currentDate,
            seasonId: season.id
        )

        tournamentGames.append(contentsOf: games)
    }

    private func generateCollegeWorldSeries() {
        guard let season = currentSeason else { return }

        let games = tournamentGenerator.generateCollegeWorldSeries(
            superRegionalWinners: superRegionalWinners,
            allTeams: allTeams,
            startDate: season.currentDate,
            seasonId: season.id
        )

        tournamentGames.append(contentsOf: games)
    }

    // MARK: - Offseason Processing

    private func processOffseason() {
        guard let teamId = userTeam?.id,
              let team = userTeam else { return }

        // Finalize recruiting - sign all committed prospects
        let signedProspects = signedRecruits.isEmpty ? finalizeSigningDay() : signedRecruits

        // Get current roster
        let currentHitters = teamHitters[teamId] ?? []
        let currentPitchers = teamPitchers[teamId] ?? []

        // Process offseason
        let (newHitters, newPitchers, report) = offseasonManager.processOffseason(
            hitters: currentHitters,
            pitchers: currentPitchers,
            signedProspects: signedProspects,
            teamPrestige: team.prestige
        )

        // Update roster
        teamHitters[teamId] = newHitters
        teamPitchers[teamId] = newPitchers

        // Store report for UI
        offseasonReport = report

        // Reset for next season
        signedRecruits = []
        tournamentGames = []
        conferenceTournamentWinners = []
        regionalWinners = []
        superRegionalWinners = []
        userTeamEliminated = false
    }

    func startNewSeason() {
        guard var season = currentSeason else { return }

        // Increment year
        season.year += 1
        season.phase = .preseason
        season.currentDate = seasonManager.getPhaseStartDate(for: .preseason, seasonYear: season.year)
        currentSeason = season

        // Generate new schedule
        let newGames = scheduleGenerator.generateSeasonSchedule(
            teams: allTeams,
            seasonId: season.id,
            startDate: seasonManager.getPhaseStartDate(for: .regularSeason, seasonYear: season.year)
        )
        schedule = newGames

        // Generate new recruiting class
        let quality: DraftClassQuality = DraftClassQuality.allCases.randomElement() ?? .average
        recruitingClass = playerGenerator.generateRecruitingClass(quality: quality, year: season.year + 1)

        // Reset standings
        standings = allTeams.map { team in
            TeamStanding(
                teamId: team.id,
                teamName: team.fullName,
                conferenceId: team.conference.id,
                wins: 0,
                losses: 0,
                conferenceWins: 0,
                conferenceLosses: 0,
                runsScored: 0,
                runsAllowed: 0,
                streak: 0
            )
        }

        // Clear offseason report and reset stats
        offseasonReport = nil
        recruitingPoints = 100
        playerSeasonStats = [:]
        pitcherSeasonStats = [:]
    }

    // MARK: - Stats Access
    func getPlayerSeasonStats(_ playerId: UUID) -> PlayerSeasonStats? {
        playerSeasonStats[playerId]
    }

    func getPitcherSeasonStats(_ pitcherId: UUID) -> PitcherSeasonStats? {
        pitcherSeasonStats[pitcherId]
    }

    // MARK: - Enhanced Recruiting

    private func processWeeklyRecruitingUpdates() {
        guard let teamId = userTeam?.id else { return }

        // Process each uncommitted prospect
        for i in recruitingClass.indices {
            guard recruitingClass[i].committedTeamId == nil else { continue }

            // Check for commitment to any team (including AI teams)
            if let committedTo = checkForCommitment(prospect: recruitingClass[i]) {
                recruitingClass[i].committedTeamId = committedTo

                // If committed to user's team, add to signed recruits
                if committedTo == teamId {
                    signedRecruits.append(recruitingClass[i])
                }
            }
        }
    }

    private func checkForCommitment(prospect: Prospect) -> UUID? {
        // Find the team with highest interest that has offered
        let offeredTeams = prospect.offeredBy

        guard !offeredTeams.isEmpty else { return nil }

        // Calculate commitment chances
        var bestTeam: UUID?
        var bestChance: Double = 0

        for teamId in offeredTeams {
            let interest = prospect.interestLevels[teamId] ?? 0

            // Need at least 70% interest to consider committing
            guard interest >= 70 else { continue }

            // Chance to commit this week based on interest
            let commitChance = Double(interest - 60) / 100.0 * 0.15 // 15% max per week

            if commitChance > bestChance && Double.random(in: 0...1) < commitChance {
                bestChance = commitChance
                bestTeam = teamId
            }
        }

        return bestTeam
    }

    func finalizeSigningDay() -> [Prospect] {
        guard let teamId = userTeam?.id else { return [] }

        var signedToUser: [Prospect] = []

        // Process all uncommitted prospects with offers
        for i in recruitingClass.indices {
            guard recruitingClass[i].committedTeamId == nil,
                  !recruitingClass[i].offeredBy.isEmpty else { continue }

            // Pick the team with highest interest
            var bestTeam: UUID?
            var bestInterest = 0

            for offeredTeamId in recruitingClass[i].offeredBy {
                let interest = recruitingClass[i].interestLevels[offeredTeamId] ?? 0
                if interest > bestInterest {
                    bestInterest = interest
                    bestTeam = offeredTeamId
                }
            }

            if let selectedTeam = bestTeam {
                recruitingClass[i].committedTeamId = selectedTeam

                if selectedTeam == teamId {
                    signedToUser.append(recruitingClass[i])
                }
            }
        }

        return signedToUser + signedRecruits
    }

    // MARK: - Tournament Game Simulation

    func simulateTournamentGame(_ game: Game) -> GameResult? {
        guard let result = simulateGame(game) else { return nil }

        // Update tournament tracking
        if let index = tournamentGames.firstIndex(where: { $0.id == game.id }) {
            tournamentGames[index].homeScore = result.homeScore
            tournamentGames[index].awayScore = result.awayScore
            tournamentGames[index].isComplete = true
            tournamentGames[index].innings = result.innings
        }

        // Track winners for advancement
        let winnerId = result.homeScore > result.awayScore ? game.homeTeamId : game.awayTeamId
        let loserId = result.homeScore > result.awayScore ? game.awayTeamId : game.homeTeamId

        // Check if user team was eliminated
        if let userTeamId = userTeam?.id, loserId == userTeamId {
            // In double elimination, need to track losses more carefully
            // For simplicity, assume single elimination for now
            userTeamEliminated = true
        }

        // Track winners by phase
        switch game.tournamentPhase {
        case .conferenceTournament:
            // Check if this was the conference championship
            let confGames = tournamentGames.filter {
                $0.tournamentPhase == .conferenceTournament &&
                $0.isConferenceGame == game.isConferenceGame
            }
            let maxRound = confGames.map { $0.tournamentRound ?? 0 }.max() ?? 0
            if game.tournamentRound == maxRound {
                conferenceTournamentWinners.append(winnerId)
            }

        case .regionals:
            // Regional winners after final round
            let regionalGames = tournamentGames.filter {
                $0.tournamentPhase == .regionals &&
                $0.regionalNumber == game.regionalNumber
            }
            let maxRound = regionalGames.map { $0.tournamentRound ?? 0 }.max() ?? 0
            if game.tournamentRound == maxRound {
                regionalWinners.append(winnerId)
            }

        case .superRegionals:
            // Super regional winners
            superRegionalWinners.append(winnerId)

        default:
            break
        }

        // Generate next round games if needed
        if let phase = game.tournamentPhase, let round = game.tournamentRound {
            let nextGames = tournamentGenerator.generateNextTournamentRound(
                completedGames: tournamentGames,
                phase: phase,
                round: round,
                seasonId: game.seasonId
            )
            tournamentGames.append(contentsOf: nextGames)
        }

        return result
    }

    // MARK: - Simulate Remaining Games

    func simulateWeek() {
        guard let season = currentSeason, let teamId = userTeam?.id else { return }

        // Get games within the next week that aren't user games
        let calendar = Calendar.current
        let weekFromNow = calendar.date(byAdding: .day, value: 7, to: season.currentDate) ?? season.currentDate

        let gamesToSimulate = schedule.filter { game in
            !game.isComplete &&
            game.homeTeamId != teamId &&
            game.awayTeamId != teamId &&
            game.scheduledDate <= weekFromNow
        }

        for game in gamesToSimulate {
            _ = simulateGame(game)
        }

        // Also simulate tournament games that don't involve user
        if season.phase.isTournament {
            let tourneyGamesToSim = tournamentGames.filter { game in
                !game.isComplete &&
                game.homeTeamId != teamId &&
                game.awayTeamId != teamId &&
                game.scheduledDate <= weekFromNow
            }

            for game in tourneyGamesToSim {
                _ = simulateTournamentGame(game)
            }
        }

        advanceWeek()
    }
}

// MARK: - Team Standing
struct TeamStanding: Identifiable {
    let id = UUID()
    let teamId: UUID
    let teamName: String
    let conferenceId: UUID
    var wins: Int
    var losses: Int
    var conferenceWins: Int
    var conferenceLosses: Int
    var runsScored: Int
    var runsAllowed: Int
    var streak: Int

    var winPercentage: Double {
        guard wins + losses > 0 else { return 0 }
        return Double(wins) / Double(wins + losses)
    }

    var runDifferential: Int {
        runsScored - runsAllowed
    }

    var streakDisplay: String {
        if streak > 0 {
            return "W\(streak)"
        } else if streak < 0 {
            return "L\(abs(streak))"
        }
        return "-"
    }
}

// MARK: - Season Stats
struct PlayerSeasonStats: Identifiable {
    let id = UUID()
    var playerId: UUID
    var games: Int = 0
    var atBats: Int = 0
    var runs: Int = 0
    var hits: Int = 0
    var doubles: Int = 0
    var triples: Int = 0
    var homeRuns: Int = 0
    var rbi: Int = 0
    var walks: Int = 0
    var strikeouts: Int = 0
    var stolenBases: Int = 0
    var caughtStealing: Int = 0

    var average: Double {
        guard atBats > 0 else { return 0 }
        return Double(hits) / Double(atBats)
    }

    var onBasePercentage: Double {
        let pa = atBats + walks
        guard pa > 0 else { return 0 }
        return Double(hits + walks) / Double(pa)
    }

    var sluggingPercentage: Double {
        guard atBats > 0 else { return 0 }
        let singles = hits - doubles - triples - homeRuns
        let totalBases = singles + (doubles * 2) + (triples * 3) + (homeRuns * 4)
        return Double(totalBases) / Double(atBats)
    }

    var ops: Double {
        onBasePercentage + sluggingPercentage
    }

    var averageFormatted: String {
        guard atBats > 0 else { return ".---" }
        let avg = average
        if avg >= 1.0 {
            return String(format: "%.3f", avg)
        }
        return String(format: ".%03d", Int(avg * 1000))
    }
}

struct PitcherSeasonStats: Identifiable {
    let id = UUID()
    var pitcherId: UUID
    var games: Int = 0
    var gamesStarted: Int = 0
    var wins: Int = 0
    var losses: Int = 0
    var saves: Int = 0
    var inningsPitched: Double = 0
    var hitsAllowed: Int = 0
    var runsAllowed: Int = 0
    var earnedRuns: Int = 0
    var walksAllowed: Int = 0
    var strikeouts: Int = 0
    var homeRunsAllowed: Int = 0

    var era: Double {
        guard inningsPitched > 0 else { return 0 }
        return (Double(earnedRuns) / inningsPitched) * 9.0
    }

    var whip: Double {
        guard inningsPitched > 0 else { return 0 }
        return Double(walksAllowed + hitsAllowed) / inningsPitched
    }

    var eraFormatted: String {
        guard inningsPitched > 0 else { return "-.--" }
        let e = era
        if e >= 10 {
            return String(format: "%.1f", e)
        }
        return String(format: "%.2f", e)
    }

    var recordFormatted: String {
        "\(wins)-\(losses)"
    }
}
