import SwiftUI

struct RecruitingView: View {
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.teamColors) var teamColors

    @State private var selectedFilter: RecruitFilter = .all
    @State private var selectedProspect: Prospect?
    @State private var sortBy: ProspectSort = .ranking

    enum RecruitFilter: String, CaseIterable {
        case all = "All"
        case fiveStars = "5-Star"
        case fourStars = "4-Star"
        case offered = "Offered"
    }

    enum ProspectSort: String, CaseIterable {
        case ranking = "Ranking"
        case overall = "Overall"
        case position = "Position"
    }

    var filteredProspects: [Prospect] {
        var prospects = gameManager.recruitingClass

        switch selectedFilter {
        case .all:
            break
        case .fiveStars:
            prospects = prospects.filter { $0.starRating == 5 }
        case .fourStars:
            prospects = prospects.filter { $0.starRating == 4 }
        case .offered:
            if let teamId = gameManager.userTeam?.id {
                prospects = prospects.filter { $0.offeredBy.contains(teamId) }
            }
        }

        switch sortBy {
        case .ranking:
            return prospects.sorted { ($0.nationalRank ?? 999) < ($1.nationalRank ?? 999) }
        case .overall:
            return prospects.sorted { $0.trueOverall > $1.trueOverall }
        case .position:
            return prospects.sorted { $0.position.rawValue < $1.position.rawValue }
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DynamicBackground()

                VStack(spacing: 0) {
                    // Recruiting points header
                    RecruitingPointsBar()

                    // Filter picker
                    Picker("Filter", selection: $selectedFilter) {
                        ForEach(RecruitFilter.allCases, id: \.self) { filter in
                            Text(filter.rawValue).tag(filter)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)

                    // Sort and count
                    HStack {
                        Picker("Sort", selection: $sortBy) {
                            ForEach(ProspectSort.allCases, id: \.self) { sort in
                                Text(sort.rawValue).tag(sort)
                            }
                        }
                        .pickerStyle(.menu)

                        Spacer()

                        Text("\(filteredProspects.count) prospects")
                            .font(AppTypography.captionFont)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)

                    // Prospect list
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(filteredProspects) { prospect in
                                ProspectCard(prospect: prospect)
                                    .onTapGesture {
                                        selectedProspect = prospect
                                    }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 20)
                    }
                }
            }
            .navigationTitle("Recruiting")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $selectedProspect) { prospect in
                ProspectDetailSheet(prospect: prospect)
                    .environmentObject(gameManager)
                    .environment(\.teamColors, teamColors)
            }
        }
    }
}

struct RecruitingPointsBar: View {
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.teamColors) var teamColors

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("RECRUITING POINTS")
                    .font(AppTypography.captionBold)
                    .foregroundColor(.secondary)

                Text("\(gameManager.recruitingPoints) / 100")
                    .font(AppTypography.statsLarge)
            }

            Spacer()

            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color(.systemGray5))
                        .frame(height: 8)
                        .cornerRadius(4)

                    Rectangle()
                        .fill(teamColors.primary)
                        .frame(width: geometry.size.width * CGFloat(gameManager.recruitingPoints) / 100, height: 8)
                        .cornerRadius(4)
                }
            }
            .frame(width: 100, height: 8)
        }
        .padding()
        .background(teamColors.cardBackground)
    }
}

struct ProspectCard: View {
    let prospect: Prospect
    @Environment(\.teamColors) var teamColors
    @EnvironmentObject var gameManager: GameManager

    var body: some View {
        HStack(spacing: 12) {
            // Star rating and position
            VStack(spacing: 4) {
                StarRatingView(rating: prospect.starRating)
                Text(prospect.position.shortName)
                    .font(AppTypography.positionLabel)
                    .foregroundColor(teamColors.primaryText)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(teamColors.primary)
                    .cornerRadius(4)
            }

            // Info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(prospect.fullName)
                        .font(AppTypography.playerName)

                    if let rank = prospect.nationalRank {
                        Text("#\(rank)")
                            .font(AppTypography.captionBold)
                            .foregroundColor(teamColors.secondary)
                    }

                    // Commitment badge
                    if let teamId = gameManager.userTeam?.id {
                        if prospect.committedTeamId == teamId {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundColor(.green)
                                .font(.system(size: 12))
                        } else if prospect.committedTeamId != nil {
                            Image(systemName: "xmark.seal.fill")
                                .foregroundColor(.red)
                                .font(.system(size: 12))
                        }
                    }
                }

                Text(prospect.highSchool)
                    .font(AppTypography.captionFont)
                    .foregroundColor(.secondary)

                // Interest indicator
                if let teamId = gameManager.userTeam?.id,
                   let interest = prospect.interestLevels[teamId] {
                    HStack(spacing: 4) {
                        Text("Interest:")
                            .font(AppTypography.captionFont)
                            .foregroundColor(.secondary)
                        Text("\(interest)%")
                            .font(AppTypography.captionBold)
                            .foregroundColor(interestColor(interest))
                    }
                } else {
                    Text(prospect.location)
                        .font(AppTypography.captionFont)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            // Scouted info
            VStack(alignment: .trailing, spacing: 4) {
                if let overall = prospect.scoutedOverall {
                    Text("\(overall)")
                        .font(AppTypography.statsLarge)
                        .foregroundColor(AppColors.ratingColor(for: overall))
                    Text("OVR")
                        .font(AppTypography.captionFont)
                        .foregroundColor(.secondary)
                } else {
                    Text("?")
                        .font(AppTypography.statsLarge)
                        .foregroundColor(.secondary)
                    Text("Scout")
                        .font(AppTypography.captionFont)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(cardBorderColor, lineWidth: 1)
        )
    }

    private var cardBorderColor: Color {
        if let teamId = gameManager.userTeam?.id {
            if prospect.committedTeamId == teamId {
                return .green
            } else if prospect.committedTeamId != nil {
                return .red.opacity(0.5)
            }
        }
        return teamColors.borderColor
    }

    private func interestColor(_ interest: Int) -> Color {
        if interest >= 70 { return AppColors.success }
        if interest >= 40 { return AppColors.warning }
        return AppColors.negative
    }
}

// MARK: - Prospect Detail Sheet
struct ProspectDetailSheet: View {
    let prospect: Prospect
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.dismiss) var dismiss
    @Environment(\.teamColors) var teamColors

    @State private var currentProspect: Prospect

    init(prospect: Prospect) {
        self.prospect = prospect
        self._currentProspect = State(initialValue: prospect)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DynamicBackground()

                ScrollView {
                    VStack(spacing: 20) {
                        // Header
                        prospectHeader

                        // Scouted Ratings
                        scoutedRatingsCard

                        // Actions
                        actionsCard

                        // Interest Level
                        interestCard
                    }
                    .padding()
                }
            }
            .navigationTitle("Prospect Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var prospectHeader: some View {
        VStack(spacing: 12) {
            StarRatingView(rating: currentProspect.starRating)

            Text(currentProspect.fullName)
                .font(AppTypography.headerLarge)

            HStack(spacing: 20) {
                VStack {
                    Text(currentProspect.position.shortName)
                        .font(AppTypography.bodyBold)
                        .foregroundColor(teamColors.primaryText)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(teamColors.primary)
                        .cornerRadius(6)
                    Text("Position")
                        .font(AppTypography.captionFont)
                        .foregroundColor(.secondary)
                }

                if let rank = currentProspect.nationalRank {
                    VStack {
                        Text("#\(rank)")
                            .font(AppTypography.scoreboardFont)
                        Text("National Rank")
                            .font(AppTypography.captionFont)
                            .foregroundColor(.secondary)
                    }
                }
            }

            Text("\(currentProspect.highSchool) • \(currentProspect.location)")
                .font(AppTypography.bodyFont)
                .foregroundColor(.secondary)
        }
        .padding()
        .cardStyle()
    }

    private var scoutedRatingsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("SCOUTED RATINGS")
                .font(AppTypography.captionBold)
                .foregroundColor(.secondary)

            if let overall = currentProspect.scoutedOverall {
                HStack {
                    Text("Overall")
                        .font(AppTypography.bodyFont)
                    Spacer()
                    Text("\(overall)")
                        .font(AppTypography.statsLarge)
                        .foregroundColor(AppColors.ratingColor(for: overall))
                }

                if let potential = currentProspect.scoutedPotential {
                    HStack {
                        Text("Potential")
                            .font(AppTypography.bodyFont)
                        Spacer()
                        Text("\(potential)")
                            .font(AppTypography.statsLarge)
                            .foregroundColor(AppColors.ratingColor(for: potential))
                    }
                }

                ForEach(Array(currentProspect.scoutedRatings.keys.sorted()), id: \.self) { key in
                    if let value = currentProspect.scoutedRatings[key] {
                        HStack {
                            Text(key.capitalized)
                                .font(AppTypography.bodyFont)
                            Spacer()
                            Text("\(value)")
                                .font(AppTypography.statsFont)
                                .foregroundColor(AppColors.ratingColor(for: value))
                        }
                    }
                }
            } else {
                Text("Scout this prospect to reveal ratings")
                    .font(AppTypography.bodyFont)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            }
        }
        .cardStyle()
    }

    private var actionsCard: some View {
        VStack(spacing: 12) {
            Text("RECRUITING ACTIONS")
                .font(AppTypography.captionBold)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 12) {
                Button {
                    if let updated = gameManager.scoutProspect(currentProspect) {
                        currentProspect = updated
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "eye.fill")
                        Text("Scout")
                            .font(AppTypography.captionBold)
                        Text("10 pts")
                            .font(AppTypography.captionFont)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                }
                .disabled(gameManager.recruitingPoints < 10)

                Button {
                    _ = gameManager.contactProspect(currentProspect)
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "phone.fill")
                        Text("Contact")
                            .font(AppTypography.captionBold)
                        Text("5 pts")
                            .font(AppTypography.captionFont)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                }
                .disabled(gameManager.recruitingPoints < 5)

                Button {
                    _ = gameManager.offerScholarship(to: currentProspect)
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "doc.text.fill")
                        Text("Offer")
                            .font(AppTypography.captionBold)
                        Text("Free")
                            .font(AppTypography.captionFont)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(teamColors.primary.opacity(0.2))
                    .cornerRadius(8)
                }
            }
            .buttonStyle(.plain)
        }
        .cardStyle()
    }

    private var interestCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("INTEREST & COMMITMENT")
                .font(AppTypography.captionBold)
                .foregroundColor(.secondary)

            if let teamId = gameManager.userTeam?.id,
               let interest = currentProspect.interestLevels[teamId] {
                // Interest level
                HStack {
                    Text("Interest in your program")
                        .font(AppTypography.bodyFont)
                    Spacer()
                    Text("\(interest)%")
                        .font(AppTypography.statsLarge)
                        .foregroundColor(interestColor(interest))
                }

                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(Color(.systemGray5))
                            .frame(height: 8)
                            .cornerRadius(4)

                        Rectangle()
                            .fill(interestColor(interest))
                            .frame(width: geometry.size.width * CGFloat(interest) / 100, height: 8)
                            .cornerRadius(4)
                    }
                }
                .frame(height: 8)

                Divider()
                    .padding(.vertical, 4)

                // Commitment status and likelihood
                if let committedId = currentProspect.committedTeamId {
                    if committedId == teamId {
                        HStack {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundColor(.green)
                            Text("COMMITTED TO YOUR PROGRAM!")
                                .font(AppTypography.bodyBold)
                                .foregroundColor(.green)
                        }
                    } else {
                        HStack {
                            Image(systemName: "xmark.seal.fill")
                                .foregroundColor(.red)
                            Text("Committed elsewhere")
                                .font(AppTypography.bodyFont)
                                .foregroundColor(.red)
                        }
                    }
                } else if currentProspect.offeredBy.contains(teamId) {
                    // Show commitment likelihood
                    let commitChance = calculateCommitmentChance(interest: interest)
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("Weekly Commitment Chance")
                                .font(AppTypography.bodyFont)
                            Spacer()
                            Text(commitChance > 0 ? "\(Int(commitChance * 100))%" : "0%")
                                .font(AppTypography.statsLarge)
                                .foregroundColor(commitChance > 0 ? .green : .secondary)
                        }

                        if interest < 70 {
                            Text("💡 Need 70%+ interest for commitment chance")
                                .font(AppTypography.captionFont)
                                .foregroundColor(.orange)
                        } else {
                            Text("✓ Prospect may commit any week!")
                                .font(AppTypography.captionFont)
                                .foregroundColor(.green)
                        }
                    }
                } else {
                    HStack {
                        Image(systemName: "doc.badge.plus")
                            .foregroundColor(.secondary)
                        Text("Offer scholarship to enable commitment")
                            .font(AppTypography.bodyFont)
                            .foregroundColor(.secondary)
                    }
                }
            } else {
                Text("Contact this prospect to gauge interest")
                    .font(AppTypography.bodyFont)
                    .foregroundColor(.secondary)
            }
        }
        .cardStyle()
    }

    private func calculateCommitmentChance(interest: Int) -> Double {
        guard interest >= 70 else { return 0 }
        return Double(interest - 60) / 100.0 * 0.15 // Max 15% per week at 100% interest
    }

    private func interestColor(_ interest: Int) -> Color {
        if interest >= 70 { return AppColors.success }
        if interest >= 40 { return AppColors.warning }
        return AppColors.negative
    }
}

#Preview {
    RecruitingView()
        .environmentObject(GameManager())
}
