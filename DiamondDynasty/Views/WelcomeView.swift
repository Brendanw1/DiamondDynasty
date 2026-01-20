import SwiftUI

struct WelcomeView: View {
    @EnvironmentObject var gameManager: GameManager
    @State private var showTeamSelection = false

    var body: some View {
        NavigationStack {
            ZStack {
                DynamicBackground()

                VStack(spacing: 40) {
                    Spacer()

                    // Logo/Title Area
                    VStack(spacing: 16) {
                        Image(systemName: "diamond.fill")
                            .font(.system(size: 80))
                            .foregroundStyle(.linearGradient(
                                colors: [.blue, .cyan],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))

                        Text("DIAMOND DYNASTY")
                            .font(AppTypography.headerLarge)
                            .foregroundColor(.primary)

                        Text("College Baseball Simulation")
                            .font(AppTypography.bodyFont)
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    // Action Buttons
                    VStack(spacing: 16) {
                        Button("New Dynasty") {
                            showTeamSelection = true
                        }
                        .buttonStyle(.primary)

                        Button("Continue Dynasty") {
                            // Load saved game
                        }
                        .buttonStyle(.secondary)
                        .disabled(!gameManager.hasExistingSave)
                    }
                    .padding(.horizontal, 32)

                    Spacer()
                        .frame(height: 60)
                }
            }
            .navigationDestination(isPresented: $showTeamSelection) {
                TeamSelectionView()
            }
        }
    }
}

#Preview {
    WelcomeView()
        .environmentObject(GameManager())
}
