import Foundation

struct Prospect: Identifiable, Codable {
    let id: UUID

    // Bio
    var firstName: String
    var lastName: String
    var position: Position
    var isPitcher: Bool
    var highSchool: String
    var city: String
    var state: String
    var classYear: Int

    // Public Ratings (visible to all)
    var starRating: Int             // 1-5 stars
    var nationalRank: Int?          // Top 500 have ranks
    var stateRank: Int

    // Scouted Ratings (revealed through scouting actions)
    var scoutedOverall: Int?
    var scoutedPotential: Int?
    var scoutedRatings: [String: Int]

    // True Ratings (hidden from player, used in simulation)
    var trueOverall: Int
    var truePotential: Int
    var trueRatings: [String: Int]

    // Recruiting State
    var committedTeamId: UUID?
    var interestLevels: [UUID: Int]     // teamId: interest (0-100)
    var isVisiting: UUID?               // Currently visiting this team
    var offeredBy: Set<UUID>            // Teams that have offered

    // Preferences (hidden, affect recruiting)
    var prefersPrestige: Double
    var prefersPlayingTime: Double
    var prefersProximity: Double
    var prefersAcademics: Double
    var prefersFacilities: Double
    var loyalty: Double

    var fullName: String {
        "\(firstName) \(lastName)"
    }

    var location: String {
        "\(city), \(state)"
    }

    var isCommitted: Bool {
        committedTeamId != nil
    }

    var starsDisplay: String {
        String(repeating: "★", count: starRating) + String(repeating: "☆", count: 5 - starRating)
    }

    init(
        id: UUID = UUID(),
        firstName: String,
        lastName: String,
        position: Position,
        isPitcher: Bool,
        highSchool: String,
        city: String,
        state: String,
        classYear: Int,
        starRating: Int,
        nationalRank: Int? = nil,
        stateRank: Int,
        scoutedOverall: Int? = nil,
        scoutedPotential: Int? = nil,
        scoutedRatings: [String: Int] = [:],
        trueOverall: Int,
        truePotential: Int,
        trueRatings: [String: Int],
        committedTeamId: UUID? = nil,
        interestLevels: [UUID: Int] = [:],
        isVisiting: UUID? = nil,
        offeredBy: Set<UUID> = [],
        prefersPrestige: Double = 0.5,
        prefersPlayingTime: Double = 0.5,
        prefersProximity: Double = 0.5,
        prefersAcademics: Double = 0.5,
        prefersFacilities: Double = 0.5,
        loyalty: Double = 0.5
    ) {
        self.id = id
        self.firstName = firstName
        self.lastName = lastName
        self.position = position
        self.isPitcher = isPitcher
        self.highSchool = highSchool
        self.city = city
        self.state = state
        self.classYear = classYear
        self.starRating = starRating
        self.nationalRank = nationalRank
        self.stateRank = stateRank
        self.scoutedOverall = scoutedOverall
        self.scoutedPotential = scoutedPotential
        self.scoutedRatings = scoutedRatings
        self.trueOverall = trueOverall
        self.truePotential = truePotential
        self.trueRatings = trueRatings
        self.committedTeamId = committedTeamId
        self.interestLevels = interestLevels
        self.isVisiting = isVisiting
        self.offeredBy = offeredBy
        self.prefersPrestige = prefersPrestige
        self.prefersPlayingTime = prefersPlayingTime
        self.prefersProximity = prefersProximity
        self.prefersAcademics = prefersAcademics
        self.prefersFacilities = prefersFacilities
        self.loyalty = loyalty
    }
}

// MARK: - Sample Data
extension Prospect {
    static let sample = Prospect(
        firstName: "Tyler",
        lastName: "Williams",
        position: .SS,
        isPitcher: false,
        highSchool: "Central High School",
        city: "Houston",
        state: "TX",
        classYear: 2027,
        starRating: 5,
        nationalRank: 12,
        stateRank: 3,
        scoutedOverall: 72,
        scoutedPotential: 88,
        trueOverall: 70,
        truePotential: 90,
        trueRatings: [
            "contact": 68,
            "power": 72,
            "speed": 85,
            "fielding": 75
        ]
    )
}
