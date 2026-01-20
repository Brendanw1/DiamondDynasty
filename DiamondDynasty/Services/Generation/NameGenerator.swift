import Foundation

class NameGenerator {

    static let firstNames: [(name: String, weight: Int)] = [
        // Very common
        ("James", 100), ("John", 95), ("Michael", 95), ("David", 90), ("Chris", 90),
        ("Matt", 85), ("Josh", 85), ("Tyler", 80), ("Ryan", 80), ("Brandon", 80),
        ("Justin", 75), ("Andrew", 75), ("Daniel", 75), ("Anthony", 75), ("Nick", 70),
        ("Jake", 70), ("Kyle", 70), ("Kevin", 70), ("Brian", 65), ("Eric", 65),
        ("Jason", 65), ("Adam", 60), ("Aaron", 60), ("Zach", 60), ("Sean", 55),
        ("Alex", 55), ("Austin", 55), ("Dylan", 55), ("Cole", 55), ("Cody", 50),
        ("Hunter", 50), ("Tanner", 50), ("Trevor", 50), ("Derek", 50), ("Garrett", 45),
        ("Marcus", 45), ("Jordan", 45), ("Cameron", 45), ("Connor", 40), ("Ethan", 40),
        ("Noah", 40), ("Mason", 40), ("Logan", 40), ("Lucas", 40), ("Jackson", 35),
        ("Aiden", 35), ("Caleb", 35), ("Nathan", 35), ("Owen", 35), ("Carter", 35),
        // Hispanic names
        ("Carlos", 50), ("Luis", 50), ("Miguel", 45), ("Jose", 45), ("Juan", 40),
        ("Roberto", 35), ("Rafael", 30), ("Diego", 30), ("Alejandro", 25), ("Fernando", 25),
        // Additional diversity
        ("Darius", 25), ("Jamal", 25), ("DeShawn", 20), ("Tyrone", 20), ("Malik", 20),
        ("Terrell", 20), ("Isaiah", 30), ("Elijah", 30), ("Jayden", 25), ("Bryce", 25)
    ]

    static let lastNames: [(name: String, weight: Int)] = [
        // Common American surnames
        ("Smith", 100), ("Johnson", 95), ("Williams", 90), ("Brown", 85), ("Jones", 85),
        ("Garcia", 80), ("Miller", 80), ("Davis", 75), ("Rodriguez", 75), ("Martinez", 70),
        ("Anderson", 65), ("Taylor", 65), ("Thomas", 60), ("Moore", 60), ("Jackson", 55),
        ("Martin", 55), ("Lee", 55), ("Thompson", 50), ("White", 50), ("Harris", 50),
        ("Clark", 45), ("Lewis", 45), ("Robinson", 45), ("Walker", 45), ("Hall", 40),
        ("Allen", 40), ("Young", 40), ("King", 40), ("Wright", 35), ("Scott", 35),
        ("Green", 35), ("Baker", 35), ("Adams", 30), ("Nelson", 30), ("Hill", 30),
        ("Campbell", 30), ("Mitchell", 30), ("Roberts", 30), ("Carter", 30), ("Phillips", 25),
        ("Evans", 25), ("Turner", 25), ("Torres", 25), ("Parker", 25), ("Collins", 25),
        ("Edwards", 25), ("Stewart", 25), ("Flores", 25), ("Morris", 25), ("Murphy", 25),
        // Hispanic surnames
        ("Gonzalez", 50), ("Hernandez", 50), ("Lopez", 45), ("Perez", 45), ("Sanchez", 40),
        ("Ramirez", 40), ("Torres", 35), ("Flores", 35), ("Rivera", 35), ("Gomez", 30),
        ("Diaz", 30), ("Reyes", 30), ("Morales", 25), ("Cruz", 25), ("Ortiz", 25),
        // Additional diversity
        ("Washington", 25), ("Jefferson", 20), ("Franklin", 20), ("Hayes", 20), ("Powell", 20)
    ]

    static func randomFirstName() -> String {
        weightedRandomSelect(firstNames)
    }

    static func randomLastName() -> String {
        weightedRandomSelect(lastNames)
    }

    static func randomFullName() -> (first: String, last: String) {
        (randomFirstName(), randomLastName())
    }

    private static func weightedRandomSelect(_ items: [(name: String, weight: Int)]) -> String {
        let totalWeight = items.reduce(0) { $0 + $1.weight }
        var random = Int.random(in: 0..<totalWeight)

        for (name, weight) in items {
            random -= weight
            if random < 0 {
                return name
            }
        }

        return items.last!.name
    }
}
