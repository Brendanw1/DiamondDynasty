import Foundation

class PlayerGenerator {
    static let shared = PlayerGenerator()

    private init() {}

    // MARK: - Team Roster Generation

    /// Generates a complete roster for a team based on prestige
    func generateTeamRoster(teamId: UUID, prestige: Int) -> (hitters: [PositionPlayer], pitchers: [Pitcher]) {
        var hitters: [PositionPlayer] = []
        var pitchers: [Pitcher] = []

        // Generate position players (one at each position plus depth)
        let positions: [Position] = [.C, .firstBase, .secondBase, .thirdBase, .SS, .LF, .CF, .RF]

        for position in positions {
            // Starter
            hitters.append(generatePositionPlayer(teamId: teamId, position: position, prestige: prestige, isStarter: true))
            // Backup
            hitters.append(generatePositionPlayer(teamId: teamId, position: position, prestige: prestige, isStarter: false))
        }

        // Add extra utility players and DH types
        for _ in 0..<4 {
            let randomPos = positions.randomElement()!
            hitters.append(generatePositionPlayer(teamId: teamId, position: randomPos, prestige: prestige - 10, isStarter: false))
        }

        // Generate pitching staff
        // 5 starters
        for i in 0..<5 {
            let starterPrestige = prestige - (i * 3) // Ace is best, #5 is weakest
            pitchers.append(generatePitcher(teamId: teamId, role: .SP, prestige: starterPrestige, isTopOfRotation: i < 3))
        }

        // 4 main relievers
        for _ in 0..<4 {
            pitchers.append(generatePitcher(teamId: teamId, role: .RP, prestige: prestige - 5, isTopOfRotation: false))
        }

        // 1 closer
        pitchers.append(generatePitcher(teamId: teamId, role: .CL, prestige: prestige, isTopOfRotation: true))

        // 3 depth relievers
        for _ in 0..<3 {
            pitchers.append(generatePitcher(teamId: teamId, role: .RP, prestige: prestige - 15, isTopOfRotation: false))
        }

        return (hitters, pitchers)
    }

    /// Generates a position player
    func generatePositionPlayer(teamId: UUID, position: Position, prestige: Int, isStarter: Bool) -> PositionPlayer {
        let (firstName, lastName) = NameGenerator.randomFullName()

        let baseOverall = calculateBaseOverall(prestige: prestige, isStarter: isStarter)
        let archetype = positionArchetype(position)

        let contact = generateRating(base: baseOverall, weight: archetype.contactWeight, variance: 8)
        let power = generateRating(base: baseOverall, weight: archetype.powerWeight, variance: 12)
        let eye = generateRating(base: baseOverall, weight: archetype.eyeWeight, variance: 10)
        let avoidKs = generateRating(base: baseOverall, weight: 1.0, variance: 12)
        let speedBase = baseOverall - (power - baseOverall) / 2
        let speed = generateRating(base: speedBase, weight: archetype.speedWeight, variance: 10)
        let fielding = generateRating(base: baseOverall, weight: archetype.fieldingWeight, variance: 8)
        let armStrength = generateRating(base: baseOverall, weight: archetype.armWeight, variance: 10)

        let year = randomYear()
        let age = ageForYear(year)

        let potential = clamp(baseOverall + Int.random(in: 5...20), min: 50, max: 99)

        return PositionPlayer(
            teamId: teamId,
            firstName: firstName,
            lastName: lastName,
            position: position,
            secondaryPosition: Bool.random() ? positions.filter { $0 != position && $0 != .P && $0 != .DH }.randomElement() : nil,
            year: year,
            age: age,
            heightInches: Int.random(in: 68...78),
            weightPounds: Int.random(in: 170...230),
            bats: randomHand(allowSwitch: true),
            throwsHand: randomHand(allowSwitch: false),
            contact: contact,
            power: power,
            eye: eye,
            avoidKs: avoidKs,
            clutch: generateRating(base: baseOverall, weight: 1.0, variance: 15),
            bunting: generateRating(base: baseOverall, weight: 0.8, variance: 15),
            pullTendency: Double.random(in: -0.3...0.3),
            flyBallRate: Double.random(in: 0.25...0.55),
            aggressiveness: Double.random(in: 0.3...0.7),
            fielding: fielding,
            armStrength: armStrength,
            armAccuracy: generateRating(base: armStrength, weight: 1.0, variance: 8),
            range: generateRating(base: fielding, weight: archetype.speedWeight, variance: 10),
            catcherAbility: position == .C ? generateRating(base: fielding, weight: 1.1, variance: 8) : 0,
            catcherArm: position == .C ? generateRating(base: armStrength, weight: 1.1, variance: 8) : 0,
            speed: speed,
            durability: Int.random(in: 50...90),
            baseballIQ: generateRating(base: baseOverall, weight: 1.0, variance: 12),
            workEthic: Int.random(in: 40...95),
            composure: generateRating(base: baseOverall, weight: 0.9, variance: 15),
            contactPotential: clamp(contact + Int.random(in: 0...15), min: contact, max: 99),
            powerPotential: clamp(power + Int.random(in: 0...15), min: power, max: 99),
            eyePotential: clamp(eye + Int.random(in: 0...10), min: eye, max: 99),
            speedPotential: clamp(speed + Int.random(in: -5...10), min: speed - 5, max: 99),
            fieldingPotential: clamp(fielding + Int.random(in: 0...10), min: fielding, max: 99),
            injuryProneness: Int.random(in: 10...50),
            realPotential: potential
        )
    }

    /// Generates a pitcher
    func generatePitcher(teamId: UUID, role: PitcherRole, prestige: Int, isTopOfRotation: Bool) -> Pitcher {
        let (firstName, lastName) = NameGenerator.randomFullName()

        let baseOverall = calculateBaseOverall(prestige: prestige, isStarter: isTopOfRotation)

        let fastball = generateRating(base: baseOverall, weight: 1.1, variance: 10)
        let veloBase = 82 + (fastball - 50) / 5
        let velocityMax = clamp(veloBase + Int.random(in: 0...6), min: 78, max: 98)
        let velocityMin = velocityMax - Int.random(in: 3...6)

        // Generate secondary pitches
        let numSecondaries = role == .SP ? Int.random(in: 2...4) : Int.random(in: 1...3)
        let secondaryOptions: [(pitch: String, chance: Double)] = [
            ("slider", 0.4), ("curveball", 0.3), ("changeup", 0.35),
            ("cutter", 0.15), ("sinker", 0.2), ("splitter", 0.1)
        ]

        var slider: Int? = nil
        var curveball: Int? = nil
        var changeup: Int? = nil
        var cutter: Int? = nil
        var sinker: Int? = nil
        var splitter: Int? = nil

        var selected = 0
        for (pitch, chance) in secondaryOptions.shuffled() {
            if selected >= numSecondaries { break }
            if Double.random(in: 0...1) < chance {
                let rating = generateRating(base: baseOverall - 5, weight: 1.0, variance: 12)
                switch pitch {
                case "slider": slider = rating
                case "curveball": curveball = rating
                case "changeup": changeup = rating
                case "cutter": cutter = rating
                case "sinker": sinker = rating
                case "splitter": splitter = rating
                default: break
                }
                selected += 1
            }
        }

        // Ensure at least one secondary
        if slider == nil && curveball == nil && changeup == nil {
            slider = generateRating(base: baseOverall - 5, weight: 1.0, variance: 12)
        }

        let year = randomYear()
        let age = ageForYear(year)
        let control = generateRating(base: baseOverall, weight: 1.0, variance: 10)
        let stamina = role == .SP ? Int.random(in: 55...85) : Int.random(in: 30...55)
        let potential = clamp(baseOverall + Int.random(in: 5...20), min: 50, max: 99)

        return Pitcher(
            teamId: teamId,
            firstName: firstName,
            lastName: lastName,
            role: role,
            year: year,
            age: age,
            heightInches: Int.random(in: 70...80),
            weightPounds: Int.random(in: 175...240),
            throwsHand: Double.random(in: 0...1) < 0.75 ? .R : .L,
            fastball: fastball,
            fastballMovement: generateRating(base: fastball, weight: 0.9, variance: 10),
            slider: slider,
            curveball: curveball,
            changeup: changeup,
            cutter: cutter,
            sinker: sinker,
            splitter: splitter,
            velocityMin: velocityMin,
            velocityMax: velocityMax,
            control: control,
            stamina: stamina,
            holdRunners: generateRating(base: baseOverall, weight: 0.8, variance: 15),
            groundBallRate: Double.random(in: 0.35...0.55),
            composure: generateRating(base: baseOverall, weight: 0.9, variance: 12),
            workEthic: Int.random(in: 40...95),
            pitchingIQ: generateRating(base: baseOverall, weight: 1.0, variance: 10),
            durability: Int.random(in: 50...90),
            armSlot: randomArmSlot(),
            controlPotential: clamp(control + Int.random(in: 0...15), min: control, max: 99),
            staminaPotential: clamp(stamina + Int.random(in: 0...10), min: stamina, max: 99),
            stuffPotential: clamp(fastball + Int.random(in: 0...15), min: fastball, max: 99),
            injuryProneness: Int.random(in: 10...50),
            realPotential: potential
        )
    }

    private func calculateBaseOverall(prestige: Int, isStarter: Bool) -> Int {
        // Higher prestige = better players
        // Scale: Prestige 95 -> Overall 70-80, Prestige 70 -> Overall 50-60
        let baseFromPrestige = 30 + (prestige * 45) / 100
        let starterBonus = isStarter ? Int.random(in: 5...12) : Int.random(in: -5...5)
        return clamp(baseFromPrestige + starterBonus + Int.random(in: -5...5), min: 35, max: 85)
    }

    private func randomYear() -> Year {
        let weights: [(Year, Double)] = [(.FR, 0.25), (.SO, 0.28), (.JR, 0.27), (.SR, 0.20)]
        let total = weights.reduce(0) { $0 + $1.1 }
        var random = Double.random(in: 0..<total)
        for (year, weight) in weights {
            random -= weight
            if random <= 0 { return year }
        }
        return .JR
    }

    private func ageForYear(_ year: Year) -> Int {
        switch year {
        case .FR: return Int.random(in: 18...19)
        case .SO: return Int.random(in: 19...20)
        case .JR: return Int.random(in: 20...21)
        case .SR: return Int.random(in: 21...23)
        }
    }

    private func randomHand(allowSwitch: Bool) -> Hand {
        let roll = Double.random(in: 0...1)
        if allowSwitch && roll < 0.1 { return .S }
        return roll < 0.75 ? .R : .L
    }

    private func randomArmSlot() -> ArmSlot {
        let roll = Double.random(in: 0...1)
        if roll < 0.45 { return .threeQuarters }
        if roll < 0.75 { return .overTheTop }
        if roll < 0.92 { return .sidearm }
        return .submarine
    }

    private let positions: [Position] = [.C, .firstBase, .secondBase, .thirdBase, .SS, .LF, .CF, .RF]

    // MARK: - Recruiting Class Generation

    func generateRecruitingClass(
        quality: DraftClassQuality,
        year: Int
    ) -> [Prospect] {
        var prospects: [Prospect] = []

        let fiveStars = Int.random(in: quality.fiveStarCount)
        let fourStars = Int.random(in: (fiveStars * 2)...(fiveStars * 3))
        let threeStars = Int.random(in: (fourStars * 3)...(fourStars * 4))
        let twoStars = Int.random(in: (threeStars * 2)...(threeStars * 3))

        prospects += generateProspects(count: fiveStars, starRating: 5, quality: quality, classYear: year)
        prospects += generateProspects(count: fourStars, starRating: 4, quality: quality, classYear: year)
        prospects += generateProspects(count: threeStars, starRating: 3, quality: quality, classYear: year)
        prospects += generateProspects(count: twoStars, starRating: 2, quality: quality, classYear: year)

        assignRankings(&prospects)
        assignLocations(&prospects)

        return prospects
    }

    private func generateProspects(
        count: Int,
        starRating: Int,
        quality: DraftClassQuality,
        classYear: Int
    ) -> [Prospect] {
        (0..<count).map { _ in
            generateProspect(starRating: starRating, quality: quality, classYear: classYear)
        }
    }

    func generateProspect(
        starRating: Int,
        quality: DraftClassQuality,
        position: Position? = nil,
        isPitcher: Bool? = nil,
        classYear: Int
    ) -> Prospect {

        let isPitcherFinal = isPitcher ?? (Double.random(in: 0...1) < 0.35)
        let positionFinal = position ?? randomPosition(isPitcher: isPitcherFinal)

        let baseOverall = baseOverallForStars(starRating) + quality.overallBonus
        let basePotential = basePotentialForStars(starRating) + quality.potentialBonus

        let overallVariance = Int.random(in: -5...5)
        let potentialVariance = Int.random(in: -8...8)

        let trueOverall = clamp(baseOverall + overallVariance, min: 30, max: 80)
        let truePotential = clamp(max(trueOverall, basePotential + potentialVariance), min: 40, max: 99)

        let trueRatings = generateRatings(
            overall: trueOverall,
            potential: truePotential,
            position: positionFinal,
            isPitcher: isPitcherFinal
        )

        let scoutingAccuracy = scoutingAccuracyForStars(starRating)
        let (firstName, lastName) = NameGenerator.randomFullName()

        return Prospect(
            firstName: firstName,
            lastName: lastName,
            position: positionFinal,
            isPitcher: isPitcherFinal,
            highSchool: randomHighSchool(),
            city: "",
            state: "",
            classYear: classYear,
            starRating: starRating,
            nationalRank: nil,
            stateRank: 0,
            scoutedOverall: starRating >= 4 ? approximateWithError(trueOverall, accuracy: scoutingAccuracy) : nil,
            scoutedPotential: starRating >= 5 ? approximateWithError(truePotential, accuracy: scoutingAccuracy) : nil,
            scoutedRatings: [:],
            trueOverall: trueOverall,
            truePotential: truePotential,
            trueRatings: trueRatings,
            prefersPrestige: Double.random(in: 0.3...1.0),
            prefersPlayingTime: Double.random(in: 0.3...1.0),
            prefersProximity: Double.random(in: 0.1...0.8),
            prefersAcademics: Double.random(in: 0.1...0.7),
            prefersFacilities: Double.random(in: 0.2...0.8),
            loyalty: Double.random(in: 0.3...1.0)
        )
    }

    // MARK: - Rating Generation

    private func generateRatings(
        overall: Int,
        potential: Int,
        position: Position,
        isPitcher: Bool
    ) -> [String: Int] {

        if isPitcher {
            return generatePitcherRatings(overall: overall, potential: potential)
        } else {
            return generateHitterRatings(overall: overall, potential: potential, position: position)
        }
    }

    private func generateHitterRatings(
        overall: Int,
        potential: Int,
        position: Position
    ) -> [String: Int] {

        let archetype = positionArchetype(position)
        var ratings: [String: Int] = [:]

        ratings["contact"] = generateRating(base: overall, weight: archetype.contactWeight, variance: 8)
        ratings["power"] = generateRating(base: overall, weight: archetype.powerWeight, variance: 15)
        ratings["eye"] = generateRating(base: overall, weight: archetype.eyeWeight, variance: 10)

        let speedBase = overall - (ratings["power"]! - overall) / 2
        ratings["speed"] = generateRating(base: speedBase, weight: archetype.speedWeight, variance: 12)
        ratings["fielding"] = generateRating(base: overall, weight: archetype.fieldingWeight, variance: 10)
        ratings["armStrength"] = generateRating(base: overall, weight: archetype.armWeight, variance: 12)

        ratings["baseballIQ"] = generateRating(base: overall, weight: 1.0, variance: 15)
        ratings["workEthic"] = Int.random(in: 40...95)
        ratings["composure"] = generateRating(base: overall, weight: 0.9, variance: 15)
        ratings["durability"] = Int.random(in: 50...95)

        return ratings
    }

    private func generatePitcherRatings(
        overall: Int,
        potential: Int
    ) -> [String: Int] {

        var ratings: [String: Int] = [:]

        ratings["fastball"] = generateRating(base: overall, weight: 1.1, variance: 10)

        let veloBase = 82 + (ratings["fastball"]! - 50) / 5
        ratings["velocityMax"] = clamp(veloBase + Int.random(in: 0...6), min: 78, max: 98)
        ratings["velocityMin"] = ratings["velocityMax"]! - Int.random(in: 3...6)

        let numSecondaries = weightedRandom([
            (1, 0.1),
            (2, 0.5),
            (3, 0.35),
            (4, 0.05)
        ])

        let secondaryOptions = ["slider", "curveball", "changeup", "cutter", "sinker", "splitter"]
        let selectedSecondaries = secondaryOptions.shuffled().prefix(numSecondaries)

        for pitch in selectedSecondaries {
            ratings[pitch] = generateRating(base: overall - 5, weight: 1.0, variance: 15)
        }

        ratings["control"] = generateRating(base: overall, weight: 1.0, variance: 12)
        ratings["stamina"] = Int.random(in: 40...90)
        ratings["composure"] = generateRating(base: overall, weight: 0.9, variance: 15)
        ratings["pitchingIQ"] = generateRating(base: overall, weight: 1.0, variance: 12)
        ratings["workEthic"] = Int.random(in: 40...95)
        ratings["durability"] = Int.random(in: 50...95)

        return ratings
    }

    // MARK: - Helper Functions

    private func baseOverallForStars(_ stars: Int) -> Int {
        switch stars {
        case 5: return Int.random(in: 65...75)
        case 4: return Int.random(in: 55...65)
        case 3: return Int.random(in: 45...55)
        case 2: return Int.random(in: 38...48)
        default: return Int.random(in: 30...40)
        }
    }

    private func basePotentialForStars(_ stars: Int) -> Int {
        switch stars {
        case 5: return Int.random(in: 80...95)
        case 4: return Int.random(in: 70...85)
        case 3: return Int.random(in: 55...75)
        case 2: return Int.random(in: 45...65)
        default: return Int.random(in: 40...55)
        }
    }

    private func generateRating(base: Int, weight: Double, variance: Int) -> Int {
        let weighted = Int(Double(base) * weight)
        let varied = weighted + Int.random(in: -variance...variance)
        return clamp(varied, min: 25, max: 99)
    }

    private func scoutingAccuracyForStars(_ stars: Int) -> Double {
        switch stars {
        case 5: return 0.9
        case 4: return 0.8
        case 3: return 0.7
        case 2: return 0.6
        default: return 0.5
        }
    }

    private func approximateWithError(_ value: Int, accuracy: Double) -> Int {
        let maxError = Int(Double(10) * (1 - accuracy))
        let error = Int.random(in: -maxError...maxError)
        return clamp(value + error, min: 30, max: 99)
    }

    private func positionArchetype(_ position: Position) -> PositionArchetype {
        switch position {
        case .C:
            return PositionArchetype(contact: 0.9, power: 0.9, eye: 0.95, speed: 0.7, fielding: 1.1, arm: 1.2)
        case .firstBase:
            return PositionArchetype(contact: 1.0, power: 1.2, eye: 1.0, speed: 0.7, fielding: 0.8, arm: 0.8)
        case .secondBase:
            return PositionArchetype(contact: 1.1, power: 0.8, eye: 1.05, speed: 1.05, fielding: 1.05, arm: 0.85)
        case .thirdBase:
            return PositionArchetype(contact: 0.95, power: 1.1, eye: 0.95, speed: 0.85, fielding: 0.95, arm: 1.1)
        case .SS:
            return PositionArchetype(contact: 1.0, power: 0.85, eye: 1.0, speed: 1.1, fielding: 1.15, arm: 1.05)
        case .LF, .RF:
            return PositionArchetype(contact: 0.95, power: 1.1, eye: 0.95, speed: 0.95, fielding: 0.9, arm: 1.1)
        case .CF:
            return PositionArchetype(contact: 1.0, power: 0.9, eye: 1.0, speed: 1.2, fielding: 1.1, arm: 1.0)
        case .DH:
            return PositionArchetype(contact: 1.0, power: 1.25, eye: 1.0, speed: 0.6, fielding: 0.5, arm: 0.5)
        case .P:
            // Pitchers don't use this but handle for safety
            return PositionArchetype(contact: 0.5, power: 0.5, eye: 0.5, speed: 0.7, fielding: 0.8, arm: 1.0)
        }
    }

    private func randomPosition(isPitcher: Bool) -> Position {
        if isPitcher {
            return .DH // Placeholder - pitchers use PitcherRole
        }
        return Position.allCases.filter { $0 != .DH }.randomElement()!
    }

    private func randomHighSchool() -> String {
        let names = ["Central", "Memorial", "Lincoln", "Washington", "Jefferson", "Roosevelt", "Kennedy", "Madison", "Jackson", "Adams"]
        let suffixes = ["High School", "Academy", "Preparatory", "School"]
        return "\(names.randomElement()!) \(suffixes.randomElement()!)"
    }

    private func clamp(_ value: Int, min: Int, max: Int) -> Int {
        Swift.min(Swift.max(value, min), max)
    }

    private func weightedRandom(_ options: [(Int, Double)]) -> Int {
        let total = options.reduce(0) { $0 + $1.1 }
        var random = Double.random(in: 0..<total)
        for (value, weight) in options {
            random -= weight
            if random <= 0 { return value }
        }
        return options.last!.0
    }

    private func assignRankings(_ prospects: inout [Prospect]) {
        prospects.sort { $0.trueOverall > $1.trueOverall }
        for (index, _) in prospects.enumerated() {
            if index < 500 {
                prospects[index].nationalRank = index + 1
            }
        }

        let byState = Dictionary(grouping: prospects) { $0.state }
        for (_, stateProspects) in byState {
            let sorted = stateProspects.sorted { $0.trueOverall > $1.trueOverall }
            for (index, prospect) in sorted.enumerated() {
                if let mainIndex = prospects.firstIndex(where: { $0.id == prospect.id }) {
                    prospects[mainIndex].stateRank = index + 1
                }
            }
        }
    }

    private func assignLocations(_ prospects: inout [Prospect]) {
        let states = [
            ("TX", ["Houston", "Dallas", "Austin", "San Antonio"], 0.15),
            ("CA", ["Los Angeles", "San Diego", "San Francisco", "Sacramento"], 0.12),
            ("FL", ["Miami", "Tampa", "Orlando", "Jacksonville"], 0.10),
            ("GA", ["Atlanta", "Savannah", "Augusta"], 0.06),
            ("NC", ["Charlotte", "Raleigh", "Durham"], 0.05),
            ("AZ", ["Phoenix", "Tucson", "Scottsdale"], 0.04),
            ("LA", ["New Orleans", "Baton Rouge", "Shreveport"], 0.04),
            ("OK", ["Oklahoma City", "Tulsa", "Norman"], 0.03),
            ("TN", ["Nashville", "Memphis", "Knoxville"], 0.03),
            ("AL", ["Birmingham", "Mobile", "Montgomery"], 0.03)
        ]

        for i in prospects.indices {
            let totalWeight = states.reduce(0) { $0 + $1.2 }
            var random = Double.random(in: 0..<totalWeight)

            for (state, cities, weight) in states {
                random -= weight
                if random <= 0 {
                    prospects[i].state = state
                    prospects[i].city = cities.randomElement()!
                    break
                }
            }

            if prospects[i].state.isEmpty {
                prospects[i].state = "TX"
                prospects[i].city = "Houston"
            }
        }
    }
}

struct PositionArchetype {
    let contactWeight: Double
    let powerWeight: Double
    let eyeWeight: Double
    let speedWeight: Double
    let fieldingWeight: Double
    let armWeight: Double

    init(contact: Double, power: Double, eye: Double, speed: Double, fielding: Double, arm: Double) {
        self.contactWeight = contact
        self.powerWeight = power
        self.eyeWeight = eye
        self.speedWeight = speed
        self.fieldingWeight = fielding
        self.armWeight = arm
    }
}
