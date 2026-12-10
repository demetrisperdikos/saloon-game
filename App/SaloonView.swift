import SwiftUI

struct SaloonView: View {
    @ObservedObject var game: GameState

    var body: some View {
        VStack(spacing: 12) {
            // Header: money + reputation
            HStack {
                CoinBadge(amount: game.state.money)
                Spacer()
                Text("Day \(game.state.day)")
                    .font(.system(size: 14, weight: .semibold, design: .serif))
                    .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.7))
                Text("Rep \(game.state.reputation)")
                    .font(.system(size: 16, weight: .bold, design: .serif))
                    .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85))
            }
            .padding(.horizontal)

            // Event banner
            if let ev = game.activeEvent {
                eventBanner(ev)
            }

            // Message line
            if !game.message.isEmpty {
                Text(game.message)
                    .font(.system(size: 14, design: .serif))
                    .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.8))
                    .padding(.horizontal)
            }

            // Customer floor
            ScrollView {
                VStack(spacing: 10) {
                    if game.customers.isEmpty {
                        Text("The saloon is quiet...")
                            .font(.system(size: 16, design: .serif))
                            .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.6))
                            .padding(.top, 40)
                    }
                    ForEach(game.customers) { customer in
                        customerRow(customer)
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical, 8)
    }

    private func eventBanner(_ ev: ActiveEvent) -> some View {
        HStack {
            Text(ev.type.rawValue)
                .font(.system(size: 18, weight: .bold, design: .serif))
                .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85))
            Spacer()
            SaloonButton(title: "Handle", action: { game.handleEvent() })
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(red: 0.55, green: 0.2, blue: 0.15))
        )
        .padding(.horizontal)
    }
        HStack {
            Text(ev.type.rawValue)
                .font(.system(size: 18, weight: .bold, design: .serif))
                .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85))
            Spacer()
            SaloonButton(title: "Handle", action: { game.handleEvent() })
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(red: 0.55, green: 0.2, blue: 0.15))
        )
        .padding(.horizontal)
    }

    private func customerRow(_ c: Customer) -> some View {
        HStack(spacing: 12) {
            CustomerArt(type: c.type)
            VStack(alignment: .leading, spacing: 4) {
                Text(c.type.rawValue)
                    .font(.system(size: 15, weight: .semibold, design: .serif))
                    .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85))
                Text(c.order.name + (c.order.isFood ? " (food)" : " (drink)"))
                    .font(.system(size: 13, design: .serif))
                    .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.85))
                PatienceBar(patience: c.patience, maxPatience: c.maxPatience)
            }
            Spacer()
            if c.served {
                Text("✓")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(Color(red: 0.4, green: 0.7, blue: 0.3))
            } else {
                VStack(spacing: 4) {
                    SaloonButton(title: "Serve", action: { game.serveCustomer(id: c.id) })
                    Text("$\(Int(c.order.price))")
                        .font(.system(size: 12, weight: .semibold, design: .serif))
                        .foregroundStyle(Color(red: 0.92, green: 0.75, blue: 0.25))
                }
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(red: 0.35, green: 0.22, blue: 0.12))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(c.served ? Color(red: 0.4, green: 0.7, blue: 0.3) : Color.clear, lineWidth: 2)
        )
    }
}
