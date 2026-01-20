import SwiftUI
import Combine

@MainActor
class GameStateManager: ObservableObject {
    @Published var hasActiveSave: Bool = false
    @Published var currentSeason: Season?
    @Published var userTeam: Team?
    @Published var teamColorScheme: TeamColorScheme = .default

    init() {
        loadGameState()
    }

    func loadGameState() {
        // Load from Core Data on init
        // For now, default to no active save
        hasActiveSave = false
    }

    func startNewDynasty(with team: Team) {
        userTeam = team
        teamColorScheme = team.colorScheme
        hasActiveSave = true
    }

    func updateTeamColors(_ scheme: TeamColorScheme) {
        teamColorScheme = scheme
    }
}
