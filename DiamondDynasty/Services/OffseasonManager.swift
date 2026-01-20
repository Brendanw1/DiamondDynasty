import Foundation

class OffseasonManager {
    static let shared = OffseasonManager()
    private init() {}

    // MARK: - Player Year Progression

    struct OffseasonReport {
        var graduatedHitters: [PositionPlayer]
        var graduatedPitchers: [Pitcher]
        var developedHitters: [(player: PositionPlayer, improvements: [String: Int])]
        var developedPitchers: [(player: Pitcher, improvements: [String: Int])]
        var newRecruits: [Prospect]
        var totalDepartures: Int
        var totalArrivals: Int
    }

    func processOffseason(
        hitters: [PositionPlayer],
        pitchers: [Pitcher],
        signedProspects: [Prospect],
        teamPrestige: Int
    ) -> (
        updatedHitters: [PositionPlayer],
        updatedPitchers: [Pitcher],
        report: OffseasonReport
    ) {
        // Graduate seniors
        let (remainingHitters, graduatedHitters) = graduateSeniors(hitters: hitters)
        let (remainingPitchers, graduatedPitchers) = graduateSeniors(pitchers: pitchers)

        // Advance years for remaining players
        var advancedHitters = advancePlayerYears(hitters: remainingHitters)
        var advancedPitchers = advancePlayerYears(pitchers: remainingPitchers)

        // Develop players
        let (developedHitters, hitterImprovements) = developPlayers(hitters: advancedHitters, prestige: teamPrestige)
        let (developedPitchers, pitcherImprovements) = developPlayers(pitchers: advancedPitchers, prestige: teamPrestige)

        // Convert signed prospects to players
        let (newHitters, newPitchers) = convertProspectsToPlayers(prospects: signedProspects)

        // Combine rosters
        let finalHitters = developedHitters + newHitters
        let finalPitchers = developedPitchers + newPitchers

        let report = OffseasonReport(
            graduatedHitters: graduatedHitters,
            graduatedPitchers: graduatedPitchers,
            developedHitters: hitterImprovements,
            developedPitchers: pitcherImprovements,
            newRecruits: signedProspects,
            totalDepartures: graduatedHitters.count + graduatedPitchers.count,
            totalArrivals: newHitters.count + newPitchers.count
        )

        return (finalHitters, finalPitchers, report)
    }

    // MARK: - Graduation

    func graduateSeniors(hitters: [PositionPlayer]) -> (remaining: [PositionPlayer], graduated: [PositionPlayer]) {
        let graduated = hitters.filter { $0.year == .SR }
        let remaining = hitters.filter { $0.year != .SR }
        return (remaining, graduated)
    }

    func graduateSeniors(pitchers: [Pitcher]) -> (remaining: [Pitcher], graduated: [Pitcher]) {
        let graduated = pitchers.filter { $0.year == .SR }
        let remaining = pitchers.filter { $0.year != .SR }
        return (remaining, graduated)
    }

    // MARK: - Year Advancement

    func advancePlayerYears(hitters: [PositionPlayer]) -> [PositionPlayer] {
        return hitters.map { player in
            var updated = player
            if let nextYear = player.year.next {
                updated.year = nextYear
                updated.age += 1
            }
            return updated
        }
    }

    func advancePlayerYears(pitchers: [Pitcher]) -> [Pitcher] {
        return pitchers.map { player in
            var updated = player
            if let nextYear = player.year.next {
                updated.year = nextYear
                updated.age += 1
            }
            return updated
        }
    }

    // MARK: - Player Development

    func developPlayers(hitters: [PositionPlayer], prestige: Int) -> (
        [PositionPlayer],
        [(player: PositionPlayer, improvements: [String: Int])]
    ) {
        var developed: [PositionPlayer] = []
        var improvements: [(PositionPlayer, [String: Int])] = []

        for player in hitters {
            var updated = player
            var playerImprovements: [String: Int] = [:]

            // Development based on work ethic and prestige
            let developmentFactor = Double(player.workEthic + prestige) / 200.0
            let yearBonus = player.year == .FR ? 1.3 : (player.year == .SO ? 1.1 : 1.0)

            // Develop toward potential
            func develop(_ current: Int, _ potential: Int, key: String) -> Int {
                if current >= potential { return current }
                let maxGain = min(potential - current, 8)
                let baseGain = Int(Double(maxGain) * developmentFactor * yearBonus)
                let gain = max(1, baseGain + Int.random(in: -2...2))
                let finalGain = min(gain, potential - current)
                if finalGain > 0 {
                    playerImprovements[key] = finalGain
                }
                return min(current + finalGain, potential)
            }

            updated.contact = develop(player.contact, player.contactPotential, key: "Contact")
            updated.power = develop(player.power, player.powerPotential, key: "Power")
            updated.eye = develop(player.eye, player.eyePotential, key: "Eye")
            updated.fielding = develop(player.fielding, player.fieldingPotential, key: "Fielding")

            // Speed typically doesn't improve much, may decline for older players
            if player.year == .SR && Bool.random() {
                updated.speed = max(20, player.speed - Int.random(in: 1...3))
                if player.speed - updated.speed > 0 {
                    playerImprovements["Speed"] = updated.speed - player.speed
                }
            }

            developed.append(updated)
            if !playerImprovements.isEmpty {
                improvements.append((updated, playerImprovements))
            }
        }

        return (developed, improvements)
    }

    func developPlayers(pitchers: [Pitcher], prestige: Int) -> (
        [Pitcher],
        [(player: Pitcher, improvements: [String: Int])]
    ) {
        var developed: [Pitcher] = []
        var improvements: [(Pitcher, [String: Int])] = []

        for player in pitchers {
            var updated = player
            var playerImprovements: [String: Int] = [:]

            let developmentFactor = Double(player.workEthic + prestige) / 200.0
            let yearBonus = player.year == .FR ? 1.3 : (player.year == .SO ? 1.1 : 1.0)

            func develop(_ current: Int, _ potential: Int, key: String) -> Int {
                if current >= potential { return current }
                let maxGain = min(potential - current, 8)
                let baseGain = Int(Double(maxGain) * developmentFactor * yearBonus)
                let gain = max(1, baseGain + Int.random(in: -2...2))
                let finalGain = min(gain, potential - current)
                if finalGain > 0 {
                    playerImprovements[key] = finalGain
                }
                return min(current + finalGain, potential)
            }

            updated.control = develop(player.control, player.controlPotential, key: "Control")
            updated.stamina = develop(player.stamina, player.staminaPotential, key: "Stamina")

            // Pitch development
            if let fb = player.fastball {
                let newFb = develop(fb, player.stuffPotential, key: "Fastball")
                updated.fastball = newFb
            }
            if let sl = player.slider {
                let newSl = develop(sl, player.stuffPotential - 5, key: "Slider")
                updated.slider = newSl
            }
            if let cb = player.curveball {
                let newCb = develop(cb, player.stuffPotential - 5, key: "Curveball")
                updated.curveball = newCb
            }
            if let ch = player.changeup {
                let newCh = develop(ch, player.stuffPotential - 8, key: "Changeup")
                updated.changeup = newCh
            }

            // Velocity changes
            if player.year == .FR || player.year == .SO {
                let veloGain = Int.random(in: 0...2)
                if veloGain > 0 {
                    updated.velocityMax = min(100, player.velocityMax + veloGain)
                    updated.velocityMin = min(updated.velocityMax - 4, player.velocityMin + veloGain)
                    playerImprovements["Velocity"] = veloGain
                }
            }

            developed.append(updated)
            if !playerImprovements.isEmpty {
                improvements.append((updated, playerImprovements))
            }
        }

        return (developed, improvements)
    }

    // MARK: - Prospect Conversion

    func convertProspectsToPlayers(prospects: [Prospect]) -> ([PositionPlayer], [Pitcher]) {
        var hitters: [PositionPlayer] = []
        var pitchers: [Pitcher] = []

        for prospect in prospects {
            if prospect.isPitcher {
                let pitcher = convertToPitcher(prospect: prospect)
                pitchers.append(pitcher)
            } else {
                let hitter = convertToHitter(prospect: prospect)
                hitters.append(hitter)
            }
        }

        return (hitters, pitchers)
    }

    private func convertToHitter(prospect: Prospect) -> PositionPlayer {
        let trueRatings = prospect.trueRatings

        return PositionPlayer(
            id: UUID(),
            teamId: prospect.committedTeamId,
            firstName: prospect.firstName,
            lastName: prospect.lastName,
            position: prospect.position,
            secondaryPosition: nil,
            year: .FR,
            age: 18,
            heightInches: Int.random(in: 69...77),
            weightPounds: Int.random(in: 170...220),
            bats: Bool.random() ? .R : .L,
            throwsHand: .R,
            contact: trueRatings["contact"] ?? prospect.trueOverall,
            power: trueRatings["power"] ?? prospect.trueOverall - 5,
            eye: trueRatings["eye"] ?? prospect.trueOverall - 3,
            avoidKs: trueRatings["avoidKs"] ?? 50,
            clutch: Int.random(in: 40...70),
            bunting: Int.random(in: 30...60),
            fielding: trueRatings["fielding"] ?? prospect.trueOverall,
            armStrength: Int.random(in: 45...75),
            armAccuracy: Int.random(in: 45...75),
            range: trueRatings["range"] ?? 55,
            speed: trueRatings["speed"] ?? 55,
            durability: Int.random(in: 50...80),
            baseballIQ: Int.random(in: 45...70),
            workEthic: Int.random(in: 50...85),
            composure: Int.random(in: 45...70),
            contactPotential: min(99, (trueRatings["contact"] ?? prospect.truePotential) + Int.random(in: 5...15)),
            powerPotential: min(99, (trueRatings["power"] ?? prospect.truePotential) + Int.random(in: 5...15)),
            eyePotential: min(99, prospect.truePotential + Int.random(in: 0...10)),
            speedPotential: min(99, (trueRatings["speed"] ?? 55) + Int.random(in: 0...5)),
            fieldingPotential: min(99, (trueRatings["fielding"] ?? prospect.truePotential) + Int.random(in: 5...12)),
            realPotential: prospect.truePotential
        )
    }

    private func convertToPitcher(prospect: Prospect) -> Pitcher {
        let trueRatings = prospect.trueRatings
        let isStarter = prospect.position == .P && Bool.random()

        return Pitcher(
            id: UUID(),
            teamId: prospect.committedTeamId,
            firstName: prospect.firstName,
            lastName: prospect.lastName,
            role: isStarter ? .SP : .RP,
            year: .FR,
            age: 18,
            heightInches: Int.random(in: 71...79),
            weightPounds: Int.random(in: 180...230),
            throwsHand: Bool.random() ? .R : .L,
            fastball: trueRatings["fastball"] ?? prospect.trueOverall,
            fastballMovement: Int.random(in: 45...70),
            slider: Bool.random() ? trueRatings["slider"] ?? Int.random(in: 45...65) : nil,
            curveball: Bool.random() ? trueRatings["curveball"] ?? Int.random(in: 40...60) : nil,
            changeup: Bool.random() ? Int.random(in: 40...60) : nil,
            velocityMin: Int.random(in: 86...92),
            velocityMax: Int.random(in: 90...96),
            control: trueRatings["control"] ?? prospect.trueOverall - 5,
            stamina: isStarter ? Int.random(in: 55...75) : Int.random(in: 35...55),
            holdRunners: Int.random(in: 40...65),
            composure: Int.random(in: 45...70),
            workEthic: Int.random(in: 50...85),
            pitchingIQ: Int.random(in: 45...70),
            durability: Int.random(in: 50...80),
            controlPotential: min(99, prospect.truePotential + Int.random(in: 5...15)),
            staminaPotential: isStarter ? Int.random(in: 70...90) : Int.random(in: 45...65),
            stuffPotential: min(99, prospect.truePotential + Int.random(in: 5...15)),
            realPotential: prospect.truePotential
        )
    }

    // MARK: - Reset Season Stats

    func resetSeasonStats(hitters: inout [PositionPlayer], pitchers: inout [Pitcher]) {
        // Position players and pitchers don't store season stats directly in current model
        // This would be where we reset any accumulated statistics
    }
}
