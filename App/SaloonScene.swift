import SwiftUI

/// The saloon floor, drawn like Tavern Master: a log-cabin room seen from the
/// front, with the bar counter across the middle, customers standing at it,
/// staff behind it, and furniture along the walls.
struct SaloonScene: View {
    @ObservedObject var game: GameState

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // --- room shell ---
                LogWall(night: game.state.day % 2 == 0).frame(height: h * 0.42)
                PlankFloor().frame(height: h * 0.58).offset(y: h * 0.21)

                // --- wall decor ---
                HStack(spacing: 10) {
                    Lantern()
                    WantedPoster()
                    if game.state.decorLevel >= 2 { Lantern() }
                    Spacer()
                    if game.state.hasCardRoom { CardTable() }
                }
                .padding(.horizontal, 12)
                .frame(height: 120)
                .offset(y: -h * 0.28)

                // --- back furniture row (staff + piano + shelves) ---
                HStack(alignment: .bottom, spacing: 14) {
                    ForEach(game.state.staff, id: \.id) { s in
                        VStack(spacing: 2) {
                            StaffCharacter(role: s.role)
                            Text(s.role.rawValue)
                                .font(.system(size: 10, weight: .semibold, design: .serif))
                                .foregroundStyle(Palette.cream)
                        }
                    }
                    if game.state.staff.isEmpty {
                        Text("No staff yet — hire one in the Staff tab")
                            .font(.system(size: 12, design: .serif))
                            .foregroundStyle(Palette.cream.opacity(0.7))
                    }
                }
                .offset(y: -h * 0.16)

                // --- bar counter across the room ---
                VStack(spacing: 0) {
                    BottleShelf(level: game.state.barLevel)
                        .padding(.bottom, 4)
                    BarCounter(level: game.state.barLevel)
                }
                .frame(width: w * 0.86)
                .offset(y: h * 0.02)

                // --- customers standing at the bar (drawn above the doors) ---
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 16) {
                        ForEach(game.customers) { c in
                            CustomerAtBar(customer: c, game: game)
                        }
                        if game.customers.isEmpty {
                            Text("The saloon is quiet...")
                                .font(.system(size: 15, design: .serif))
                                .foregroundStyle(Palette.cream.opacity(0.6))
                                .padding(.top, 30)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                }
                .frame(height: 190)
                .offset(y: h * 0.20)
                .padding(.horizontal, 4)

                // --- entrance doors, tucked into the bottom corner ---
                SaloonDoors().offset(x: -w * 0.30, y: h * 0.30)

                // --- guest rooms: beds peeking from the right wall ---
                if game.state.guestRooms > 0 {
                    VStack(spacing: 6) {
                        ForEach(0..<min(game.state.guestRooms, 3), id: \.self) { _ in
                            GuestBed()
                        }
                        Text("Guest Rooms ×\(game.state.guestRooms)")
                            .font(.system(size: 10, weight: .semibold, design: .serif))
                            .foregroundStyle(Palette.cream)
                    }
                    .offset(x: w * 0.30, y: -h * 0.05)
                }
            }
            .frame(width: w, height: h)
        }
        .background(Palette.woodDark)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

/// One customer standing at the bar: character, order bubble, patience bar, tap to serve.
struct CustomerAtBar: View {
    let customer: Customer
    let game: GameState

    var body: some View {
        VStack(spacing: 4) {
            OrderBubble(item: customer.order)
            CustomerCharacter(type: customer.type, served: customer.served)
            PatienceBar(patience: customer.patience, maxPatience: customer.maxPatience)
                .frame(width: 60)
            if !customer.served {
                SaloonButton(title: "Serve $\(Int(customer.order.price))", action: { game.serveCustomer(id: customer.id) })
            }
        }
        .frame(width: 96)
    }
}
