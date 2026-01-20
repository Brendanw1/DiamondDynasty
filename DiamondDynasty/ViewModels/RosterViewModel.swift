import SwiftUI
import Combine

@MainActor
class RosterViewModel: ObservableObject {
    @Published var positionPlayers: [PositionPlayer] = []
    @Published var pitchers: [Pitcher] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let persistenceController: PersistenceController

    init(persistenceController: PersistenceController = .shared) {
        self.persistenceController = persistenceController
    }

    func loadRoster(for teamId: UUID) {
        isLoading = true
        // Load from Core Data
        // For now, use sample data
        positionPlayers = [PositionPlayer.sample]
        pitchers = [Pitcher.sample]
        isLoading = false
    }

    func playersByPosition(_ position: Position) -> [PositionPlayer] {
        positionPlayers.filter { $0.position == position }
    }

    func pitchersByRole(_ role: PitcherRole) -> [Pitcher] {
        pitchers.filter { $0.role == role }
    }

    var starters: [PositionPlayer] {
        // Return best player at each position
        var lineup: [PositionPlayer] = []
        for position in Position.allCases where position != .DH {
            if let best = positionPlayers
                .filter({ $0.position == position })
                .max(by: { $0.overall < $1.overall }) {
                lineup.append(best)
            }
        }
        return lineup
    }

    var startingPitchers: [Pitcher] {
        pitchers
            .filter { $0.role == .SP }
            .sorted { $0.overall > $1.overall }
    }

    var bullpen: [Pitcher] {
        pitchers
            .filter { $0.role == .RP || $0.role == .CL }
            .sorted { $0.overall > $1.overall }
    }
}
