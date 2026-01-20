import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.teamColors) var teamColors

    var body: some View {
        NavigationStack {
            ZStack {
                DynamicBackground()

                List {
                    Section("Game") {
                        NavigationLink {
                            Text("Simulation Settings")
                        } label: {
                            SettingsRow(icon: "gamecontroller.fill", title: "Simulation")
                        }

                        NavigationLink {
                            Text("Difficulty Settings")
                        } label: {
                            SettingsRow(icon: "slider.horizontal.3", title: "Difficulty")
                        }
                    }

                    Section("Dynasty") {
                        NavigationLink {
                            Text("Dynasty History")
                        } label: {
                            SettingsRow(icon: "clock.fill", title: "Dynasty History")
                        }

                        NavigationLink {
                            Text("Records")
                        } label: {
                            SettingsRow(icon: "trophy.fill", title: "Records")
                        }
                    }

                    Section("Data") {
                        Button {
                            // Save game
                        } label: {
                            SettingsRow(icon: "square.and.arrow.down.fill", title: "Save Game")
                        }

                        Button {
                            // Export data
                        } label: {
                            SettingsRow(icon: "square.and.arrow.up.fill", title: "Export Data")
                        }
                    }

                    Section("About") {
                        HStack {
                            Text("Version")
                            Spacer()
                            Text("1.0.0")
                                .foregroundColor(.secondary)
                        }
                    }

                    Section {
                        Button(role: .destructive) {
                            // Reset dynasty
                        } label: {
                            HStack {
                                Spacer()
                                Text("Reset Dynasty")
                                Spacer()
                            }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String

    @Environment(\.teamColors) var teamColors

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(teamColors.primary)
                .frame(width: 24)

            Text(title)
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(GameManager())
}
