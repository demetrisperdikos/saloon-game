import SwiftUI

@main
struct SaloonApp: App {
    @StateObject private var game = GameState()
    @StateObject private var builder = BuilderState()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView(game: game, builder: builder)
                .onChange(of: scenePhase) { _, newPhase in
                    if newPhase == .background {
                        game.save()
                        game.savePieces(builder.pieces)
                    }
                }
        }
    }
}

struct ContentView: View {
    @ObservedObject var game: GameState
    @ObservedObject var builder: BuilderState
    @State private var tab: Int = 0
    @State private var showResetAlert = false

    var body: some View {
        ZStack {
            Color(red: 0.36, green: 0.22, blue: 0.12).ignoresSafeArea()
            VStack(spacing: 0) {
                // Tab bar
                HStack(spacing: 0) {
                    tabButton("Saloon", 0)
                    tabButton("Staff", 1)
                    tabButton("Shop", 2)
                    tabButton("Stats", 3)
                    Spacer()
                    Button(action: { showResetAlert = true }) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 14))
                            .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.5))
                    }
                    .padding(.trailing, 12)
                }
                .padding(.vertical, 8)
                .background(Color(red: 0.25, green: 0.15, blue: 0.08))

                // Content
                TabView(selection: $tab) {
                    SaloonView(game: game, builder: builder).tag(0)
                    StaffView(game: game).tag(1)
                    ShopView(game: game).tag(2)
                    AchievementsView(game: game).tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
        }
        .alert("Reset Saloon?", isPresented: $showResetAlert) {
            Button("Reset", role: .destructive, action: { game.reset() })
            Button("Cancel", role: .cancel, action: {})
        } message: {
            Text("This will erase all progress and start fresh.")
        }
    }

    private func tabButton(_ title: String, _ index: Int) -> some View {
        Button(action: { tab = index }) {
            Text(title)
                .font(.system(size: 16, weight: tab == index ? .bold : .regular, design: .serif))
                .foregroundStyle(tab == index ? Color(red: 0.98, green: 0.96, blue: 0.85) : Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.5))
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    tab == index ? Color(red: 0.42, green: 0.27, blue: 0.15) : Color.clear
                )
                .overlay(
                    tab == index ? RoundedRectangle(cornerRadius: 6).strokeBorder(Color(red: 0.2, green: 0.12, blue: 0.06), lineWidth: 2) : nil
                )
        }
    }
}
