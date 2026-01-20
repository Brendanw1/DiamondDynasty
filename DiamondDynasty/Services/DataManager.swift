import Foundation
import CoreData

class DataManager {
    static let shared = DataManager()

    private let persistenceController = PersistenceController.shared
    private var context: NSManagedObjectContext {
        persistenceController.container.viewContext
    }

    private init() {}

    // MARK: - Save
    func save() {
        persistenceController.save()
    }

    // MARK: - Check for Existing Save
    func hasExistingSave() -> Bool {
        let request: NSFetchRequest<CDSeason> = CDSeason.fetchRequest()
        request.fetchLimit = 1

        do {
            let count = try context.count(for: request)
            return count > 0
        } catch {
            print("Error checking for existing save: \(error)")
            return false
        }
    }

    // MARK: - Initialize New Game
    func initializeNewGame(userTeamId: UUID) async {
        // Clear existing data
        persistenceController.deleteAllData()

        // Create initial season
        let season = CDSeason(context: context)
        season.id = UUID()
        season.year = 2026
        season.currentDate = createSeasonStartDate()
        season.phase = SeasonPhase.preseason.rawValue
        season.userTeamId = userTeamId
        season.recruitingPointsRemaining = Int16(Constants.weeklyRecruitingPoints)

        // Create teams (this would load from JSON in production)
        await createInitialTeams(userTeamId: userTeamId)

        save()
    }

    private func createSeasonStartDate() -> Date {
        var components = DateComponents()
        components.year = 2026
        components.month = 2
        components.day = 14
        return Calendar.current.date(from: components) ?? Date()
    }

    private func createInitialTeams(userTeamId: UUID) async {
        // Sample teams - in production, load from TeamData.json
        let teams: [(name: String, mascot: String, abbr: String, city: String, state: String, primary: String, secondary: String, prestige: Int)] = [
            ("Texas", "Longhorns", "TEX", "Austin", "TX", "#BF5700", "#FFFFFF", 95),
            ("LSU", "Tigers", "LSU", "Baton Rouge", "LA", "#461D7C", "#FDD023", 92),
            ("Vanderbilt", "Commodores", "VAN", "Nashville", "TN", "#CFAE70", "#000000", 90),
            ("Florida", "Gators", "FLA", "Gainesville", "FL", "#0021A5", "#FA4616", 88),
            ("Arkansas", "Razorbacks", "ARK", "Fayetteville", "AR", "#9D2235", "#FFFFFF", 87),
            ("Tennessee", "Volunteers", "TENN", "Knoxville", "TN", "#FF8200", "#FFFFFF", 86),
            ("Ole Miss", "Rebels", "MISS", "Oxford", "MS", "#CE1126", "#14213D", 85),
            ("Texas A&M", "Aggies", "TAMU", "College Station", "TX", "#500000", "#FFFFFF", 84),
            ("Virginia", "Cavaliers", "UVA", "Charlottesville", "VA", "#232D4B", "#F84C1E", 82),
            ("Wake Forest", "Demon Deacons", "WAKE", "Winston-Salem", "NC", "#9E7E38", "#000000", 80)
        ]

        for (index, teamData) in teams.enumerated() {
            let team = CDTeam(context: context)
            let teamId = index == 0 ? userTeamId : UUID() // First team is user's team
            team.id = teamId
            team.name = teamData.name
            team.mascot = teamData.mascot
            team.abbreviation = teamData.abbr
            team.city = teamData.city
            team.state = teamData.state
            team.primaryColor = teamData.primary
            team.secondaryColor = teamData.secondary
            team.prestige = Int16(teamData.prestige)
            team.facilitiesRating = Int16(teamData.prestige - Int.random(in: 0...10))
            team.academicsRating = Int16(Int.random(in: 70...95))
            team.budgetRating = Int16(teamData.prestige - Int.random(in: 0...15))
            team.isUserTeam = (teamId == userTeamId)
            team.conferenceId = UUID() // Would be proper conference UUID in production
        }
    }

    // MARK: - Get User Team
    func getUserTeam() -> Team? {
        let request: NSFetchRequest<CDTeam> = CDTeam.fetchRequest()
        request.predicate = NSPredicate(format: "isUserTeam == YES")
        request.fetchLimit = 1

        do {
            if let cdTeam = try context.fetch(request).first {
                return Team(coreDataEntity: cdTeam)
            }
        } catch {
            print("Error fetching user team: \(error)")
        }

        return nil
    }

    // MARK: - Get Current Season
    func getCurrentSeason() -> Season? {
        let request: NSFetchRequest<CDSeason> = CDSeason.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \CDSeason.year, ascending: false)]
        request.fetchLimit = 1

        do {
            if let cdSeason = try context.fetch(request).first {
                return Season(coreDataEntity: cdSeason)
            }
        } catch {
            print("Error fetching current season: \(error)")
        }

        return nil
    }

    // MARK: - Get All Teams
    func getAllTeams() -> [Team] {
        let request: NSFetchRequest<CDTeam> = CDTeam.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \CDTeam.prestige, ascending: false)]

        do {
            let cdTeams = try context.fetch(request)
            return cdTeams.map { Team(coreDataEntity: $0) }
        } catch {
            print("Error fetching teams: \(error)")
            return []
        }
    }

    // MARK: - Get Players for Team
    func getPlayers(for teamId: UUID) -> [Player] {
        let request: NSFetchRequest<CDPlayer> = CDPlayer.fetchRequest()
        request.predicate = NSPredicate(format: "team.id == %@", teamId as CVarArg)

        do {
            let cdPlayers = try context.fetch(request)
            return cdPlayers.map { Player(coreDataEntity: $0) }
        } catch {
            print("Error fetching players: \(error)")
            return []
        }
    }
}

// MARK: - Swift Model Conversions
// Team init is defined in Team.swift as init(coreDataEntity:)

extension Season {
    init(coreDataEntity cdSeason: CDSeason) {
        self.init(
            id: cdSeason.id ?? UUID(),
            year: Int(cdSeason.year),
            currentDate: cdSeason.currentDate ?? Date(),
            phase: SeasonPhase(rawValue: cdSeason.phase ?? "") ?? .preseason,
            userTeamId: cdSeason.userTeamId ?? UUID(),
            weeklyRecruitingPoints: Constants.weeklyRecruitingPoints,
            remainingRecruitingPoints: Int(cdSeason.recruitingPointsRemaining)
        )
    }
}
