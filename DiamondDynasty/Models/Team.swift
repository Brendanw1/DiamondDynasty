import Foundation
import SwiftUI

struct Team: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var mascot: String
    var abbreviation: String
    var city: String
    var state: String
    var conference: Conference
    var primaryColor: String
    var secondaryColor: String
    var prestige: Int
    var facilitiesRating: Int
    var academicsRating: Int
    var budgetRating: Int
    var isUserTeam: Bool

    // MARK: - Computed Properties
    var fullName: String {
        "\(name) \(mascot)"
    }

    var colorScheme: TeamColorScheme {
        TeamColorScheme(
            primary: Color(hex: primaryColor),
            secondary: Color(hex: secondaryColor)
        )
    }

    var overallRating: Int {
        (prestige + facilitiesRating + academicsRating + budgetRating) / 4
    }

    // MARK: - Init from Core Data
    init(coreDataEntity cdTeam: CDTeam) {
        self.id = cdTeam.id ?? UUID()
        self.name = cdTeam.name ?? "Unknown"
        self.mascot = cdTeam.mascot ?? ""
        self.abbreviation = cdTeam.abbreviation ?? ""
        self.city = cdTeam.city ?? ""
        self.state = cdTeam.state ?? ""
        // Find conference by matching conferenceId or default to SEC
        self.conference = Conference.allConferences.first { $0.id == cdTeam.conferenceId } ?? .sec
        self.primaryColor = cdTeam.primaryColor ?? "#003087"
        self.secondaryColor = cdTeam.secondaryColor ?? "#FFFFFF"
        self.prestige = Int(cdTeam.prestige)
        self.facilitiesRating = Int(cdTeam.facilitiesRating)
        self.academicsRating = Int(cdTeam.academicsRating)
        self.budgetRating = Int(cdTeam.budgetRating)
        self.isUserTeam = cdTeam.isUserTeam
    }

    // MARK: - Standard Init
    init(
        id: UUID = UUID(),
        name: String,
        mascot: String,
        abbreviation: String,
        city: String,
        state: String,
        conference: Conference,
        primaryColor: String,
        secondaryColor: String,
        prestige: Int,
        facilitiesRating: Int,
        academicsRating: Int,
        budgetRating: Int,
        isUserTeam: Bool = false
    ) {
        self.id = id
        self.name = name
        self.mascot = mascot
        self.abbreviation = abbreviation
        self.city = city
        self.state = state
        self.conference = conference
        self.primaryColor = primaryColor
        self.secondaryColor = secondaryColor
        self.prestige = prestige
        self.facilitiesRating = facilitiesRating
        self.academicsRating = academicsRating
        self.budgetRating = budgetRating
        self.isUserTeam = isUserTeam
    }
}

// MARK: - Sample Teams
extension Team {
    static let sampleTeams: [Team] = [
        Team(
            name: "Virginia Tech",
            mascot: "Hokies",
            abbreviation: "VT",
            city: "Blacksburg",
            state: "VA",
            conference: .acc,
            primaryColor: "#861F41",
            secondaryColor: "#E5751F",
            prestige: 72,
            facilitiesRating: 75,
            academicsRating: 78,
            budgetRating: 70
        ),
        Team(
            name: "LSU",
            mascot: "Tigers",
            abbreviation: "LSU",
            city: "Baton Rouge",
            state: "LA",
            conference: .sec,
            primaryColor: "#461D7C",
            secondaryColor: "#FDD023",
            prestige: 95,
            facilitiesRating: 95,
            academicsRating: 70,
            budgetRating: 92
        ),
        Team(
            name: "Vanderbilt",
            mascot: "Commodores",
            abbreviation: "VANDY",
            city: "Nashville",
            state: "TN",
            conference: .sec,
            primaryColor: "#CFAE70",
            secondaryColor: "#000000",
            prestige: 92,
            facilitiesRating: 90,
            academicsRating: 95,
            budgetRating: 88
        ),
        Team(
            name: "Texas",
            mascot: "Longhorns",
            abbreviation: "TEX",
            city: "Austin",
            state: "TX",
            conference: .sec,
            primaryColor: "#BF5700",
            secondaryColor: "#FFFFFF",
            prestige: 90,
            facilitiesRating: 92,
            academicsRating: 82,
            budgetRating: 95
        ),
        Team(
            name: "Florida",
            mascot: "Gators",
            abbreviation: "UF",
            city: "Gainesville",
            state: "FL",
            conference: .sec,
            primaryColor: "#0021A5",
            secondaryColor: "#FA4616",
            prestige: 88,
            facilitiesRating: 88,
            academicsRating: 80,
            budgetRating: 90
        ),
        Team(
            name: "Tennessee",
            mascot: "Volunteers",
            abbreviation: "TENN",
            city: "Knoxville",
            state: "TN",
            conference: .sec,
            primaryColor: "#FF8200",
            secondaryColor: "#FFFFFF",
            prestige: 87,
            facilitiesRating: 85,
            academicsRating: 75,
            budgetRating: 88
        ),
        Team(
            name: "Arkansas",
            mascot: "Razorbacks",
            abbreviation: "ARK",
            city: "Fayetteville",
            state: "AR",
            conference: .sec,
            primaryColor: "#9D2235",
            secondaryColor: "#FFFFFF",
            prestige: 89,
            facilitiesRating: 88,
            academicsRating: 72,
            budgetRating: 85
        ),
        Team(
            name: "Ole Miss",
            mascot: "Rebels",
            abbreviation: "MISS",
            city: "Oxford",
            state: "MS",
            conference: .sec,
            primaryColor: "#CE1126",
            secondaryColor: "#14213D",
            prestige: 86,
            facilitiesRating: 84,
            academicsRating: 70,
            budgetRating: 82
        ),
        Team(
            name: "Wake Forest",
            mascot: "Demon Deacons",
            abbreviation: "WAKE",
            city: "Winston-Salem",
            state: "NC",
            conference: .acc,
            primaryColor: "#9E7E38",
            secondaryColor: "#000000",
            prestige: 78,
            facilitiesRating: 80,
            academicsRating: 92,
            budgetRating: 75
        ),
        Team(
            name: "North Carolina",
            mascot: "Tar Heels",
            abbreviation: "UNC",
            city: "Chapel Hill",
            state: "NC",
            conference: .acc,
            primaryColor: "#7BAFD4",
            secondaryColor: "#FFFFFF",
            prestige: 82,
            facilitiesRating: 85,
            academicsRating: 88,
            budgetRating: 82
        ),
        Team(
            name: "Miami",
            mascot: "Hurricanes",
            abbreviation: "MIA",
            city: "Coral Gables",
            state: "FL",
            conference: .acc,
            primaryColor: "#F47321",
            secondaryColor: "#005030",
            prestige: 84,
            facilitiesRating: 82,
            academicsRating: 80,
            budgetRating: 85
        ),
        Team(
            name: "Stanford",
            mascot: "Cardinal",
            abbreviation: "STAN",
            city: "Stanford",
            state: "CA",
            conference: .acc,
            primaryColor: "#8C1515",
            secondaryColor: "#FFFFFF",
            prestige: 85,
            facilitiesRating: 88,
            academicsRating: 98,
            budgetRating: 90
        ),
        Team(
            name: "Oregon State",
            mascot: "Beavers",
            abbreviation: "ORST",
            city: "Corvallis",
            state: "OR",
            conference: .pac12,
            primaryColor: "#DC4405",
            secondaryColor: "#000000",
            prestige: 83,
            facilitiesRating: 80,
            academicsRating: 75,
            budgetRating: 78
        ),
        Team(
            name: "Texas A&M",
            mascot: "Aggies",
            abbreviation: "TAMU",
            city: "College Station",
            state: "TX",
            conference: .sec,
            primaryColor: "#500000",
            secondaryColor: "#FFFFFF",
            prestige: 82,
            facilitiesRating: 90,
            academicsRating: 78,
            budgetRating: 92
        ),
        Team(
            name: "TCU",
            mascot: "Horned Frogs",
            abbreviation: "TCU",
            city: "Fort Worth",
            state: "TX",
            conference: .big12,
            primaryColor: "#4D1979",
            secondaryColor: "#A3A9AC",
            prestige: 80,
            facilitiesRating: 82,
            academicsRating: 80,
            budgetRating: 78
        ),
        Team(
            name: "Oklahoma State",
            mascot: "Cowboys",
            abbreviation: "OKST",
            city: "Stillwater",
            state: "OK",
            conference: .big12,
            primaryColor: "#FF7300",
            secondaryColor: "#000000",
            prestige: 78,
            facilitiesRating: 78,
            academicsRating: 72,
            budgetRating: 80
        )
    ]

    static var sample: Team {
        sampleTeams[0]
    }
}
