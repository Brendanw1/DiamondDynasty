import SwiftUI

struct StatsView: View {
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.teamColors) var teamColors
    @Environment(\.dismiss) var dismiss
    @State private var selectedTab: StatsTab = .hitting

    enum StatsTab: String, CaseIterable {
        case hitting = "Hitting"
        case pitching = "Pitching"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DynamicBackground()

                VStack(spacing: 0) {
                    Picker("Stats", selection: $selectedTab) {
                        ForEach(StatsTab.allCases, id: \.self) { tab in
                            Text(tab.rawValue).tag(tab)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding()

                    ScrollView {
                        if selectedTab == .hitting {
                            hittingStatsView
                        } else {
                            pitchingStatsView
                        }
                    }
                }
            }
            .navigationTitle("Team Stats")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var hittingStatsView: some View {
        VStack(spacing: 12) {
            // Header
            HStack {
                Text("Player")
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("AVG")
                    .frame(width: 45)
                Text("HR")
                    .frame(width: 35)
                Text("RBI")
                    .frame(width: 40)
                Text("OVR")
                    .frame(width: 40)
            }
            .font(AppTypography.captionBold)
            .foregroundColor(.secondary)
            .padding(.horizontal)

            Divider()
                .padding(.horizontal)

            let hitters = gameManager.getUserHitters().sorted { $0.overall > $1.overall }

            ForEach(hitters) { hitter in
                HitterStatRow(
                    hitter: hitter,
                    stats: gameManager.getPlayerSeasonStats(hitter.id)
                )
            }
        }
        .padding(.bottom)
    }

    private var pitchingStatsView: some View {
        VStack(spacing: 12) {
            // Header
            HStack {
                Text("Player")
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("ERA")
                    .frame(width: 45)
                Text("W-L")
                    .frame(width: 45)
                Text("K")
                    .frame(width: 35)
                Text("OVR")
                    .frame(width: 40)
            }
            .font(AppTypography.captionBold)
            .foregroundColor(.secondary)
            .padding(.horizontal)

            Divider()
                .padding(.horizontal)

            let pitchers = gameManager.getUserPitchers().sorted { $0.overall > $1.overall }

            ForEach(pitchers) { pitcher in
                PitcherStatRow(
                    pitcher: pitcher,
                    stats: gameManager.getPitcherSeasonStats(pitcher.id)
                )
            }
        }
        .padding(.bottom)
    }
}

struct HitterStatRow: View {
    let hitter: PositionPlayer
    let stats: PlayerSeasonStats?
    @Environment(\.teamColors) var teamColors

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(hitter.fullName)
                    .font(AppTypography.bodyFont)
                    .lineLimit(1)
                Text(hitter.position.shortName)
                    .font(AppTypography.captionFont)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // Season stats
            Text(stats?.averageFormatted ?? ".---")
                .font(AppTypography.statsFont)
                .foregroundColor(stats != nil ? .primary : .secondary)
                .frame(width: 45)

            Text(stats != nil ? "\(stats!.homeRuns)" : "-")
                .font(AppTypography.statsFont)
                .foregroundColor(stats != nil ? .primary : .secondary)
                .frame(width: 35)

            Text(stats != nil ? "\(stats!.rbi)" : "-")
                .font(AppTypography.statsFont)
                .foregroundColor(stats != nil ? .primary : .secondary)
                .frame(width: 40)

            Text("\(hitter.overall)")
                .font(AppTypography.statsFont)
                .foregroundColor(AppColors.ratingColor(for: hitter.overall))
                .frame(width: 40)
        }
        .padding(.horizontal)
        .padding(.vertical, 6)
    }
}

struct PitcherStatRow: View {
    let pitcher: Pitcher
    let stats: PitcherSeasonStats?
    @Environment(\.teamColors) var teamColors

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(pitcher.fullName)
                    .font(AppTypography.bodyFont)
                    .lineLimit(1)
                Text(pitcher.role.shortName)
                    .font(AppTypography.captionFont)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // Season stats
            Text(stats?.eraFormatted ?? "-.--")
                .font(AppTypography.statsFont)
                .foregroundColor(stats != nil ? .primary : .secondary)
                .frame(width: 45)

            Text(stats?.recordFormatted ?? "-")
                .font(AppTypography.statsFont)
                .foregroundColor(stats != nil ? .primary : .secondary)
                .frame(width: 45)

            Text(stats != nil ? "\(stats!.strikeouts)" : "-")
                .font(AppTypography.statsFont)
                .foregroundColor(stats != nil ? .primary : .secondary)
                .frame(width: 35)

            Text("\(pitcher.overall)")
                .font(AppTypography.statsFont)
                .foregroundColor(AppColors.ratingColor(for: pitcher.overall))
                .frame(width: 40)
        }
        .padding(.horizontal)
        .padding(.vertical, 6)
    }
}

#Preview {
    StatsView()
        .environmentObject(GameManager())
}
