import Foundation

// MARK: - Position
enum Position: String, Codable, CaseIterable, Identifiable {
    case C = "C"
    case firstBase = "1B"
    case secondBase = "2B"
    case thirdBase = "3B"
    case SS = "SS"
    case LF = "LF"
    case CF = "CF"
    case RF = "RF"
    case DH = "DH"
    case P = "P"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .C: return "Catcher"
        case .firstBase: return "First Base"
        case .secondBase: return "Second Base"
        case .thirdBase: return "Third Base"
        case .SS: return "Shortstop"
        case .LF: return "Left Field"
        case .CF: return "Center Field"
        case .RF: return "Right Field"
        case .DH: return "Designated Hitter"
        case .P: return "Pitcher"
        }
    }

    var shortName: String { rawValue }

    var isInfield: Bool {
        [.C, .firstBase, .secondBase, .thirdBase, .SS].contains(self)
    }

    var isOutfield: Bool {
        [.LF, .CF, .RF].contains(self)
    }

    var sortOrder: Int {
        switch self {
        case .P: return 0
        case .C: return 1
        case .firstBase: return 2
        case .secondBase: return 3
        case .thirdBase: return 4
        case .SS: return 5
        case .LF: return 6
        case .CF: return 7
        case .RF: return 8
        case .DH: return 9
        }
    }
}

// MARK: - Pitcher Role
enum PitcherRole: String, Codable, CaseIterable, Identifiable {
    case SP = "SP"
    case RP = "RP"
    case CL = "CL"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .SP: return "Starting Pitcher"
        case .RP: return "Relief Pitcher"
        case .CL: return "Closer"
        }
    }

    var shortName: String { rawValue }

    // Aliases for compatibility
    static var starter: PitcherRole { .SP }
    static var reliever: PitcherRole { .RP }
    static var closer: PitcherRole { .CL }
}

// MARK: - Year
enum Year: String, Codable, CaseIterable, Identifiable {
    case FR = "FR"
    case SO = "SO"
    case JR = "JR"
    case SR = "SR"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .FR: return "Freshman"
        case .SO: return "Sophomore"
        case .JR: return "Junior"
        case .SR: return "Senior"
        }
    }

    var shortName: String { rawValue }

    var yearsRemaining: Int {
        switch self {
        case .FR: return 4
        case .SO: return 3
        case .JR: return 2
        case .SR: return 1
        }
    }

    var next: Year? {
        switch self {
        case .FR: return .SO
        case .SO: return .JR
        case .JR: return .SR
        case .SR: return nil
        }
    }
}

// MARK: - Hand
enum Hand: String, Codable, CaseIterable {
    case L = "L"
    case R = "R"
    case S = "S"  // Switch (batting only)

    var displayName: String {
        switch self {
        case .L: return "Left"
        case .R: return "Right"
        case .S: return "Switch"
        }
    }
}

// MARK: - Arm Slot
enum ArmSlot: String, Codable, CaseIterable {
    case overTheTop
    case threeQuarters
    case sidearm
    case submarine

    var displayName: String {
        switch self {
        case .overTheTop: return "Over the Top"
        case .threeQuarters: return "Three-Quarters"
        case .sidearm: return "Sidearm"
        case .submarine: return "Submarine"
        }
    }
}

// MARK: - Season Phase
enum SeasonPhase: String, Codable, CaseIterable {
    case preseason = "Preseason"
    case regularSeason = "Regular Season"
    case conferenceTournament = "Conference Tournament"
    case regionals = "NCAA Regionals"
    case superRegionals = "Super Regionals"
    case collegeWorldSeries = "College World Series"
    case offseason = "Offseason"

    var displayName: String { rawValue }
}

// MARK: - Draft Class Quality
enum DraftClassQuality: String, Codable, CaseIterable, Identifiable {
    case weak = "Weak"
    case belowAverage = "Below Average"
    case average = "Average"
    case aboveAverage = "Above Average"
    case strong = "Strong"
    case historic = "Historic"

    var id: String { rawValue }

    var fiveStarCount: ClosedRange<Int> {
        switch self {
        case .weak: return 15...25
        case .belowAverage: return 25...35
        case .average: return 35...50
        case .aboveAverage: return 50...65
        case .strong: return 65...85
        case .historic: return 85...110
        }
    }

    var overallBonus: Int {
        switch self {
        case .weak: return -5
        case .belowAverage: return -2
        case .average: return 0
        case .aboveAverage: return 2
        case .strong: return 5
        case .historic: return 8
        }
    }

    var potentialBonus: Int {
        switch self {
        case .weak: return -8
        case .belowAverage: return -4
        case .average: return 0
        case .aboveAverage: return 4
        case .strong: return 8
        case .historic: return 12
        }
    }
}

// MARK: - At Bat Result
enum AtBatResult: Equatable {
    case strikeout
    case walk
    case hitByPitch
    case single
    case double
    case triple
    case homeRun
    case groundOut
    case flyOut
    case lineOut
    case doublePlay
    case sacrifice
    case fieldersChoice
    case error

    var isHit: Bool {
        switch self {
        case .single, .double, .triple, .homeRun:
            return true
        default:
            return false
        }
    }

    var isOut: Bool {
        switch self {
        case .strikeout, .groundOut, .flyOut, .lineOut, .doublePlay, .sacrifice, .fieldersChoice:
            return true
        default:
            return false
        }
    }

    var isOnBase: Bool {
        switch self {
        case .single, .double, .triple, .homeRun, .walk, .hitByPitch, .error:
            return true
        default:
            return false
        }
    }

    var basesAdvanced: Int {
        switch self {
        case .single, .walk, .hitByPitch, .error, .fieldersChoice: return 1
        case .double: return 2
        case .triple: return 3
        case .homeRun: return 4
        default: return 0
        }
    }

    var description: String {
        switch self {
        case .strikeout: return "Strikeout"
        case .walk: return "Walk"
        case .hitByPitch: return "Hit by Pitch"
        case .single: return "Single"
        case .double: return "Double"
        case .triple: return "Triple"
        case .homeRun: return "Home Run"
        case .groundOut: return "Ground Out"
        case .flyOut: return "Fly Out"
        case .lineOut: return "Line Out"
        case .doublePlay: return "Double Play"
        case .sacrifice: return "Sacrifice"
        case .fieldersChoice: return "Fielder's Choice"
        case .error: return "Error"
        }
    }
}

// MARK: - Recruiting Action
enum RecruitingAction: String, CaseIterable {
    case scout = "Scout"
    case contact = "Contact"
    case homeVisit = "Home Visit"
    case campusVisit = "Campus Visit"
    case offer = "Offer Scholarship"

    var pointCost: Int {
        switch self {
        case .scout: return 5
        case .contact: return 10
        case .homeVisit: return 25
        case .campusVisit: return 30
        case .offer: return 0
        }
    }

    var interestBoost: Int {
        switch self {
        case .scout: return 0
        case .contact: return 5
        case .homeVisit: return 15
        case .campusVisit: return 20
        case .offer: return 25
        }
    }
}


