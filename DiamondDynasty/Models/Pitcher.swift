import Foundation

struct Pitcher: Identifiable, Codable, Hashable {
    let id: UUID
    var teamId: UUID?

    // Bio
    var firstName: String
    var lastName: String
    var role: PitcherRole
    var year: Year
    var age: Int
    var heightInches: Int
    var weightPounds: Int
    var throwsHand: Hand

    // Pitch Arsenal (nil if they don't throw it, 1-99 if they do)
    var fastball: Int?
    var fastballMovement: Int?
    var slider: Int?
    var curveball: Int?
    var changeup: Int?
    var cutter: Int?
    var sinker: Int?
    var splitter: Int?

    // Velocity
    var velocityMin: Int
    var velocityMax: Int

    // Pitching Ratings (1-99)
    var control: Int
    var stamina: Int
    var holdRunners: Int

    // Tendencies
    var groundBallRate: Double

    // Mental
    var composure: Int
    var workEthic: Int
    var pitchingIQ: Int

    // Physical
    var durability: Int
    var armSlot: ArmSlot

    // Potentials
    var controlPotential: Int
    var staminaPotential: Int
    var stuffPotential: Int

    // Hidden
    var injuryProneness: Int
    var realPotential: Int

    // Computed
    var overall: Int {
        calculateOverall()
    }

    var stuff: Int {
        calculateStuff()
    }

    var fullName: String {
        "\(firstName) \(lastName)"
    }

    var heightFormatted: String {
        let feet = heightInches / 12
        let inches = heightInches % 12
        return "\(feet)'\(inches)\""
    }

    var velocityRange: String {
        "\(velocityMin)-\(velocityMax) mph"
    }

    var pitchArsenal: [(name: String, rating: Int)] {
        var pitches: [(String, Int)] = []
        if let fb = fastball { pitches.append(("Fastball", fb)) }
        if let sl = slider { pitches.append(("Slider", sl)) }
        if let cb = curveball { pitches.append(("Curveball", cb)) }
        if let ch = changeup { pitches.append(("Changeup", ch)) }
        if let cut = cutter { pitches.append(("Cutter", cut)) }
        if let sink = sinker { pitches.append(("Sinker", sink)) }
        if let split = splitter { pitches.append(("Splitter", split)) }
        return pitches.sorted { $0.1 > $1.1 }
    }

    private func calculateOverall() -> Int {
        let stuffWeight: Double
        let controlWeight: Double
        let staminaWeight: Double

        switch role {
        case .SP:
            stuffWeight = 0.45
            controlWeight = 0.35
            staminaWeight = 0.20
        case .RP:
            stuffWeight = 0.50
            controlWeight = 0.35
            staminaWeight = 0.15
        case .CL:
            stuffWeight = 0.55
            controlWeight = 0.30
            staminaWeight = 0.15
        }

        return Int(
            Double(stuff) * stuffWeight +
            Double(control) * controlWeight +
            Double(stamina) * staminaWeight
        )
    }

    private func calculateStuff() -> Int {
        // Average of top 3 pitches
        let allPitches = [fastball, slider, curveball, changeup, cutter, sinker, splitter]
            .compactMap { $0 }
            .sorted(by: >)

        let topPitches = Array(allPitches.prefix(3))
        guard !topPitches.isEmpty else { return 50 }
        return topPitches.reduce(0, +) / topPitches.count
    }

    init(
        id: UUID = UUID(),
        teamId: UUID? = nil,
        firstName: String,
        lastName: String,
        role: PitcherRole,
        year: Year,
        age: Int,
        heightInches: Int,
        weightPounds: Int,
        throwsHand: Hand,
        fastball: Int? = nil,
        fastballMovement: Int? = nil,
        slider: Int? = nil,
        curveball: Int? = nil,
        changeup: Int? = nil,
        cutter: Int? = nil,
        sinker: Int? = nil,
        splitter: Int? = nil,
        velocityMin: Int,
        velocityMax: Int,
        control: Int,
        stamina: Int,
        holdRunners: Int,
        groundBallRate: Double = 0.45,
        composure: Int,
        workEthic: Int,
        pitchingIQ: Int,
        durability: Int,
        armSlot: ArmSlot = .threeQuarters,
        controlPotential: Int,
        staminaPotential: Int,
        stuffPotential: Int,
        injuryProneness: Int = 30,
        realPotential: Int
    ) {
        self.id = id
        self.teamId = teamId
        self.firstName = firstName
        self.lastName = lastName
        self.role = role
        self.year = year
        self.age = age
        self.heightInches = heightInches
        self.weightPounds = weightPounds
        self.throwsHand = throwsHand
        self.fastball = fastball
        self.fastballMovement = fastballMovement
        self.slider = slider
        self.curveball = curveball
        self.changeup = changeup
        self.cutter = cutter
        self.sinker = sinker
        self.splitter = splitter
        self.velocityMin = velocityMin
        self.velocityMax = velocityMax
        self.control = control
        self.stamina = stamina
        self.holdRunners = holdRunners
        self.groundBallRate = groundBallRate
        self.composure = composure
        self.workEthic = workEthic
        self.pitchingIQ = pitchingIQ
        self.durability = durability
        self.armSlot = armSlot
        self.controlPotential = controlPotential
        self.staminaPotential = staminaPotential
        self.stuffPotential = stuffPotential
        self.injuryProneness = injuryProneness
        self.realPotential = realPotential
    }
}

// MARK: - Sample Data
extension Pitcher {
    static let sample = Pitcher(
        firstName: "Marcus",
        lastName: "Johnson",
        role: .SP,
        year: .JR,
        age: 21,
        heightInches: 75,
        weightPounds: 205,
        throwsHand: .R,
        fastball: 75,
        fastballMovement: 70,
        slider: 72,
        curveball: 65,
        changeup: 60,
        velocityMin: 91,
        velocityMax: 96,
        control: 68,
        stamina: 72,
        holdRunners: 55,
        composure: 70,
        workEthic: 85,
        pitchingIQ: 72,
        durability: 75,
        controlPotential: 78,
        staminaPotential: 80,
        stuffPotential: 82,
        realPotential: 80
    )
}
