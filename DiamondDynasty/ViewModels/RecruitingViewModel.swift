import SwiftUI
import Combine

@MainActor
class RecruitingViewModel: ObservableObject {
    @Published var prospects: [Prospect] = []
    @Published var watchList: [Prospect] = []
    @Published var offeredProspects: [Prospect] = []
    @Published var remainingPoints: Int = 100
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let persistenceController: PersistenceController

    init(persistenceController: PersistenceController = .shared) {
        self.persistenceController = persistenceController
    }

    func loadProspects() {
        isLoading = true
        // Load from Core Data
        prospects = [Prospect.sample]
        isLoading = false
    }

    func scoutProspect(_ prospect: Prospect) -> Bool {
        let cost = 10
        guard remainingPoints >= cost else {
            errorMessage = "Not enough recruiting points"
            return false
        }

        remainingPoints -= cost
        // Reveal scouted ratings
        // Update prospect in database
        return true
    }

    func contactProspect(_ prospect: Prospect) -> Bool {
        let cost = 5
        guard remainingPoints >= cost else {
            errorMessage = "Not enough recruiting points"
            return false
        }

        remainingPoints -= cost
        // Increase interest level
        return true
    }

    func scheduleVisit(_ prospect: Prospect) -> Bool {
        let cost = 20
        guard remainingPoints >= cost else {
            errorMessage = "Not enough recruiting points"
            return false
        }

        remainingPoints -= cost
        // Schedule visit
        return true
    }

    func offerScholarship(_ prospect: Prospect) -> Bool {
        let cost = 15
        guard remainingPoints >= cost else {
            errorMessage = "Not enough recruiting points"
            return false
        }

        remainingPoints -= cost
        // Make offer
        return true
    }

    func addToWatchList(_ prospect: Prospect) {
        if !watchList.contains(where: { $0.id == prospect.id }) {
            watchList.append(prospect)
        }
    }

    func removeFromWatchList(_ prospect: Prospect) {
        watchList.removeAll { $0.id == prospect.id }
    }

    var prospectsByStarRating: [Int: [Prospect]] {
        Dictionary(grouping: prospects) { $0.starRating }
    }

    func filteredProspects(position: Position?) -> [Prospect] {
        guard let position = position else { return prospects }
        return prospects.filter { $0.position == position }
    }
}
