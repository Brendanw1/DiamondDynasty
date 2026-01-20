import Foundation

struct PositionPlayer: Identifiable, Codable, Hashable {
    let id: UUID
    var teamId: UUID?

    // Bio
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

    // Hitting Ratings (1-99)
    var contact: Int
    var power: Int
    var eye: Int                    // Plate discipline
    var avoidKs: Int
    var clutch: Int
    var bunting: Int

    // Batting Tendencies
    var pullTendency: Double        // -1 to 1 (pull to oppo)
    var flyBallRate: Double         // 0 to 1
    var aggressiveness: Double      // Swing rate tendency

    // Fielding Ratings (1-99)
    var fielding: Int
    var armStrength: Int
    var armAccuracy: Int
    var range: Int
    var catcherAbility: Int         // Only for catchers
    var catcherArm: Int             // Only for catchers

    // Physical
    var speed: Int
    var durability: Int

    // Mental
    var baseballIQ: Int
    var workEthic: Int
    var composure: Int

    // Potentials (ceiling for each rating)
    var contactPotential: Int
    var powerPotential: Int
    var eyePotential: Int
    var speedPotential: Int
    var fieldingPotential: Int

    // Hidden (not shown to player initially, revealed through scouting)
    var personality: Int            // Affects recruiting, chemistry
    var injuryProneness: Int
    var realPotential: Int          // True overall ceiling

    // Computed
    var overall: Int {
        calculateOverall()
    }

    var fullName: String {
        "\(firstName) \(lastName)"
    }

    var heightFormatted: String {
        let feet = heightInches / 12
        let inches = heightInches % 12
        return "\(feet)'\(inches)\""
    }

    var batsThrows: String {
        "\(bats.rawValue)/\(throwsHand.rawValue)"
    }

    private func calculateOverall() -> Int {
        // Position-weighted calculation
        let hitWeight: Double
        let fieldWeight: Double

        switch position {
        case .C:
            hitWeight = 0.45
            fieldWeight = 0.55
        case .SS, .secondBase:
            hitWeight = 0.50
            fieldWeight = 0.50
        case .thirdBase:
            hitWeight = 0.55
            fieldWeight = 0.45
        case .firstBase, .DH:
            hitWeight = 0.75
            fieldWeight = 0.25
        case .CF:
            hitWeight = 0.50
            fieldWeight = 0.50
        case .LF, .RF:
            hitWeight = 0.60
            fieldWeight = 0.40
        case .P:
            // Pitchers shouldn't be PositionPlayers but handle for safety
            hitWeight = 0.50
            fieldWeight = 0.50
        }

        let hitScore = Double(contact + power + eye) / 3.0
        let fieldScore = Double(fielding + armStrength + range) / 3.0
        let speedScore = Double(speed) * 0.15

        return Int(hitScore * hitWeight + fieldScore * fieldWeight + speedScore)
    }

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
        contact: Int,
        power: Int,
        eye: Int,
        avoidKs: Int,
        clutch: Int,
        bunting: Int,
        pullTendency: Double = 0.0,
        flyBallRate: Double = 0.4,
        aggressiveness: Double = 0.5,
        fielding: Int,
        armStrength: Int,
        armAccuracy: Int,
        range: Int,
        catcherAbility: Int = 0,
        catcherArm: Int = 0,
        speed: Int,
        durability: Int,
        baseballIQ: Int,
        workEthic: Int,
        composure: Int,
        contactPotential: Int,
        powerPotential: Int,
        eyePotential: Int,
        speedPotential: Int,
        fieldingPotential: Int,
        personality: Int = 50,
        injuryProneness: Int = 30,
        realPotential: Int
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
        self.contact = contact
        self.power = power
        self.eye = eye
        self.avoidKs = avoidKs
        self.clutch = clutch
        self.bunting = bunting
        self.pullTendency = pullTendency
        self.flyBallRate = flyBallRate
        self.aggressiveness = aggressiveness
        self.fielding = fielding
        self.armStrength = armStrength
        self.armAccuracy = armAccuracy
        self.range = range
        self.catcherAbility = catcherAbility
        self.catcherArm = catcherArm
        self.speed = speed
        self.durability = durability
        self.baseballIQ = baseballIQ
        self.workEthic = workEthic
        self.composure = composure
        self.contactPotential = contactPotential
        self.powerPotential = powerPotential
        self.eyePotential = eyePotential
        self.speedPotential = speedPotential
        self.fieldingPotential = fieldingPotential
        self.personality = personality
        self.injuryProneness = injuryProneness
        self.realPotential = realPotential
    }
}

// MARK: - Sample Data
extension PositionPlayer {
    static let sample = PositionPlayer(
        firstName: "Jake",
        lastName: "Mitchell",
        position: .SS,
        year: .JR,
        age: 21,
        heightInches: 73,
        weightPounds: 185,
        bats: .R,
        throwsHand: .R,
        contact: 78,
        power: 71,
        eye: 62,
        avoidKs: 65,
        clutch: 75,
        bunting: 45,
        fielding: 82,
        armStrength: 75,
        armAccuracy: 78,
        range: 80,
        speed: 85,
        durability: 70,
        baseballIQ: 72,
        workEthic: 80,
        composure: 68,
        contactPotential: 85,
        powerPotential: 78,
        eyePotential: 70,
        speedPotential: 87,
        fieldingPotential: 88,
        realPotential: 84
    )
}
