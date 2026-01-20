import Foundation

struct Conference: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var abbreviation: String

    init(
        id: UUID = UUID(),
        name: String,
        abbreviation: String
    ) {
        self.id = id
        self.name = name
        self.abbreviation = abbreviation
    }
}

// MARK: - Sample Conferences
extension Conference {
    static let sec = Conference(name: "Southeastern Conference", abbreviation: "SEC")
    static let acc = Conference(name: "Atlantic Coast Conference", abbreviation: "ACC")
    static let big12 = Conference(name: "Big 12 Conference", abbreviation: "Big 12")
    static let pac12 = Conference(name: "Pac-12 Conference", abbreviation: "Pac-12")
    static let bigTen = Conference(name: "Big Ten Conference", abbreviation: "Big Ten")

    static let allConferences: [Conference] = [.sec, .acc, .big12, .pac12, .bigTen]
}
