import Foundation

struct Constants {
    // MARK: - Game Rules
    static let inningsPerGame = 9
    static let outsPerInning = 3
    static let ballsPerWalk = 4
    static let strikesPerOut = 3

    // MARK: - Roster Limits
    static let maxRosterSize = 35
    static let maxScholarships = 11.7 // NCAA baseball scholarship limit
    static let startingLineupSize = 9
    static let pitchingStaffSize = 15

    // MARK: - Season Structure
    static let regularSeasonGames = 56
    static let conferenceGames = 24
    static let nonConferenceGames = 32

    // MARK: - Recruiting
    static let weeklyRecruitingPoints = 100
    static let maxProspectsPerClass = 15
    static let signingPeriodWeeks = 12

    // MARK: - Ratings
    static let minRating = 25
    static let maxRating = 99
    static let averageRating = 50

    // MARK: - Simulation
    static let baseStrikeoutRate = 0.22
    static let baseWalkRate = 0.09
    static let baseBABIP = 0.340
    static let baseHomeRunRate = 0.03

    // MARK: - Development
    static let maxDevelopmentPerYear = 15
    static let freshmanDevelopmentBonus = 1.3
    static let sophomoreDevelopmentBonus = 1.15
    static let juniorDevelopmentBonus = 1.0
    static let seniorDevelopmentBonus = 0.85

    // MARK: - Animation
    static let defaultAnimationDuration = 0.3
    static let quickAnimationDuration = 0.15

    // MARK: - UI
    static let cornerRadius: CGFloat = 12
    static let smallCornerRadius: CGFloat = 8
    static let cardPadding: CGFloat = 16
    static let screenPadding: CGFloat = 20
}
