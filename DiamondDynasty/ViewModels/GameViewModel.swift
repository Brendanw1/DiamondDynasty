import SwiftUI
import Combine
import os.log

@MainActor
class GameViewModel: ObservableObject {
    @Published var currentGame: Game?
    @Published var gameResult: GameResult?
    @Published var isSimulating = false
    @Published var currentInning = 1
    @Published var isTopHalf = true
    @Published var homeScore = 0
    @Published var awayScore = 0
    @Published var playByPlay: [PlayByPlayEvent] = []
    @Published var errorMessage: String?
    @Published var showError = false

    private let simulationEngine: BaseballSimulationEngine
    private let logger = Logger(subsystem: "DiamondDynasty", category: "GameViewModel")

    init(simulationEngine: BaseballSimulationEngine = BaseballSimulationEngine()) {
        self.simulationEngine = simulationEngine
    }

    func startGame(_ game: Game) {
        currentGame = game
        homeScore = 0
        awayScore = 0
        currentInning = 1
        isTopHalf = true
        playByPlay = []
        gameResult = nil
    }

    func simulateNextInning() {
        guard !isSimulating else { return }
        isSimulating = true

        // Simulate inning logic would go here
        // This is a placeholder

        isSimulating = false
    }

    func simulateToEnd() {
        guard !isSimulating else { return }
        isSimulating = true

        // Simulate rest of game
        // This is a placeholder

        isSimulating = false
    }

    func simulateFullGame(
        homeTeam: Team,
        homeLineup: [PositionPlayer],
        homePitchers: [Pitcher],
        awayTeam: Team,
        awayLineup: [PositionPlayer],
        awayPitchers: [Pitcher]
    ) {
        isSimulating = true

        let result = simulationEngine.simulateGame(
            homeTeam: homeTeam,
            homeLineup: homeLineup,
            homePitchers: homePitchers,
            awayTeam: awayTeam,
            awayLineup: awayLineup,
            awayPitchers: awayPitchers
        )

        gameResult = result
        homeScore = result.homeScore
        awayScore = result.awayScore
        playByPlay = result.playByPlay
        isSimulating = false
    }

    var inningDisplay: String {
        let half = isTopHalf ? "Top" : "Bot"
        return "\(half) \(currentInning)"
    }

    var isGameOver: Bool {
        gameResult != nil
    }
}
