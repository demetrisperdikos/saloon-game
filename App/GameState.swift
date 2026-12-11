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
    private var wageTimer: Double = 30
    private var milestones: Set<Int> = []
    private var dayTimer: Double = 30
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

        // Day/reputation tick: a saloon day passes every 30 s.
        dayTimer -= 0.5
        if dayTimer <= 0 {
            state.day += 1
            if customers.count >= maxCustomers - 1 && Double.random(in: 0...1) < 0.5 {
                state.reputation = min(10, state.reputation + 1)
                message = "A busy day! Reputation rose to \(state.reputation)."
            }
            dayTimer = 30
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
        // Menu grows with reputation AND kitchen level (a better kitchen unlocks fancier dishes).
        var menu = MenuItem.all.filter { $0.unlockLevel <= state.reputation && $0.unlockLevel <= state.kitchenLevel }
        if menu.isEmpty { menu = MenuItem.all.filter { $0.unlockLevel <= state.reputation } }
        if menu.isEmpty { menu = MenuItem.all }
        let order = menu.randomElement() ?? MenuItem.all[0]
        // Outlaws tip poorly but stay longer; prospectors tip well.
        let patience = type.patience + (staff(with: .piano) != nil ? 3.0 : 0.0) + decorPatienceBonus()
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
        let tip = c.order.price * 0.2 * c.type.tipMultiplier * (1 + (staff(with: .piano) != nil ? 0.15 : 0.0) + staffBonus)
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
        checkMoneyMilestones()
        checkAchievements()
    }

    // MARK: - Staff

    func staff(with role: StaffRole) -> StaffMember? {
        state.staff.first { $0.role == role }
    }

    func hire(role: StaffRole) {
        guard state.money >= role.hireCost else { return }
        state.money -= role.hireCost
        state.staff.append(StaffMember(id: UUID(), role: role, skill: 1, daysWorked: 0, mood: 1.0))
        message = "Hired a \(role.rawValue)!"
        save()
    }

    func train(role: StaffRole) {
        guard let member = staff(with: role) else { return }
        let cost = Int(Double(member.skill) * 15)
        guard member.skill < 5, state.money >= Double(cost) else { return }
        state.money -= Double(cost)
        state.staff[state.staff.firstIndex { $0.id == member.id }!].skill += 1
        message = "\(role.rawValue) trained to skill \(member.skill + 1)!"
        save()
    }

    private func payWages() {
        let total = state.staff.reduce(0) { $0 + $1.role.wage }
        if total > 0 {
            state.money -= total
            message = "Paid \(Int(total)) dollars in wages."
            for i in state.staff.indices {
                state.staff[i].daysWorked += 1
            }
        }
        // A saloon day passes: reputation slowly grows with a full house.
        state.day += 1
        if customers.count >= maxCustomers - 1 && Double.random(in: 0...1) < 0.5 {
            state.reputation = min(10, state.reputation + 1)
            message = "A busy day! Reputation rose to \(state.reputation)."
        }
    }

    // MARK: - Upgrades

    func upgrade(kind: String) {
        switch kind {
        case "bar":
            guard state.barLevel < 5 else { return }
            let cost = Double(state.barLevel) * 25
            guard state.money >= cost else { return }
            state.money -= cost
            state.barLevel += 1
            message = "Bar upgraded to level \(state.barLevel)!"
        case "kitchen":
            guard state.kitchenLevel < 5 else { return }
            let cost = Double(state.kitchenLevel) * 30
            guard state.money >= cost else { return }
            state.money -= cost
            state.kitchenLevel += 1
            message = "Kitchen upgraded to level \(state.kitchenLevel)!"
        case "decor":
            guard state.decorLevel < 5 else { return }
            let cost = Double(state.decorLevel) * 20
            guard state.money >= cost else { return }
            state.money -= cost
            state.decorLevel += 1
            message = "Decor upgraded to level \(state.decorLevel)!"
        case "cardRoom":
            guard !state.hasCardRoom else { return }
            guard state.money >= 80 else { return }
            state.money -= 80
            state.hasCardRoom = true
            message = "Card room built!"
        case "guestRoom":
            let cost = Double(state.guestRooms + 1) * 60
            guard state.money >= cost else { return }
            state.money -= cost
            state.guestRooms += 1
            message = "Guest room added!"
        default: break
        }
        save()
    }

    // MARK: - Events

    /// Resolve the active event (called from the event banner's Handle button).
    func handleEvent() {
        guard let ev = activeEvent else { return }
        switch ev.type {
        case .barFight:
            state.reputation = max(1, state.reputation - 1)
            state.fightsResolved += 1
            message = "You broke up the fight! Reputation dipped."
        case .cardGame:
            let winnings = Double.random(in: 5...15)
            state.money += winnings
            state.totalEarned += winnings
            state.cardGamesPlayed += 1
            message = "You won \(Int(winnings)) dollars at the card table!"
        case .sheriff:
            state.reputation = min(10, state.reputation + 1)
            state.sheriffVisits += 1
            message = "The sheriff was impressed. Reputation up!"
        case .rush:
            spawnCustomer()
            spawnCustomer()
            state.rushHoursHandled += 1
            message = "Rush hour handled — more customers are coming!"
        }
        activeEvent = nil
        save()
    }

    private func fireRandomEvent() {
        let event: GameEvent = [.barFight, .cardGame, .sheriff, .rush].randomElement()!
        activeEvent = ActiveEvent(type: event, timeLeft: 10)
        switch event {
        case .barFight:
            message = "Bar fight! Customers are nervous."
        case .cardGame:
            message = "Card game in progress!"
        case .sheriff:
            message = "The sheriff is visiting!"
        case .rush:
            message = "Rush hour! Customers are flooding in."
        }
    }

    // MARK: - Achievements

    private func checkAchievements() {
        let titles = unlockedAchievements(state)
        if titles.count > lastAchievement.count {
            lastAchievement = titles.joined(separator: "|")
            message = "Achievement unlocked: \(titles.last ?? "")"
        }
    }

    /// Money milestones: the saloon gets famous (fires once per milestone).
    private func checkMoneyMilestones() {
        let earned = Int(state.totalEarned)
        for m in [100, 500, 1000, 2500] where earned >= m && !milestones.contains(m) {
            milestones.insert(m)
            message = "The saloon is making a name for itself! ($\(m) earned)"
        }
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

    /// Save the built saloon layout so it survives restarts.
    func savePieces(_ pieces: [PlacedPiece]) {
        if let data = try? JSONEncoder().encode(pieces) {
            UserDefaults.standard.set(data, forKey: "saloonPieces")
        }
    }

    func loadPieces() -> [PlacedPiece] {
        if let data = UserDefaults.standard.data(forKey: "saloonPieces"),
           let pieces = try? JSONDecoder().decode([PlacedPiece].self, from: data) {
            return pieces
        }
        return []
    }

    private static func load() -> SaloonState {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let s = try? JSONDecoder().decode(SaloonState.self, from: data) {
            return s
        }
        return SaloonState()
    }

    func reset() {
        state = SaloonState()
        customers.removeAll()
        activeEvent = nil
        milestones.removeAll()
        lastAchievement = ""
        UserDefaults.standard.removeObject(forKey: "saloonPieces")
        save()
    }
}