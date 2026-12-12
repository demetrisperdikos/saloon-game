import SwiftUI

/// The saloon tab: header stats, event banner, and the drawn Tavern-Master-style room.
struct SaloonView: View {
    @ObservedObject var game: GameState
    @ObservedObject var builder: BuilderState

    var body: some View {
        VStack(spacing: 8) {
            // Header: money + day + reputation
            HStack {
                CoinBadge(amount: game.state.money)
                Spacer()
                Text("Day \(game.state.day)")
                    .font(.system(size: 13, weight: .semibold, design: .serif))
                    .foregroundStyle(Palette.cream.opacity(0.85))
                Text("Rep \(game.state.reputation)")
                    .font(.system(size: 15, weight: .bold, design: .serif))
                    .foregroundStyle(Palette.cream)
            }
            .padding(.horizontal)

            // Event banner
            if let ev = game.activeEvent {
                eventBanner(ev)
            }

            // Message line
            if !game.message.isEmpty {
                Text(game.message)
                    .font(.system(size: 13, design: .serif))
                    .foregroundStyle(Palette.cream.opacity(0.8))
                    .padding(.horizontal)
            }

            // The 3D buildable saloon plot (SceneKit, real .usdz models) - dominant part
            SaloonScene3D(game: game, builder: builder)
                .frame(height: 420)
            .padding(.horizontal, 12)

            // Build toolbar: pick a piece, rotate, tap the plot to place
            HStack(spacing: 8) {
                Picker("Piece", selection: $builder.selected) {
                    ForEach(buildCatalog) { item in
                        Text("\(item.label) $\(Int(item.price))").tag(item.kind)
                    }
                }
                .pickerStyle(.menu)
                .font(.system(size: 14, design: .serif))
                .foregroundStyle(Palette.cream)

                SaloonButton(title: "Rotate", action: { builder.rotate() })
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 4)

            // Customers at the bar: tap to serve them (compact row)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 14) {
                    ForEach(game.customers) { c in
                        CustomerAtBar(customer: c, game: game)
                    }
                    if game.customers.isEmpty {
                        Text("The saloon is quiet...")
                            .font(.system(size: 15, design: .serif))
                            .foregroundStyle(Palette.cream.opacity(0.6))
                            .padding(.top, 20)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
            }
            .frame(height: 140)
            .padding(.horizontal, 8)
        }
        .padding(.vertical, 8)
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
                        .font(.system(size: 12, weight: .semibold, design: .serif))
                        .frame(width: 80)
                }
            }
            .frame(width: 96)
        }
    }

    private func eventBanner(_ ev: ActiveEvent) -> some View {
        HStack {
            Text(ev.type.rawValue)
                .font(.system(size: 17, weight: .bold, design: .serif))
                .foregroundStyle(Palette.cream)
            Spacer()
            SaloonButton(title: "Handle", action: { game.handleEvent() })
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Palette.red.opacity(0.85))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Palette.ink.opacity(0.5), lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .padding(.horizontal)
    }
}
