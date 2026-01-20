import SwiftUI

struct StandingsView: View {
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.teamColors) var teamColors
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                DynamicBackground()

                ScrollView {
                    VStack(spacing: 16) {
                        // Conference standings
                        ForEach(Conference.allConferences, id: \.id) { conference in
                            ConferenceStandingsCard(conference: conference)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Standings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct ConferenceStandingsCard: View {
    let conference: Conference
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.teamColors) var teamColors

    var conferenceStandings: [TeamStanding] {
        let conferenceTeamIds = gameManager.allTeams
            .filter { $0.conference.id == conference.id }
            .map { $0.id }

        return gameManager.standings
            .filter { conferenceTeamIds.contains($0.teamId) }
            .sorted { standing1, standing2 in
                if standing1.conferenceWins != standing2.conferenceWins {
                    return standing1.conferenceWins > standing2.conferenceWins
                }
                return standing1.wins > standing2.wins
            }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(conference.name.uppercased())
                .font(AppTypography.captionBold)
                .foregroundColor(.secondary)

            // Header row
            HStack {
                Text("Team")
                    .font(AppTypography.captionBold)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text("Conf")
                    .font(AppTypography.captionBold)
                    .frame(width: 50)

                Text("Overall")
                    .font(AppTypography.captionBold)
                    .frame(width: 60)
            }
            .foregroundColor(.secondary)

            Divider()

            ForEach(Array(conferenceStandings.enumerated()), id: \.element.teamId) { index, standing in
                if let team = gameManager.getTeam(by: standing.teamId) {
                    StandingRow(
                        rank: index + 1,
                        team: team,
                        standing: standing,
                        isUserTeam: team.id == gameManager.userTeam?.id
                    )
                }
            }
        }
        .cardStyle()
    }
}

struct StandingRow: View {
    let rank: Int
    let team: Team
    let standing: TeamStanding
    let isUserTeam: Bool
    @Environment(\.teamColors) var teamColors

    var body: some View {
        HStack {
            Text("\(rank).")
                .font(AppTypography.captionFont)
                .foregroundColor(.secondary)
                .frame(width: 20)

            Text(team.abbreviation)
                .font(isUserTeam ? AppTypography.bodyBold : AppTypography.bodyFont)
                .foregroundColor(isUserTeam ? teamColors.primary : .primary)

            Text(team.name)
                .font(AppTypography.captionFont)
                .foregroundColor(.secondary)
                .lineLimit(1)

            Spacer()

            Text("\(standing.conferenceWins)-\(standing.conferenceLosses)")
                .font(AppTypography.statsFont)
                .frame(width: 50)

            Text("\(standing.wins)-\(standing.losses)")
                .font(AppTypography.statsFont)
                .frame(width: 60)
        }
        .padding(.vertical, 4)
        .background(isUserTeam ? teamColors.primary.opacity(0.1) : Color.clear)
        .cornerRadius(4)
    }
}

#Preview {
    StandingsView()
        .environmentObject(GameManager())
}
