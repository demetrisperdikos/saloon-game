import Foundation

// MARK: - Game event

enum GameEvent: String, Codable {
    case barFight = "Bar Fight!"
    case cardGame = "Card Game"
    case sheriff = "Sheriff Visit"
    case rush = "Rush Hour"
}

struct ActiveEvent {
    let type: GameEvent
    var timeLeft: Double
    var resolved: Bool = false
}

// MARK: - Game state (ObservableObject)

final class GameState: ObservableObject {
    @Published var state: SaloonState
    @Published var customers: [Customer] = []
    @Published var activeEvent: ActiveEvent? = nil
    @Published var message: String = ""

    private var timer: Timer?
    private var eventCooldown: Double = 15
    private var milestones: Set<Int> = []
    private var lastSpawn: Double = 0
    private var lastAchievement: String = ""

    init() {
        state = GameState.load()
        loadMeta()
        startTimer()
    }

    // MARK: - Timer loop

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.tick()
        }
        // Auto-save every 15 seconds so progress survives a force-quit.
        Timer.scheduledTimer(withTimeInterval: 15, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.save()
        }
    }

    private func tick() {
        // Spawn customers (paced by lastSpawn so the floor fills gradually)
        lastSpawn -= 0.5
        if lastSpawn <= 0 && customers.count < maxCustomers && Double.random(in: 0...1) < spawnChance {
            spawnCustomer()
            lastSpawn = Double.random(in: 2...6)
        }

        // Decay patience
        for i in customers.indices {
            if !customers[i].served {
                customers[i].patience -= 0.5
                // Staff mood drops when busy serving customers
                if Double.random(in: 0...1) < 0.15 {
                    if let cook = staff(with: .cook), customers[i].order.isFood {
                        state.staff[state.staff.firstIndex { $0.id == cook.id }!].mood = max(0.5, state.staff[state.staff.firstIndex { $0.id == cook.id }!].mood - 0.02)
                    } else if let bartender = staff(with: .bartender), !customers[i].order.isFood {
                        state.staff[state.staff.firstIndex { $0.id == bartender.id }!].mood = max(0.5, state.staff[state.staff.firstIndex { $0.id == bartender.id }!].mood - 0.02)
                    }
                }
            }
        }
        // Remove impatient customers (they storm out — reputation suffers)
        let leaving = customers.filter { $0.patience <= 0 && !$0.served }
        if !leaving.isEmpty {
            customers.removeAll { $0.patience <= 0 && !$0.served }
            state.totalLost += leaving.count
            state.customersLost += leaving.count
            state.reputation = max(1, state.reputation - 1)
            message = "\(leaving.count) customer\(leaving.count > 1 ? "s" : "") stormed out! Reputation dropped."
        }

        // Staff serve customers on their own (bartender for drinks, cook for food).
        // With no staff, the player taps customers to serve them.
        var servedThisTick = 0
        for i in customers.indices {
            guard !customers[i].served, customers[i].patience > 0 else { continue }
            let speed = serviceSpeed(for: customers[i].order.isFood)
            if speed > 0 && Double.random(in: 0...1) < speed {
                serveCustomer(id: customers[i].id)
                servedThisTick += 1
            }
        }
        if servedThisTick > 0 {
            message = "Staff served \(servedThisTick) customer\(servedThisTick > 1 ? "s" : "")!"
        }

        // Piano player keeps the room lively: a small chance of an extra tip jar
        if staff(with: .piano) != nil && Double.random(in: 0...1) < 0.05 {
            let tip = Double.random(in: 1...3)
            state.money += tip
            state.totalEarned += tip
            message = "A customer tossed \(Int(tip)) dollars in the tip jar!"
        }

        // Staff mood recovery: idle staff regain mood slowly
        for i in state.staff.indices {
            if state.staff[i].mood < 1.0 && Double.random(in: 0...1) < 0.1 {
                state.staff[i].mood = min(1.0, state.staff[i].mood + 0.01)
            }
        }

        // Event cooldown
        eventCooldown -= 0.5
        if eventCooldown <= 0 {
            fireRandomEvent()
            eventCooldown = Double.random(in: 12...25)
        }

        // Wages every 30 s
        wageTimer -= 0.5
        if wageTimer <= 0 {
            payWages()
            wageTimer = 30
        }

        // Event timer
        if var ev = activeEvent {
            ev.timeLeft -= 0.5
            if ev.timeLeft <= 0 {
                activeEvent = nil
            } else {
                activeEvent = ev
            }
        }

        objectWillChange.send()
    }

    // MARK: - Spawn

    private var maxCustomers: Int { 4 + state.guestRooms }
    private var spawnChance: Double { min(0.3 + Double(state.reputation) * 0.05, 0.6) }

    private func spawnCustomer() {
        let type: CustomerType
        switch state.reputation {
        case 1...2: type = .cowboy
        case 3...4: type = [.cowboy, .prospector].randomElement()!
        default: type = [CustomerType.cowboy, .prospector, .outlaw].randomElement()!
        }
        // Rush hour event: extra customers flood in
        if activeEvent?.type == .rush {
            let extraType: CustomerType = [.cowboy, .prospector, .outlaw].randomElement()!
            let extraOrder = MenuItem.all.filter { $0.unlockLevel <= state.reputation }.randomElement() ?? MenuItem.all[0]
            customers.append(Customer(type: extraType, order: extraOrder, patience: 8))
        }
        // Card game event: a customer plays cards and stays longer
        if activeEvent?.type == .cardGame {
            let cardPlayer = Customer(type: .cowboy, order: MenuItem.all.filter { $0.unlockLevel <= state.reputation }.randomElement() ?? MenuItem.all[0], patience: 15)
            customers.append(cardPlayer)
        }
        // Sheriff visit: a customer orders a whiskey and stays longer
        if activeEvent?.type == .sheriff {
            let sheriffCustomer = Customer(type: .outlaw, order: MenuItem.all.filter { $0.unlockLevel <= state.reputation }.randomElement() ?? MenuItem.all[0], patience: 12)
            customers.append(sheriffCustomer)
        }
        // Bar fight event: a customer storms in and demands a drink
        if activeEvent?.type == .barFight {
            let fighter = Customer(type: .outlaw, order: MenuItem.all.filter { $0.unlockLevel <= state.reputation }.randomElement() ?? MenuItem.all[0], patience: 6)
            customers.append(fighter)
        }
        // Guest rooms: a customer stays longer and pays more
        if state.guestRooms > 0 && Double.random(in: 0...1) < 0.1 {
            let guest = Customer(type: .prospector, order: MenuItem.all.filter { $0.unlockLevel <= state.reputation }.randomElement() ?? MenuItem.all[0], patience: 20)
            customers.append(guest)
        }
        // Card room: a customer plays cards and stays longer
        if state.hasCardRoom && Double.random(in: 0...1) < 0.08 {
            let cardPlayer = Customer(type: .cowboy, order: MenuItem.all.filter { $0.unlockLevel <= state.reputation }.randomElement() ?? MenuItem.all[0], patience: 18)
            customers.append(cardPlayer)
        }
        // Decor level: a customer tips extra
        if state.decorLevel > 0 && Double.random(in: 0...1) < 0.05 {
            let tipper = Customer(type: .prospector, order: MenuItem.all.filter { $0.unlockLevel <= state.reputation }.randomElement() ?? MenuItem.all[0], patience: 10)
            customers.append(tipper)
        }
        // Bar level: a customer orders a fancy drink
        if state.barLevel > 0 && Double.random(in: 0...1) < 0.06 {
            let drinker = Customer(type: .cowboy, order: MenuItem.all.filter { $0.unlockLevel <= state.reputation && $0.unlockLevel <= state.barLevel }.randomElement() ?? MenuItem.all[0], patience: 12)
            customers.append(drinker)
        }
        // Kitchen level: a customer orders a fancy dish
        if state.kitchenLevel > 0 && Double.random(in: 0...1) < 0.06 {
            let diner = Customer(type: .prospector, order: MenuItem.all.filter { $0.unlockLevel <= state.reputation && $0.unlockLevel <= state.kitchenLevel }.randomElement() ?? MenuItem.all[0], patience: 14)
            customers.append(diner)
        }
        // Reputation milestone: a famous customer visits
        if state.reputation >= 5 && Double.random(in: 0...1) < 0.04 {
            let famous = Customer(type: .outlaw, order: MenuItem.all.filter { $0.unlockLevel <= state.reputation }.randomElement() ?? MenuItem.all[0], patience: 16)
            customers.append(famous)
        }
        // Staff skill: a customer orders a special dish
        if let cook = staff(with: .cook), cook.skill >= 3 && Double.random(in: 0...1) < 0.05 {
            let special = Customer(type: .prospector, order: MenuItem.all.filter { $0.unlockLevel <= state.reputation && $0.unlockLevel <= state.kitchenLevel }.randomElement() ?? MenuItem.all[0], patience: 18)
            customers.append(special)
        }
        // Bartender skill: a customer orders a special drink
        if let bartender = staff(with: .bartender), bartender.skill >= 3 && Double.random(in: 0...1) < 0.05 {
            let special = Customer(type: .cowboy, order: MenuItem.all.filter { $0.unlockLevel <= state.reputation && $0.unlockLevel <= state.barLevel }.randomElement() ?? MenuItem.all[0], patience: 16)
            customers.append(special)
        }
        // Menu grows with reputation AND kitchen level (a better kitchen unlocks fancier dishes).
        var menu = MenuItem.all.filter { $0.unlockLevel <= state.reputation && $0.unlockLevel <= state.kitchenLevel }
        if menu.isEmpty { menu = MenuItem.all.filter { $0.unlockLevel <= state.reputation } }
        if menu.isEmpty { menu = MenuItem.all }
        let order = menu.randomElement() ?? MenuItem.all[0]
        // Outlaws tip poorly but stay longer; prospectors tip well.
        let patience = type.patience + pianoPatience() + decorPatienceBonus()
        customers.append(Customer(type: type, order: order, patience: patience))
        message = "\(type.rawValue) wants \(order.name)"
    }

    // MARK: - Serve

    /// Chance per tick that a staff member handles this order. 0 when the role is
    /// not hired, so the player must tap to serve.
    private func serviceSpeed(for food: Bool) -> Double {
        if food {
            guard let cook = staff(with: .cook) else { return 0 }
            return min(0.1 + Double(state.kitchenLevel) * 0.05 + cook.serviceSpeed, 0.6)
        } else {
            guard let bartender = staff(with: .bartender) else { return 0 }
            return min(0.1 + Double(state.barLevel) * 0.05 + bartender.serviceSpeed, 0.6)
        }
    }

    /// Decor bonus: higher decor level means customers are more patient.
    private func decorPatienceBonus() -> Double {
        return Double(state.decorLevel) * 2.0
    }

    func serveCustomer(id: UUID) {
        guard let idx = customers.firstIndex(where: { $0.id == id && !$0.served }) else { return }
        let c = customers[idx]
        // Staff speed bonus: a skilled bartender/cook serves faster (bigger tip)
        let staffBonus: Double = {
            if c.order.isFood { return staff(with: .cook)?.serviceSpeed ?? 0 }
            return staff(with: .bartender)?.serviceSpeed ?? 0
        }()
        let tip = c.order.price * 0.2 * c.type.tipMultiplier * (1 + pianoTip() + staffBonus)
        let earnedAmount = c.order.price + tip
        state.money += earnedAmount
        state.totalEarned += earnedAmount
        if state.money > state.bestMoney { state.bestMoney = state.money }
        state.totalServed += 1
        if c.order.isFood {
            state.foodServed += 1
        } else {
            state.drinksServed += 1
        }
        customers[idx].served = true
        // Remove served after a moment
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.customers.removeAll { $0.id == id }
            self?.objectWillChange.send()
        }
        // Reputation grows
        if state.totalServed % 10 == 0 {
            state.reputation = min(state.reputation + 1, 6)
            message = "Reputation up to \(state.reputation)!"
        }
        checkMoneyMilestones()
        // Achievement announcements (fires once per new achievement)
        let unlocked = unlockedAchievements(state)
        if let newest = unlocked.last, newest != lastAchievement {
            lastAchievement = newest
            message = "Achievement unlocked: \(newest)!"
        }
        save()
    }

    // MARK: - Staff helpers

    func staff(with role: StaffRole) -> StaffMember? {
        state.staff.first { $0.role == role }
    }

    func hire(role: StaffRole) {
        let cost = role.hireCost
        guard state.money >= cost else { message = "Not enough money!"; return }
        state.money -= cost
        state.staff.append(StaffMember(id: UUID().uuidString, role: role, skill: 1))
        message = "Hired \(role.rawValue)!"
        save()
    }

    func train(role: StaffRole) {
        guard let idx = state.staff.firstIndex(where: { $0.role == role }) else { return }
        let cost = Double(state.staff[idx].skill) * 15
        guard state.money >= cost else { message = "Not enough money!"; return }
        state.money -= cost
        state.staff[idx].skill = min(state.staff[idx].skill + 1, 5)
        message = "\(role.rawValue) trained to skill \(state.staff[idx].skill)!"
        save()
    }

    /// Piano player effects: patience bonus (seconds) and tip bonus (multiplier).
    private func pianoPatience() -> Double {
        staff(with: .piano)?.patienceBonus ?? 0
    }

    private func pianoTip() -> Double {
        staff(with: .piano)?.tipBonus ?? 0
    }

    // MARK: - Wages

    /// Staff wages are paid every 30 seconds of real time (one "day").
    private var wageTimer: Double = 30

    private func payWages() {
        state.day += 1
        let total = state.staff.reduce(0) { $0 + $1.role.wage }
        if total > 0 {
            state.money -= total
            // Staff gain a day of experience: skill slowly rises toward 5.
            for i in state.staff.indices {
                state.staff[i].daysWorked += 1
                if Double.random(in: 0...1) < 0.25 {
                    state.staff[i].skill = min(state.staff[i].skill + 1, 5)
                }
            }
            message = "Day \(state.day): paid wages $\(Int(total))"
        } else {
            message = "Day \(state.day) begins."
        }
        save()
    }

    // MARK: - Events

    private func fireRandomEvent() {
        var types: [GameEvent] = [.barFight, .sheriff, .rush]
        if state.hasCardRoom { types.append(.cardGame) }
        let type = types.randomElement()!
        activeEvent = ActiveEvent(type: type, timeLeft: 15)
        message = type.rawValue
    }

    func resolveEvent() {
        guard let ev = activeEvent else { return }
        switch ev.type {
        case .barFight:
            if staff(with: .bartender) != nil {
                state.money += 5
                state.fightsResolved += 1
                message = "Bartender broke up the fight! +$5"
            } else {
                state.reputation = max(1, state.reputation - 1)
                message = "Fight! No bartender — reputation dropped."
            }
        case .cardGame:
            if state.hasCardRoom {
                state.money += 10
                state.cardGamesPlayed += 1
                message = "Card game in the card room! +$10"
            } else {
                state.money += 4
                state.cardGamesPlayed += 1
                message = "Card game at the bar! +$4 (buy the card room for more)"
            }
        case .sheriff:
            state.sheriffVisits += 1
            let outlaws = customers.filter { $0.type == .outlaw }.count
            if outlaws == 0 {
                state.money += 3
                message = "Sheriff impressed! +$3"
            } else {
                state.money -= 8
                message = "Sheriff fined you $8 for outlaws!"
            }
        case .rush:
            state.rushHoursHandled += 1
            for _ in 0..<2 { if customers.count < maxCustomers + 2 { spawnCustomer() } }
            message = "Rush hour! Extra customers!"
        }
        activeEvent = nil
        save()
    }

    // MARK: - Shop actions

    func upgrade(kind: String) {
        switch kind {
        case "bar":
            guard state.barLevel < 5 else { message = "Bar is already maxed!"; return }
            let cost = Double(state.barLevel) * 25
            guard state.money >= cost else { message = "Not enough money!"; return }
            state.money -= cost; state.barLevel += 1
            message = "Bar upgraded to level \(state.barLevel)!"
        case "kitchen":
            guard state.kitchenLevel < 5 else { message = "Kitchen is already maxed!"; return }
            let cost = Double(state.kitchenLevel) * 30
            guard state.money >= cost else { message = "Not enough money!"; return }
            state.money -= cost; state.kitchenLevel += 1
            message = "Kitchen upgraded to level \(state.kitchenLevel)!"
        case "decor":
            guard state.decorLevel < 5 else { message = "Decor is already maxed!"; return }
            let cost = Double(state.decorLevel) * 20
            guard state.money >= cost else { message = "Not enough money!"; return }
            state.money -= cost; state.decorLevel += 1
            message = "Decor upgraded to level \(state.decorLevel)!"
        case "cardRoom":
            guard !state.hasCardRoom else { message = "Already have a card room!"; return }
            guard state.money >= 80 else { message = "Need $80!"; return }
            state.money -= 80; state.hasCardRoom = true
            message = "Card room built!"
        case "guestRoom":
            let cost = Double(state.guestRooms + 1) * 60
            guard state.money >= cost else { message = "Not enough money!"; return }
            state.money -= cost; state.guestRooms += 1
            message = "Guest room added (\(state.guestRooms))!"
        default:
            break
        }
        save()
    }

    // MARK: - Save / Load

    private static let saveKey = "saloon.save"
    private static let metaKey = "saloon.meta"

    /// Milestones and last achievement are runtime-only; persist them so they
    /// survive a relaunch (no duplicate announcements after restart).
    private func saveMeta() {
        let dict: [String: Any] = [
            "milestones": Array(milestones),
            "lastAchievement": lastAchievement,
        ]
        UserDefaults.standard.set(dict, forKey: GameState.metaKey)
    }

    private func loadMeta() {
        let defaults = UserDefaults.standard
        if let dict = defaults.dictionary(forKey: GameState.metaKey) as? [String: Any] {
            milestones = Set((dict["milestones"] as? [String] ?? []).compactMap { Int($0) })
            lastAchievement = dict["lastAchievement"] as? String ?? ""
        }
    }

    func save() {
        if let data = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(data, forKey: GameState.saveKey)
        }
        saveMeta()
        UserDefaults.standard.synchronize()
    }

    private static func load() -> SaloonState {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let s = try? JSONDecoder().decode(SaloonState.self, from: data) {
            return s
        }
        return SaloonState()
    }

    /// Money milestones: the saloon gets famous (fires once per milestone).
    private func checkMoneyMilestones() {
        let earned = Int(state.totalEarned)
        for m in [100, 500, 1000, 2500] where earned >= m && !milestones.contains(m) {
            milestones.insert(m)
            message = "The saloon is making a name for itself! ($\(m) earned)"
        }
    }
    
    func reset() {
        state = SaloonState()
        customers.removeAll()
        activeEvent = nil
        milestones.removeAll()
        lastAchievement = ""
        save()
        lastAchievement = ""
        message = "Saloon reset!"
        save()
    }
}