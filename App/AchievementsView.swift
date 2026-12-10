import SwiftUI

struct AchievementsView: View {
    @ObservedObject var game: GameState
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Achievements")
                .font(.system(size: 24, weight: .bold, design: .serif))
                .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85))
            
            // All badges come from unlockedAchievements() so the list and the
            // announcement logic can never drift apart.
            let titles = unlockedAchievements(game.state)
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 10) {
                    ForEach(titles, id: \.self) { title in
                        AchievementBadge(title: title, unlocked: true)
                    }
                }
                .padding(.horizontal)
            }
            .frame(maxHeight: 180)
            
            WoodPanel(title: "Statistics", content: {
                VStack(spacing: 8) {
                    statRow("Total Served", "\(game.state.totalServed)")
                    statRow("Total Earned", "$\(String(format: "%.0f", game.state.totalEarned))")
                    statRow("Drinks Served", "\(game.state.drinksServed)")
                    statRow("Food Served", "\(game.state.foodServed)")
                    statRow("Fights Resolved", "\(game.state.fightsResolved)")
                    statRow("Card Games", "\(game.state.cardGamesPlayed)")
                    statRow("Sheriff Visits", "\(game.state.sheriffVisits)")
                    statRow("Rush Hours", "\(game.state.rushHoursHandled)")
                    statRow("Customers Lost", "\(game.state.totalLost)")
                    statRow("Days Run", "\(game.state.day)")
                    statRow("Richest Purse", "$\(String(format: "%.0f", game.state.bestMoney))")
                    statRow("Reputation", "\(game.state.reputation)/6")
                    statRow("Staff Hired", "\(game.state.staff.count)")
                }
            })
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
    }
    
    private func statRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 14, design: .serif))
                .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.7))
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .semibold, design: .serif))
                .foregroundStyle(Color(red: 0.92, green: 0.75, blue: 0.25))
        }
    }
}
