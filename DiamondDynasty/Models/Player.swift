import Foundation
import SwiftUI

struct Player: Identifiable, Codable, Hashable {
    let id: UUID
    var teamId: UUID?
    var firstName: String
    var lastName: String
    var position: Position
    var secondaryPosition: Position?
    var year: Year
    var age: Int
    var heightInches: Int
    var weightPounds: Int
    var bats: Hand
    var throwsHand: Hand
    var isPitcher: Bool
    var pitcherRole: PitcherRole?
    var jerseyNumber: Int

    // MARK: - Hitting Ratings (1-99)
    var contact: Int
    var power: Int
    var eye: Int
    var avoidKs: Int
    var speed: Int
    var clutch: Int
    var bunting: Int

    // MARK: - Fielding Ratings
    var fielding: Int
    var armStrength: Int
    var armAccuracy: Int
    var range: Int
    var catcherAbility: Int
    var catcherArm: Int

    // MARK: - Pitching Ratings (for pitchers)
    var fastball: Int
    var fastballMovement: Int
    var slider: Int
    var curveball: Int
    var changeup: Int
    var cutter: Int
    var control: Int
    var stamina: Int
    var velocity: Int  // Top velocity

    // MARK: - Mental
    var workEthic: Int
    var intelligence: Int
    var durability: Int
    var composure: Int

    // MARK: - Potentials
    var overallPotential: Int
    var contactPotential: Int
    var powerPotential: Int
    var speedPotential: Int
    var fieldingPotential: Int
    var stuffPotential: Int  // For pitchers
    var controlPotential: Int

    // MARK: - Computed Properties
    var fullName: String {
        "\(firstName) \(lastName)"
    }

    var shortName: String {
        "\(firstName.prefix(1)). \(lastName)"
    }

    var heightFormatted: String {
        formatHeight(heightInches)
    }

    var batsThrows: String {
        "\(bats.rawValue)/\(throwsHand.rawValue)"
    }

    var overall: Int {
        if isPitcher {
            return calculatePitcherOverall()
        } else {
            return calculateHitterOverall()
        }
    }

    var topPitches: [(String, Int)] {
        guard isPitcher else { return [] }

        var pitches: [(String, Int)] = []
        if fastball > 0 { pitches.append(("FB", fastball)) }
        if slider > 0 { pitches.append(("SL", slider)) }
        if curveball > 0 { pitches.append(("CB", curveball)) }
        if changeup > 0 { pitches.append(("CH", changeup)) }
        if cutter > 0 { pitches.append(("CT", cutter)) }

        return pitches.sorted { $0.1 > $1.1 }
    }

    var stuff: Int {
        let pitches = [fastball, slider, curveball, changeup, cutter].filter { $0 > 0 }
        guard !pitches.isEmpty else { return 0 }
        let sorted = pitches.sorted(by: >)
        let top3 = sorted.prefix(3)
        return Int(top3.reduce(0, +) / top3.count)
    }

    private func calculateHitterOverall() -> Int {
        var weights: [(Int, Double)]

        switch position {
        case .C:
            weights = [
                (contact, 0.18), (power, 0.15), (eye, 0.12), (speed, 0.08),
                (fielding, 0.18), (armStrength, 0.12), (catcherAbility, 0.12), (clutch, 0.05)
            ]
        case .firstBase, .DH:
            weights = [
                (contact, 0.22), (power, 0.28), (eye, 0.15), (speed, 0.05),
                (fielding, 0.12), (armStrength, 0.05), (clutch, 0.08), (range, 0.05)
            ]
        case .secondBase, .SS:
            weights = [
                (contact, 0.20), (power, 0.12), (eye, 0.12), (speed, 0.15),
                (fielding, 0.18), (armStrength, 0.08), (range, 0.10), (clutch, 0.05)
            ]
        case .thirdBase:
            weights = [
                (contact, 0.18), (power, 0.20), (eye, 0.12), (speed, 0.08),
                (fielding, 0.15), (armStrength, 0.12), (range, 0.08), (clutch, 0.07)
            ]
        case .LF, .RF:
            weights = [
                (contact, 0.18), (power, 0.22), (eye, 0.12), (speed, 0.12),
                (fielding, 0.12), (armStrength, 0.12), (range, 0.07), (clutch, 0.05)
            ]
        case .CF:
            weights = [
                (contact, 0.18), (power, 0.15), (eye, 0.12), (speed, 0.18),
                (fielding, 0.15), (armStrength, 0.08), (range, 0.10), (clutch, 0.04)
            ]
        default:
            weights = [
                (contact, 0.20), (power, 0.18), (eye, 0.12), (speed, 0.12),
                (fielding, 0.15), (armStrength, 0.08), (range, 0.08), (clutch, 0.07)
            ]
        }

        let total = weights.reduce(0.0) { $0 + Double($1.0) * $1.1 }
        return Int(total)
    }

    private func calculatePitcherOverall() -> Int {
        let stuffValue = stuff
        let weights: [(Int, Double)] = [
            (stuffValue, 0.40),
            (control, 0.30),
            (stamina, 0.10),
            (composure, 0.10),
            (velocity - 80, 0.10)  // Velocity bonus
        ]

        let total = weights.reduce(0.0) { $0 + Double(max(0, $1.0)) * $1.1 }
        return Int(total).clamped(to: 25...99)
    }

    // MARK: - Initializers
    init(
        id: UUID = UUID(),
        teamId: UUID? = nil,
        firstName: String,
        lastName: String,
        position: Position,
        secondaryPosition: Position? = nil,
        year: Year,
        age: Int,
        heightInches: Int,
        weightPounds: Int,
        bats: Hand,
        throwsHand: Hand,
        isPitcher: Bool = false,
        pitcherRole: PitcherRole? = nil,
        jerseyNumber: Int = 0,
        contact: Int = 50,
        power: Int = 50,
        eye: Int = 50,
        avoidKs: Int = 50,
        speed: Int = 50,
        clutch: Int = 50,
        bunting: Int = 50,
        fielding: Int = 50,
        armStrength: Int = 50,
        armAccuracy: Int = 50,
        range: Int = 50,
        catcherAbility: Int = 0,
        catcherArm: Int = 0,
        fastball: Int = 0,
        fastballMovement: Int = 0,
        slider: Int = 0,
        curveball: Int = 0,
        changeup: Int = 0,
        cutter: Int = 0,
        control: Int = 50,
        stamina: Int = 50,
        velocity: Int = 0,
        workEthic: Int = 50,
        intelligence: Int = 50,
        durability: Int = 50,
        composure: Int = 50,
        overallPotential: Int = 60,
        contactPotential: Int = 60,
        powerPotential: Int = 60,
        speedPotential: Int = 60,
        fieldingPotential: Int = 60,
        stuffPotential: Int = 60,
        controlPotential: Int = 60
    ) {
        self.id = id
        self.teamId = teamId
        self.firstName = firstName
        self.lastName = lastName
        self.position = position
        self.secondaryPosition = secondaryPosition
        self.year = year
        self.age = age
        self.heightInches = heightInches
        self.weightPounds = weightPounds
        self.bats = bats
        self.throwsHand = throwsHand
        self.isPitcher = isPitcher
        self.pitcherRole = pitcherRole
        self.jerseyNumber = jerseyNumber
        self.contact = contact
        self.power = power
        self.eye = eye
        self.avoidKs = avoidKs
        self.speed = speed
        self.clutch = clutch
        self.bunting = bunting
        self.fielding = fielding
        self.armStrength = armStrength
        self.armAccuracy = armAccuracy
        self.range = range
        self.catcherAbility = catcherAbility
        self.catcherArm = catcherArm
        self.fastball = fastball
        self.fastballMovement = fastballMovement
        self.slider = slider
        self.curveball = curveball
        self.changeup = changeup
        self.cutter = cutter
        self.control = control
        self.stamina = stamina
        self.velocity = velocity
        self.workEthic = workEthic
        self.intelligence = intelligence
        self.durability = durability
        self.composure = composure
        self.overallPotential = overallPotential
        self.contactPotential = contactPotential
        self.powerPotential = powerPotential
        self.speedPotential = speedPotential
        self.fieldingPotential = fieldingPotential
        self.stuffPotential = stuffPotential
        self.controlPotential = controlPotential
    }
}

// MARK: - Core Data Conversion
extension Player {
    init(coreDataEntity cdPlayer: CDPlayer) {
        // Extract values into local variables to help the compiler
        let playerId = cdPlayer.id ?? UUID()
        let playerTeamId = cdPlayer.team?.id
        let playerFirstName = cdPlayer.firstName ?? ""
        let playerLastName = cdPlayer.lastName ?? ""
        let playerPosition = Position(rawValue: cdPlayer.position ?? "SS") ?? .SS
        let playerSecondaryPos: Position? = cdPlayer.secondaryPosition.flatMap { Position(rawValue: $0) }
        let playerYear = Year(rawValue: cdPlayer.year ?? "FR") ?? .FR
        let playerAge = Int(cdPlayer.age)
        let playerHeight = Int(cdPlayer.heightInches)
        let playerWeight = Int(cdPlayer.weightPounds)
        let playerBats = Hand(rawValue: cdPlayer.bats ?? "R") ?? .R
        let playerThrows = Hand(rawValue: cdPlayer.throws_ ?? "R") ?? .R
        let playerIsPitcher = cdPlayer.isPitcher

        self.init(
            id: playerId,
            teamId: playerTeamId,
            firstName: playerFirstName,
            lastName: playerLastName,
            position: playerPosition,
            secondaryPosition: playerSecondaryPos,
            year: playerYear,
            age: playerAge,
            heightInches: playerHeight,
            weightPounds: playerWeight,
            bats: playerBats,
            throwsHand: playerThrows,
            isPitcher: playerIsPitcher,
            pitcherRole: nil,
            jerseyNumber: 0,
            contact: Int(cdPlayer.contact),
            power: Int(cdPlayer.power),
            eye: Int(cdPlayer.eye),
            avoidKs: Int(cdPlayer.avoidKs),
            speed: Int(cdPlayer.speed),
            clutch: Int(cdPlayer.clutch),
            bunting: 50,
            fielding: Int(cdPlayer.fielding),
            armStrength: Int(cdPlayer.armStrength),
            armAccuracy: Int(cdPlayer.armAccuracy),
            range: Int(cdPlayer.range),
            catcherAbility: Int(cdPlayer.catcherAbility),
            catcherArm: 50,
            fastball: Int(cdPlayer.fastball),
            fastballMovement: 50,
            slider: Int(cdPlayer.slider),
            curveball: Int(cdPlayer.curveball),
            changeup: Int(cdPlayer.changeup),
            cutter: 0,
            control: Int(cdPlayer.control),
            stamina: Int(cdPlayer.stamina),
            velocity: Int(cdPlayer.velocity),
            workEthic: Int(cdPlayer.workEthic),
            intelligence: Int(cdPlayer.intelligence),
            durability: Int(cdPlayer.durability),
            composure: 50,
            overallPotential: Int(cdPlayer.overallPotential),
            contactPotential: Int(cdPlayer.contactPotential),
            powerPotential: Int(cdPlayer.powerPotential),
            speedPotential: 50,
            fieldingPotential: 50,
            stuffPotential: 50,
            controlPotential: 50
        )
    }
}

// MARK: - Sample Data
extension Player {
    static let sampleHitter = Player(
        firstName: "Jake",
        lastName: "Mitchell",
        position: .SS,
        year: .JR,
        age: 21,
        heightInches: 73,
        weightPounds: 185,
        bats: .R,
        throwsHand: .R,
        isPitcher: false,
        jerseyNumber: 7,
        contact: 78,
        power: 71,
        eye: 62,
        avoidKs: 65,
        speed: 85,
        clutch: 75,
        fielding: 82,
        armStrength: 75,
        armAccuracy: 78,
        range: 80,
        overallPotential: 84,
        contactPotential: 85,
        powerPotential: 78
    )

    static let samplePitcher = Player(
        firstName: "Marcus",
        lastName: "Johnson",
        position: .P,
        year: .JR,
        age: 21,
        heightInches: 75,
        weightPounds: 205,
        bats: .R,
        throwsHand: .R,
        isPitcher: true,
        pitcherRole: .starter,
        jerseyNumber: 34,
        fastball: 75,
        fastballMovement: 68,
        slider: 72,
        curveball: 65,
        changeup: 60,
        control: 68,
        stamina: 72,
        velocity: 94,
        composure: 70,
        overallPotential: 80,
        stuffPotential: 82,
        controlPotential: 75
    )
}
