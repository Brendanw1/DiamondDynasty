import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.teamColors) var teamColors

    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }

            RosterView()
                .tabItem {
                    Label("Roster", systemImage: "person.3.fill")
                }

            ScheduleView()
                .tabItem {
                    Label("Schedule", systemImage: "calendar")
                }

            RecruitingView()
                .tabItem {
                    Label("Recruiting", systemImage: "star.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .tint(teamColors.primary)
    }
}

#Preview {
    MainTabView()
        .environmentObject(GameManager())
}
