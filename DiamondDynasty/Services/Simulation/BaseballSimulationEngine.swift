import Foundation

class BaseballSimulationEngine {

    // MARK: - At-Bat Resolution

    func simulateAtBat(
        pitcher: Pitcher,
        batter: PositionPlayer,
        context: GameContext
    ) -> AtBatResult {

        // Calculate base probabilities
        let kRate = calculateStrikeoutRate(pitcher: pitcher, batter: batter)
        let bbRate = calculateWalkRate(pitcher: pitcher, batter: batter)
        let hbpRate = 0.01  // ~1% constant

        let roll = Double.random(in: 0...1)

        if roll < kRate {
            return .strikeout
        } else if roll < kRate + bbRate {
            return .walk
        } else if roll < kRate + bbRate + hbpRate {
            return .hitByPitch
        } else {
            return simulateBattedBall(batter: batter, pitcher: pitcher, context: context)
        }
    }

    private func calculateStrikeoutRate(pitcher: Pitcher, batter: PositionPlayer) -> Double {
        let pitcherKAbility = Double(pitcher.stuff) * 0.6 + Double(pitcher.velocityMax - 85) * 2.0
        let batterKAvoid = Double(batter.avoidKs)

        let baseRate = 0.22  // NCAA average
        let matchup = (pitcherKAbility - batterKAvoid) / 100.0

        return (baseRate + matchup * 0.15).clamped(to: 0.05...0.45)
    }

    private func calculateWalkRate(pitcher: Pitcher, batter: PositionPlayer) -> Double {
        let baseRate = 0.09
        let controlFactor = Double(100 - pitcher.control) / 100.0
        let eyeFactor = Double(batter.eye) / 100.0

        return (baseRate * controlFactor * (1 + eyeFactor * 0.5)).clamped(to: 0.02...0.20)
    }

    private func simulateBattedBall(
        batter: PositionPlayer,
        pitcher: Pitcher,
        context: GameContext
    ) -> AtBatResult {

        let flyBallProb = batter.flyBallRate * (1 - pitcher.groundBallRate * 0.3)
        let roll = Double.random(in: 0...1)

        let battedBallType: BattedBallType
        if roll < 0.15 {
            battedBallType = .popup
        } else if roll < 0.15 + flyBallProb * 0.5 {
            battedBallType = .flyBall
        } else if roll < 0.15 + flyBallProb * 0.5 + 0.20 {
            battedBallType = .lineDrive
        } else {
            battedBallType = .groundBall
        }

        let babip = calculateBABIP(batter: batter, defenseRating: context.defenseRating)

        switch battedBallType {
        case .popup:
            return .flyOut

        case .flyBall:
            let hitProb = babip * 0.8
            let hrProb = calculateHomeRunProb(batter: batter, pitcher: pitcher)

            if Double.random(in: 0...1) < hrProb {
                return .homeRun
            } else if Double.random(in: 0...1) < hitProb {
                return Double.random(in: 0...1) < 0.3 ? .double : .single
            } else {
                return .flyOut
            }

        case .lineDrive:
            let hitProb = babip * 1.4
            if Double.random(in: 0...1) < hitProb {
                let extraBaseProb = Double(batter.power) / 200.0
                if Double.random(in: 0...1) < extraBaseProb {
                    return Double.random(in: 0...1) < 0.15 ? .triple : .double
                }
                return .single
            }
            return .lineOut

        case .groundBall:
            let hitProb = babip * 0.85
            let speedBonus = Double(batter.speed - 50) / 200.0

            if Double.random(in: 0...1) < (hitProb + speedBonus) {
                return .single
            }

            if context.runnersOn.contains(.first) && context.outs < 2 {
                let dpProb = 0.15 * (1 - Double(batter.speed) / 150.0)
                if Double.random(in: 0...1) < dpProb {
                    return .doublePlay
                }
            }

            return .groundOut
        }
    }

    private func calculateBABIP(batter: PositionPlayer, defenseRating: Int) -> Double {
        let base = 0.340
        let speedBonus = Double(batter.speed - 50) / 500.0
        let contactBonus = Double(batter.contact - 50) / 250.0
        let defensePenalty = Double(defenseRating - 50) / 500.0

        return (base + speedBonus + contactBonus - defensePenalty).clamped(to: 0.250...0.420)
    }

    private func calculateHomeRunProb(batter: PositionPlayer, pitcher: Pitcher) -> Double {
        let base = 0.03
        let powerFactor = Double(batter.power - 50) / 100.0
        let pitcherFactor = Double(50 - pitcher.stuff) / 200.0

        return (base + powerFactor * 0.08 + pitcherFactor).clamped(to: 0.005...0.15)
    }

    // MARK: - Full Game Simulation

    func simulateGame(
        homeTeam: Team,
        homeLineup: [PositionPlayer],
        homePitchers: [Pitcher],
        awayTeam: Team,
        awayLineup: [PositionPlayer],
        awayPitchers: [Pitcher]
    ) -> GameResult {

        var context = GameContext(
            inning: 1,
            isTopHalf: true,
            outs: 0,
            runnersOn: [],
            homeScore: 0,
            awayScore: 0,
            homePitcher: homePitchers[0],
            awayPitcher: awayPitchers[0],
            homeBatterIndex: 0,
            awayBatterIndex: 0,
            defenseRating: calculateTeamDefense(homeLineup)
        )

        var playByPlay: [PlayByPlayEvent] = []
        var playerStats: [UUID: PlayerGameStats] = [:]
        var pitcherStats: [UUID: PitcherGameStats] = [:]

        // Initialize stats
        for player in homeLineup + awayLineup {
            playerStats[player.id] = PlayerGameStats(playerId: player.id)
        }
        for pitcher in homePitchers + awayPitchers {
            pitcherStats[pitcher.id] = PitcherGameStats(pitcherId: pitcher.id)
        }

        // Game loop
        while !isGameOver(context) {
            simulateHalfInning(
                context: &context,
                homeLineup: homeLineup,
                awayLineup: awayLineup,
                playByPlay: &playByPlay,
                playerStats: &playerStats,
                pitcherStats: &pitcherStats
            )

            advanceInning(&context, homeLineup: homeLineup, awayLineup: awayLineup)
        }

        return GameResult(
            homeScore: context.homeScore,
            awayScore: context.awayScore,
            innings: context.inning,
            playerStats: Array(playerStats.values),
            pitcherStats: Array(pitcherStats.values),
            playByPlay: playByPlay
        )
    }

    private func simulateHalfInning(
        context: inout GameContext,
        homeLineup: [PositionPlayer],
        awayLineup: [PositionPlayer],
        playByPlay: inout [PlayByPlayEvent],
        playerStats: inout [UUID: PlayerGameStats],
        pitcherStats: inout [UUID: PitcherGameStats]
    ) {
        context.outs = 0
        context.runnersOn = []

        let battingLineup = context.isTopHalf ? awayLineup : homeLineup
        let pitcher = context.isTopHalf ? context.homePitcher : context.awayPitcher
        var batterIndex = context.isTopHalf ? context.awayBatterIndex : context.homeBatterIndex

        while context.outs < 3 {
            let batter = battingLineup[batterIndex % 9]

            let result = simulateAtBat(pitcher: pitcher, batter: batter, context: context)

            updateStats(
                result: result,
                batter: batter,
                pitcher: pitcher,
                context: &context,
                playerStats: &playerStats,
                pitcherStats: &pitcherStats
            )

            playByPlay.append(PlayByPlayEvent(
                inning: context.inning,
                isTopHalf: context.isTopHalf,
                batter: batter.fullName,
                pitcher: pitcher.fullName,
                result: result.description,
                runnersScored: [],
                description: "\(batter.fullName): \(result.description)"
            ))

            batterIndex += 1
        }

        if context.isTopHalf {
            context.awayBatterIndex = batterIndex
        } else {
            context.homeBatterIndex = batterIndex
        }
    }

    private func updateStats(
        result: AtBatResult,
        batter: PositionPlayer,
        pitcher: Pitcher,
        context: inout GameContext,
        playerStats: inout [UUID: PlayerGameStats],
        pitcherStats: inout [UUID: PitcherGameStats]
    ) {
        var batterStats = playerStats[batter.id] ?? PlayerGameStats(playerId: batter.id)
        var pitcherStatsCurrent = pitcherStats[pitcher.id] ?? PitcherGameStats(pitcherId: pitcher.id)

        switch result {
        case .strikeout:
            batterStats.strikeouts += 1
            batterStats.atBats += 1
            pitcherStatsCurrent.strikeouts += 1
            context.outs += 1

        case .walk:
            batterStats.walks += 1
            pitcherStatsCurrent.walksAllowed += 1
            advanceRunners(&context, bases: 1)

        case .hitByPitch:
            advanceRunners(&context, bases: 1)

        case .single:
            batterStats.hits += 1
            batterStats.atBats += 1
            pitcherStatsCurrent.hitsAllowed += 1
            let runs = advanceRunners(&context, bases: 1)
            batterStats.rbi += runs
            updateScore(&context, runs: runs)

        case .double:
            batterStats.hits += 1
            batterStats.doubles += 1
            batterStats.atBats += 1
            pitcherStatsCurrent.hitsAllowed += 1
            let runs = advanceRunners(&context, bases: 2)
            batterStats.rbi += runs
            updateScore(&context, runs: runs)

        case .triple:
            batterStats.hits += 1
            batterStats.triples += 1
            batterStats.atBats += 1
            pitcherStatsCurrent.hitsAllowed += 1
            let runs = advanceRunners(&context, bases: 3)
            batterStats.rbi += runs
            updateScore(&context, runs: runs)

        case .homeRun:
            batterStats.hits += 1
            batterStats.homeRuns += 1
            batterStats.atBats += 1
            pitcherStatsCurrent.hitsAllowed += 1
            pitcherStatsCurrent.homeRunsAllowed += 1
            let runnersScored = context.runnersOn.count + 1
            batterStats.rbi += runnersScored
            batterStats.runs += 1
            updateScore(&context, runs: runnersScored)
            context.runnersOn = []

        case .groundOut, .flyOut, .lineOut:
            batterStats.atBats += 1
            context.outs += 1

        case .doublePlay:
            batterStats.atBats += 1
            context.outs += 2
            context.runnersOn.remove(.first)

        case .strikeout:
            batterStats.atBats += 1
            batterStats.strikeouts += 1
            context.outs += 1

        case .sacrifice, .fieldersChoice:
            // Sacrifice doesn't count as at-bat
            context.outs += 1

        case .error:
            // Error puts batter on base
            batterStats.atBats += 1
            context.runnersOn.insert(.first)
        }

        playerStats[batter.id] = batterStats
        pitcherStats[pitcher.id] = pitcherStatsCurrent
    }

    @discardableResult
    private func advanceRunners(_ context: inout GameContext, bases: Int) -> Int {
        var runs = 0

        if bases >= 3 {
            runs = context.runnersOn.count
            context.runnersOn = [.third]
        } else if bases == 2 {
            if context.runnersOn.contains(.third) { runs += 1 }
            if context.runnersOn.contains(.second) { runs += 1 }
            context.runnersOn.remove(.third)
            context.runnersOn.remove(.second)
            if context.runnersOn.contains(.first) {
                context.runnersOn.remove(.first)
                context.runnersOn.insert(.third)
            }
            context.runnersOn.insert(.second)
        } else {
            if context.runnersOn.contains(.third) { runs += 1; context.runnersOn.remove(.third) }
            if context.runnersOn.contains(.second) {
                context.runnersOn.remove(.second)
                context.runnersOn.insert(.third)
            }
            if context.runnersOn.contains(.first) {
                context.runnersOn.remove(.first)
                context.runnersOn.insert(.second)
            }
            context.runnersOn.insert(.first)
        }

        return runs
    }

    private func updateScore(_ context: inout GameContext, runs: Int) {
        if context.isTopHalf {
            context.awayScore += runs
        } else {
            context.homeScore += runs
        }
    }

    private func advanceInning(_ context: inout GameContext, homeLineup: [PositionPlayer], awayLineup: [PositionPlayer]) {
        if context.isTopHalf {
            context.isTopHalf = false
            context.defenseRating = calculateTeamDefense(awayLineup)
        } else {
            context.isTopHalf = true
            context.inning += 1
            context.defenseRating = calculateTeamDefense(homeLineup)
        }
    }

    private func isGameOver(_ context: GameContext) -> Bool {
        // Regulation: 9 innings
        if context.inning < 9 { return false }
        if context.inning == 9 && context.isTopHalf { return false }

        // Bottom of 9th or later, home team ahead
        if !context.isTopHalf && context.homeScore > context.awayScore { return true }

        // End of inning 9+, not tied
        if context.inning >= 9 && !context.isTopHalf && context.homeScore != context.awayScore {
            return true
        }

        // Extra innings continue if tied after both halves
        if context.inning > 9 && !context.isTopHalf && context.homeScore == context.awayScore {
            return false
        }

        return context.inning >= 9 && context.homeScore != context.awayScore
    }

    private func calculateTeamDefense(_ lineup: [PositionPlayer]) -> Int {
        guard !lineup.isEmpty else { return 50 }
        let total = lineup.reduce(0) { $0 + $1.fielding }
        return total / lineup.count
    }
}

// MARK: - Supporting Types

struct GameContext {
    var inning: Int
    var isTopHalf: Bool
    var outs: Int
    var runnersOn: Set<Base>
    var homeScore: Int
    var awayScore: Int
    var homePitcher: Pitcher
    var awayPitcher: Pitcher
    var homeBatterIndex: Int
    var awayBatterIndex: Int
    var defenseRating: Int

    enum Base: Hashable {
        case first, second, third
    }
}


enum BattedBallType {
    case popup, flyBall, lineDrive, groundBall
}

// MARK: - Comparable Extension
extension Comparable {
    func clamped(to limits: ClosedRange<Self>) -> Self {
        return min(max(self, limits.lowerBound), limits.upperBound)
    }
}
