import Foundation

struct Season: Identifiable, Codable {
    let id: UUID
    var year: Int
    var currentDate: Date
    var phase: SeasonPhase
    var userTeamId: UUID
    var weeklyRecruitingPoints: Int
    var remainingRecruitingPoints: Int

    init(
        id: UUID = UUID(),
        year: Int,
        currentDate: Date = Date(),
        phase: SeasonPhase = .preseason,
        userTeamId: UUID,
        weeklyRecruitingPoints: Int = 100,
        remainingRecruitingPoints: Int = 100
    ) {
        self.id = id
        self.year = year
        self.currentDate = currentDate
        self.phase = phase
        self.userTeamId = userTeamId
        self.weeklyRecruitingPoints = weeklyRecruitingPoints
        self.remainingRecruitingPoints = remainingRecruitingPoints
    }
}

// MARK: - Sample Data
extension Season {
    static let sample = Season(
        year: 2026,
        userTeamId: UUID()
    )
}
