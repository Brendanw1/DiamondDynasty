import SwiftUI

struct ContentView: View {
    @EnvironmentObject var gameManager: GameManager

    var body: some View {
        Group {
            if gameManager.isLoading {
                LoadingView()
            } else if gameManager.userTeam != nil {
                MainTabView()
                    .environment(\.teamColors, gameManager.teamColors)
            } else {
                TeamSelectionView()
            }
        }
    }
}

// MARK: - Loading View
struct LoadingView: View {
    var body: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)
            Text("Loading...")
                .font(.headline)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Team Colors Environment Key
struct TeamColorsKey: EnvironmentKey {
    static let defaultValue = TeamColorScheme.default
}

extension EnvironmentValues {
    var teamColors: TeamColorScheme {
        get { self[TeamColorsKey.self] }
        set { self[TeamColorsKey.self] = newValue }
    }
}

#Preview {
    ContentView()
        .environmentObject(GameManager())
}
