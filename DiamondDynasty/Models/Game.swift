import Foundation

struct Game: Identifiable, Codable {
    let id: UUID
    var seasonId: UUID
    var homeTeamId: UUID
    var awayTeamId: UUID
    var scheduledDate: Date
    var isConferenceGame: Bool
    var isPostseason: Bool
    var tournamentName: String?

    // Tournament tracking
    var isTournamentGame: Bool
    var tournamentPhase: SeasonPhase?
    var tournamentRound: Int?
    var regionalNumber: Int?
    var superRegionalNumber: Int?
    var cwsBracket: String?          // "A" or "B" for CWS bracket

    // Results (nil if not played)
    var homeScore: Int?
    var awayScore: Int?
    var isComplete: Bool
    var innings: Int?               // For extra innings

    // Box score stored separately
    var boxScoreId: UUID?

    var isPlayed: Bool {
        isComplete && homeScore != nil && awayScore != nil
    }

    var winner: UUID? {
        guard isComplete, let home = homeScore, let away = awayScore else { return nil }
        return home > away ? homeTeamId : awayTeamId
    }

    var loser: UUID? {
        guard isComplete, let home = homeScore, let away = awayScore else { return nil }
        return home > away ? awayTeamId : homeTeamId
    }

    init(
        id: UUID = UUID(),
        seasonId: UUID,
        homeTeamId: UUID,
        awayTeamId: UUID,
        scheduledDate: Date,
        isConferenceGame: Bool = false,
        isPostseason: Bool = false,
        tournamentName: String? = nil,
        isTournamentGame: Bool = false,
        tournamentPhase: SeasonPhase? = nil,
        tournamentRound: Int? = nil,
        regionalNumber: Int? = nil,
        superRegionalNumber: Int? = nil,
        cwsBracket: String? = nil,
        homeScore: Int? = nil,
        awayScore: Int? = nil,
        isComplete: Bool = false,
        innings: Int? = nil,
        boxScoreId: UUID? = nil
    ) {
        self.id = id
        self.seasonId = seasonId
        self.homeTeamId = homeTeamId
        self.awayTeamId = awayTeamId
        self.scheduledDate = scheduledDate
        self.isConferenceGame = isConferenceGame
        self.isPostseason = isPostseason
        self.tournamentName = tournamentName
        self.isTournamentGame = isTournamentGame
        self.tournamentPhase = tournamentPhase
        self.tournamentRound = tournamentRound
        self.regionalNumber = regionalNumber
        self.superRegionalNumber = superRegionalNumber
        self.cwsBracket = cwsBracket
        self.homeScore = homeScore
        self.awayScore = awayScore
        self.isComplete = isComplete
        self.innings = innings
        self.boxScoreId = boxScoreId
    }
}

struct BoxScore: Identifiable, Codable {
    let id: UUID
    var gameId: UUID

    var lineScore: [[Int]]          // [away, home] x innings
    var playerStats: [PlayerGameStats]
    var pitcherStats: [PitcherGameStats]
    var playByPlay: [PlayByPlayEvent]

    init(
        id: UUID = UUID(),
        gameId: UUID,
        lineScore: [[Int]] = [],
        playerStats: [PlayerGameStats] = [],
        pitcherStats: [PitcherGameStats] = [],
        playByPlay: [PlayByPlayEvent] = []
    ) {
        self.id = id
        self.gameId = gameId
        self.lineScore = lineScore
        self.playerStats = playerStats
        self.pitcherStats = pitcherStats
        self.playByPlay = playByPlay
    }
}

struct PlayerGameStats: Identifiable, Codable {
    let id: UUID
    var playerId: UUID
    var atBats: Int
    var runs: Int
    var hits: Int
    var doubles: Int
    var triples: Int
    var homeRuns: Int
    var rbi: Int
    var walks: Int
    var strikeouts: Int
    var stolenBases: Int
    var caughtStealing: Int

    var average: Double {
        guard atBats > 0 else { return 0 }
        return Double(hits) / Double(atBats)
    }

    init(
        id: UUID = UUID(),
        playerId: UUID,
        atBats: Int = 0,
        runs: Int = 0,
        hits: Int = 0,
        doubles: Int = 0,
        triples: Int = 0,
        homeRuns: Int = 0,
        rbi: Int = 0,
        walks: Int = 0,
        strikeouts: Int = 0,
        stolenBases: Int = 0,
        caughtStealing: Int = 0
    ) {
        self.id = id
        self.playerId = playerId
        self.atBats = atBats
        self.runs = runs
        self.hits = hits
        self.doubles = doubles
        self.triples = triples
        self.homeRuns = homeRuns
        self.rbi = rbi
        self.walks = walks
        self.strikeouts = strikeouts
        self.stolenBases = stolenBases
        self.caughtStealing = caughtStealing
    }
}

struct PitcherGameStats: Identifiable, Codable {
    let id: UUID
    var pitcherId: UUID
    var inningsPitched: Double
    var hitsAllowed: Int
    var runsAllowed: Int
    var earnedRuns: Int
    var walksAllowed: Int
    var strikeouts: Int
    var homeRunsAllowed: Int
    var pitchCount: Int
    var isWin: Bool
    var isLoss: Bool
    var isSave: Bool

    var era: Double {
        guard inningsPitched > 0 else { return 0 }
        return (Double(earnedRuns) / inningsPitched) * 9.0
    }

    init(
        id: UUID = UUID(),
        pitcherId: UUID,
        inningsPitched: Double = 0,
        hitsAllowed: Int = 0,
        runsAllowed: Int = 0,
        earnedRuns: Int = 0,
        walksAllowed: Int = 0,
        strikeouts: Int = 0,
        homeRunsAllowed: Int = 0,
        pitchCount: Int = 0,
        isWin: Bool = false,
        isLoss: Bool = false,
        isSave: Bool = false
    ) {
        self.id = id
        self.pitcherId = pitcherId
        self.inningsPitched = inningsPitched
        self.hitsAllowed = hitsAllowed
        self.runsAllowed = runsAllowed
        self.earnedRuns = earnedRuns
        self.walksAllowed = walksAllowed
        self.strikeouts = strikeouts
        self.homeRunsAllowed = homeRunsAllowed
        self.pitchCount = pitchCount
        self.isWin = isWin
        self.isLoss = isLoss
        self.isSave = isSave
    }
}

struct PlayByPlayEvent: Identifiable, Codable {
    let id: UUID
    var inning: Int
    var isTopHalf: Bool
    var batter: String
    var pitcher: String
    var result: String
    var runnersScored: [String]
    var description: String

    init(
        id: UUID = UUID(),
        inning: Int,
        isTopHalf: Bool,
        batter: String,
        pitcher: String,
        result: String,
        runnersScored: [String] = [],
        description: String = ""
    ) {
        self.id = id
        self.inning = inning
        self.isTopHalf = isTopHalf
        self.batter = batter
        self.pitcher = pitcher
        self.result = result
        self.runnersScored = runnersScored
        self.description = description
    }
}

struct GameResult {
    var homeScore: Int
    var awayScore: Int
    var innings: Int
    var playerStats: [PlayerGameStats]
    var pitcherStats: [PitcherGameStats]
    var playByPlay: [PlayByPlayEvent]
}
