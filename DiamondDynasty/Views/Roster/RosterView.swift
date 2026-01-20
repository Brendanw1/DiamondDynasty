import SwiftUI

struct RosterView: View {
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.teamColors) var teamColors

    @State private var selectedTab: RosterTab = .hitters
    @State private var selectedPlayer: PositionPlayer?
    @State private var selectedPitcher: Pitcher?
    @State private var sortBy: SortOption = .overall

    enum RosterTab: String, CaseIterable {
        case hitters = "Hitters"
        case pitchers = "Pitchers"
    }

    enum SortOption: String, CaseIterable {
        case overall = "Overall"
        case position = "Position"
        case name = "Name"
    }

    var sortedHitters: [PositionPlayer] {
        let hitters = gameManager.getUserHitters()
        switch sortBy {
        case .overall:
            return hitters.sorted { $0.overall > $1.overall }
        case .position:
            return hitters.sorted { $0.position.rawValue < $1.position.rawValue }
        case .name:
            return hitters.sorted { $0.lastName < $1.lastName }
        }
    }

    var sortedPitchers: [Pitcher] {
        let pitchers = gameManager.getUserPitchers()
        switch sortBy {
        case .overall:
            return pitchers.sorted { $0.overall > $1.overall }
        case .position:
            return pitchers.sorted { $0.role.rawValue < $1.role.rawValue }
        case .name:
            return pitchers.sorted { $0.lastName < $1.lastName }
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DynamicBackground()

                VStack(spacing: 0) {
                    // Segmented picker
                    Picker("Roster Type", selection: $selectedTab) {
                        ForEach(RosterTab.allCases, id: \.self) { tab in
                            Text(tab.rawValue).tag(tab)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding()

                    // Sort picker
                    HStack {
                        Text("Sort by:")
                            .font(AppTypography.captionFont)
                            .foregroundColor(.secondary)
                        Picker("Sort", selection: $sortBy) {
                            ForEach(SortOption.allCases, id: \.self) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                        .pickerStyle(.menu)
                        Spacer()

                        Text("\(selectedTab == .hitters ? sortedHitters.count : sortedPitchers.count) players")
                            .font(AppTypography.captionFont)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)

                    // Player list
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            switch selectedTab {
                            case .hitters:
                                ForEach(sortedHitters) { player in
                                    PlayerRowCard(player: player)
                                        .onTapGesture {
                                            selectedPlayer = player
                                        }
                                }
                            case .pitchers:
                                ForEach(sortedPitchers) { pitcher in
                                    PitcherRowCard(pitcher: pitcher)
                                        .onTapGesture {
                                            selectedPitcher = pitcher
                                        }
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 20)
                    }
                }
            }
            .navigationTitle("Roster")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $selectedPlayer) { player in
                PlayerDetailView(player: player)
                    .environment(\.teamColors, teamColors)
            }
            .sheet(item: $selectedPitcher) { pitcher in
                PitcherDetailView(pitcher: pitcher)
                    .environment(\.teamColors, teamColors)
            }
        }
    }
}

struct PlayerRowCard: View {
    let player: PositionPlayer
    @Environment(\.teamColors) var teamColors

    var body: some View {
        HStack(spacing: 12) {
            // Position badge
            Text(player.position.shortName)
                .font(AppTypography.positionLabel)
                .foregroundColor(teamColors.primaryText)
                .frame(width: 36, height: 36)
                .background(teamColors.primary)
                .cornerRadius(8)

            VStack(alignment: .leading, spacing: 2) {
                Text(player.fullName)
                    .font(AppTypography.playerName)

                Text("\(player.year.shortName) • \(player.heightFormatted) • \(player.weightPounds) lbs")
                    .font(AppTypography.captionFont)
                    .foregroundColor(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(player.overall)")
                    .font(AppTypography.statsLarge)
                    .foregroundColor(AppColors.ratingColor(for: player.overall))

                Text("OVR")
                    .font(AppTypography.captionFont)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(teamColors.borderColor, lineWidth: 1)
        )
    }
}

struct PitcherRowCard: View {
    let pitcher: Pitcher
    @Environment(\.teamColors) var teamColors

    var body: some View {
        HStack(spacing: 12) {
            // Role badge
            Text(pitcher.role.shortName)
                .font(AppTypography.positionLabel)
                .foregroundColor(teamColors.primaryText)
                .frame(width: 36, height: 36)
                .background(teamColors.primary)
                .cornerRadius(8)

            VStack(alignment: .leading, spacing: 2) {
                Text(pitcher.fullName)
                    .font(AppTypography.playerName)

                Text("\(pitcher.year.shortName) • \(pitcher.throwsHand.rawValue)HP • \(pitcher.velocityRange)")
                    .font(AppTypography.captionFont)
                    .foregroundColor(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(pitcher.overall)")
                    .font(AppTypography.statsLarge)
                    .foregroundColor(AppColors.ratingColor(for: pitcher.overall))

                Text("OVR")
                    .font(AppTypography.captionFont)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(teamColors.borderColor, lineWidth: 1)
        )
    }
}

#Preview {
    RosterView()
        .environmentObject(GameManager())
}
