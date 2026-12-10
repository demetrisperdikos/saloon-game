import SwiftUI

struct ShopView: View {
    @ObservedObject var game: GameState

    var body: some View {
        VStack(spacing: 12) {
            Text("Shop")
                .font(.system(size: 24, weight: .bold, design: .serif))
                .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85))

            // Upgrades
            WoodPanel(title: "Upgrades", content: {
                VStack(spacing: 8) {
                    upgradeRow("Bar", level: game.state.barLevel, maxLevel: 5, cost: Double(game.state.barLevel) * 25) { game.upgrade(kind: "bar") }
                    upgradeRow("Kitchen", level: game.state.kitchenLevel, maxLevel: 5, cost: Double(game.state.kitchenLevel) * 30) { game.upgrade(kind: "kitchen") }
                    upgradeRow("Decor", level: game.state.decorLevel, maxLevel: 5, cost: Double(game.state.decorLevel) * 20) { game.upgrade(kind: "decor") }
                }
            })

            // Rooms
            WoodPanel(title: "Rooms", content: {
                VStack(spacing: 8) {
                    if !game.state.hasCardRoom {
                        SaloonButton(title: "Card Room ($80)", enabled: game.state.money >= 80, action: { game.upgrade(kind: "cardRoom") })
                    } else {
                        Text("Card Room ✓")
                            .font(.system(size: 14, design: .serif))
                            .foregroundStyle(Color(red: 0.4, green: 0.7, blue: 0.3))
                    }
                    SaloonButton(title: "Guest Room ($\(Int(Double(game.state.guestRooms + 1) * 60)))", enabled: game.state.money >= Double(game.state.guestRooms + 1) * 60, action: { game.upgrade(kind: "guestRoom") })
                    Text("Guest rooms: \(game.state.guestRooms)")
                        .font(.system(size: 12, design: .serif))
                        .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.75))
                }
            })

            // Decor preview
            WoodPanel(title: "Saloon Decor", content: {
                HStack(spacing: 12) {
                    DecorItem(name: "Bar", level: game.state.barLevel)
                    DecorItem(name: "Kitchen", level: game.state.kitchenLevel)
                    DecorItem(name: "Decor", level: game.state.decorLevel)
                }
                VStack(spacing: 6) {
                    Text("Decor level \(game.state.decorLevel) adds tips and patience.")
                        .font(.system(size: 12, design: .serif))
                        .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.75))
                    Text("Bar level \(game.state.barLevel) speeds up drink service.")
                        .font(.system(size: 12, design: .serif))
                        .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.75))
                    Text("Kitchen level \(game.state.kitchenLevel) speeds up food service.")
                        .font(.system(size: 12, design: .serif))
                        .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.75))
                }
            })

            // Menu preview
            WoodPanel(title: "Menu (unlocked recipes)") {
                VStack(spacing: 4) {
                    ForEach(MenuItem.all) { item in
                        HStack {
                            Text(item.name)
                                .font(.system(size: 13, design: .serif))
                                .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85))
                            Spacer()
                            Text(item.isFood ? "Food" : "Drink")
                                .font(.system(size: 11, design: .serif))
                                .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.75))
                            Text("$\(Int(item.price))")
                                .font(.system(size: 13, design: .serif))
                                .foregroundStyle(Color(red: 0.92, green: 0.75, blue: 0.25))
                            if item.unlockLevel <= game.state.reputation {
                                Text("✓")
                                    .foregroundStyle(Color(red: 0.4, green: 0.7, blue: 0.3))
                            } else {
                                Text("Rep \(item.unlockLevel)")
                                    .font(.system(size: 10, design: .serif))
                                    .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.7))
                            }
                        }
                    }
                }
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
    }

    private func upgradeRow(_ name: String, level: Int, maxLevel: Int, cost: Double, action: @escaping () -> Void) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.system(size: 15, weight: .semibold, design: .serif))
                    .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85))
                Text("Level \(level) of \(maxLevel)")
                    .font(.system(size: 12, design: .serif))
                    .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.75))
            }
            Spacer()
            if level >= maxLevel {
                Text("Maxed ✓")
                    .font(.system(size: 13, weight: .semibold, design: .serif))
                    .foregroundStyle(Color(red: 0.4, green: 0.7, blue: 0.3))
            } else {
                SaloonButton(title: "Upgrade ($\(Int(cost)))", enabled: game.state.money >= cost, action: action)
            }
        }
    }
}
