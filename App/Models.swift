import Foundation

// MARK: - Customer types

enum CustomerType: String, Codable, CaseIterable {
    case cowboy = "Cowboy"
    case prospector = "Prospector"
    case outlaw = "Outlaw"

    var tipMultiplier: Double {
        switch self {
        case .cowboy: return 1.0
        case .prospector: return 1.3
        case .outlaw: return 0.8
        }
    }

    var patience: Double {
        switch self {
        case .cowboy: return 20
        case .prospector: return 30
        case .outlaw: return 12
        }
    }
}

// MARK: - Menu items

struct MenuItem: Identifiable, Codable {
    let id: String
    let name: String
    let isFood: Bool
    let price: Double
    let unlockLevel: Int   // reputation level needed

    static let all: [MenuItem] = [
        MenuItem(id: "whiskey",   name: "Whiskey",        isFood: false, price: 3,  unlockLevel: 1),
        MenuItem(id: "beer",      name: "Beer",           isFood: false, price: 2,  unlockLevel: 1),
        MenuItem(id: "coffee",    name: "Coffee",         isFood: false, price: 1,  unlockLevel: 1),
        MenuItem(id: "stew",      name: "Bean Stew",      isFood: true,  price: 4,  unlockLevel: 2),
        MenuItem(id: "pie",       name: "Dust Bowl Pie",  isFood: true,  price: 5,  unlockLevel: 3),
        MenuItem(id: "brandy",    name: "Brandy",         isFood: false, price: 6,  unlockLevel: 4),
        MenuItem(id: "roast",     name: "Trail Roast",    isFood: true,  price: 8,  unlockLevel: 5),
        MenuItem(id: "champagne", name: "Fine Champagne", isFood: false, price: 12, unlockLevel: 6),
    ]
}

// MARK: - Staff

enum StaffRole: String, Codable, CaseIterable {
    case bartender = "Bartender"
    case cook = "Cook"
    case piano = "Piano Player"

    var hireCost: Double {
        switch self {
        case .bartender: return 30
        case .cook: return 50
        case .piano: return 40
        }
    }

    var wage: Double {
        switch self {
        case .bartender: return 4
        case .cook: return 6
        case .piano: return 3
        }
    }

    var description: String {
        switch self {
        case .bartender: return "Speeds up drink service"
        case .cook: return "Speeds up food & unlocks recipes"
        case .piano: return "Raises patience and tips"
        }
    }
}

struct StaffMember: Identifiable, Codable {
    let id: String
    var role: StaffRole
    var skill: Int   // 1...5
    var daysWorked: Int = 0
    var mood: Double = 1.0   // 0.5...1.2, drops when overworked

    /// Effective speed: skill and mood both matter.
    var serviceSpeed: Double {
        return Double(skill) * 0.05 * mood
    }

    /// Piano player: patience bonus in seconds (skill 1 = +5 ... skill 5 = +25).
    var patienceBonus: Double {
        return Double(skill) * 5 * mood
    }

    /// Piano player: tip multiplier bonus (skill 1 = +10% ... skill 5 = +50%).
    var tipBonus: Double {
        return Double(skill) * 0.1 * mood
    }
}

// MARK: - Customer instance

struct Customer: Identifiable {
    let id = UUID()
    let type: CustomerType
    var order: MenuItem
    var patience: Double
    var maxPatience: Double
    var served: Bool = false

    init(type: CustomerType, order: MenuItem, patience: Double) {
        self.type = type
        self.order = order
        self.patience = patience
        self.maxPatience = patience
    }
}

// MARK: - Saloon state (saved)

struct SaloonState: Codable {
    var money: Double = 20
    var reputation: Int = 1
    var staff: [StaffMember] = []
    var barLevel: Int = 1
    var kitchenLevel: Int = 1
    var decorLevel: Int = 1
    var hasCardRoom: Bool = false
    var guestRooms: Int = 0
    var totalServed: Int = 0
    var totalEarned: Double = 0
    var totalLost: Int = 0
    var day: Int = 1
    var bestMoney: Double = 20   // richest the saloon has ever been
    
    // Achievement tracking
    var drinksServed: Int = 0
    var foodServed: Int = 0
    var fightsResolved: Int = 0
    var cardGamesPlayed: Int = 0
    var sheriffVisits: Int = 0
    var rushHoursHandled: Int = 0
    var customersLost: Int = 0
}

/// Achievement titles unlocked by the current stats.
func unlockedAchievements(_ s: SaloonState) -> [String] {
    var titles: [String] = []
    if s.drinksServed >= 1 { titles.append("First Drink") }
    if s.drinksServed >= 10 { titles.append("10 Drinks") }
    if s.drinksServed >= 50 { titles.append("50 Drinks") }
    if s.foodServed >= 1 { titles.append("First Food") }
    if s.foodServed >= 10 { titles.append("10 Foods") }
    if s.foodServed >= 50 { titles.append("50 Foods") }
    if s.fightsResolved >= 1 { titles.append("First Fight") }
    if s.fightsResolved >= 10 { titles.append("10 Fights") }
    if s.cardGamesPlayed >= 1 { titles.append("First Card Game") }
    if s.cardGamesPlayed >= 10 { titles.append("10 Card Games") }
    if s.sheriffVisits >= 1 { titles.append("First Sheriff") }
    if s.sheriffVisits >= 10 { titles.append("10 Sheriffs") }
    if s.rushHoursHandled >= 1 { titles.append("First Rush") }
    if s.rushHoursHandled >= 10 { titles.append("10 Rushes") }
    if s.totalServed >= 100 { titles.append("100 Customers Served") }
    if s.totalEarned >= 1000 { titles.append("$1000 Earned") }
    if s.day >= 30 { titles.append("30 Days of Business") }
    if s.totalEarned >= 2500 { titles.append("$2500 Earned") }
    if s.totalServed >= 500 { titles.append("500 Customers Served") }
    if s.reputation >= 6 { titles.append("Reputation 6") }
    return titles
}

/// Every achievement title with its unlocked state, so the UI can show locked ones too.
func allAchievements(_ s: SaloonState) -> [(String, Bool)] {
    let unlocked = Set(unlockedAchievements(s))
    let all: [String] = [
        "First Drink", "10 Drinks", "50 Drinks",
        "First Food", "10 Foods", "50 Foods",
        "First Fight", "10 Fights",
        "First Card Game", "10 Card Games",
        "First Sheriff", "10 Sheriffs",
        "First Rush", "10 Rushes",
        "100 Customers Served", "500 Customers Served",
        "$1000 Earned", "$2500 Earned",
        "30 Days of Business", "Reputation 6",
    ]
    return all.map { ($0, unlocked.contains($0)) }
}

/// The next achievement the player is working toward, or nil if all are done.
func nextAchievementStep(_ s: SaloonState) -> String? {
    let steps: [(String, Bool)] = [
        ("Serve 10 customers", s.totalServed >= 10),
        ("Earn $500", s.totalEarned >= 500),
        ("Resolve 3 fights", s.fightsResolved >= 3),
        ("Play 5 card games", s.cardGamesPlayed >= 5),
        ("Serve 100 customers", s.totalServed >= 100),
        ("Earn $1000", s.totalEarned >= 1000),
        ("Survive 30 days", s.day >= 30),
        ("Earn $2500", s.totalEarned >= 2500),
        ("Serve 500 customers", s.totalServed >= 500),
        ("Reach reputation 6", s.reputation >= 6),
    ]
    return steps.first(where: { !$0.1 })?.0
}