import SwiftUI

struct TeamSelectionView: View {
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.dismiss) var dismiss

    @State private var selectedTeam: Team?
    @State private var searchText = ""

    // Use sample teams from Team model
    let sampleTeams: [Team] = Team.sampleTeams

    var filteredTeams: [Team] {
        if searchText.isEmpty {
            return sampleTeams
        }
        return sampleTeams.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.mascot.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        ZStack {
            DynamicBackground()

            VStack(spacing: 0) {
                // Search bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    TextField("Search teams...", text: $searchText)
                }
                .padding(12)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .padding()

                // Team list
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredTeams) { team in
                            TeamSelectionCard(
                                team: team,
                                isSelected: selectedTeam?.id == team.id
                            ) {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    selectedTeam = team
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                }

                // Confirm button
                if let team = selectedTeam {
                    VStack(spacing: 8) {
                        Text("Selected: \(team.fullName)")
                            .font(AppTypography.bodyBold)

                        Button("Start Dynasty") {
                            gameManager.newGame(teamId: team.id)
                        }
                        .buttonStyle(.primary)
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                }
            }
        }
        .navigationTitle("Select Your Team")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct TeamSelectionCard: View {
    let team: Team
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Team color indicator
                RoundedRectangle(cornerRadius: 8)
                    .fill(team.colorScheme.primary)
                    .frame(width: 50, height: 50)
                    .overlay(
                        Text(team.abbreviation)
                            .font(AppTypography.captionBold)
                            .foregroundColor(team.colorScheme.primaryText)
                    )

                VStack(alignment: .leading, spacing: 4) {
                    Text(team.fullName)
                        .font(AppTypography.playerName)
                        .foregroundColor(.primary)

                    Text("\(team.city), \(team.state)")
                        .font(AppTypography.captionFont)
                        .foregroundColor(.secondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("Prestige")
                        .font(AppTypography.captionFont)
                        .foregroundColor(.secondary)

                    Text("\(team.prestige)")
                        .font(AppTypography.statsLarge)
                        .foregroundColor(AppColors.ratingColor(for: team.prestige))
                }
            }
            .padding()
            .background(isSelected ? team.colorScheme.cardBackground : Color(.systemBackground))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? team.colorScheme.primary : Color.clear, lineWidth: 2)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        TeamSelectionView()
            .environmentObject(GameManager())
    }
}
