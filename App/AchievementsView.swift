import SwiftUI

struct AchievementsView: View {
    @ObservedObject var game: GameState
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Achievements")
                .font(.system(size: 24, weight: .bold, design: .serif))
                .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85))
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    AchievementBadge(title: "First Drink", unlocked: game.state.drinksServed >= 1)
                    AchievementBadge(title: "10 Drinks", unlocked: game.state.drinksServed >= 10)
                    AchievementBadge(title: "50 Drinks", unlocked: game.state.drinksServed >= 50)
                    AchievementBadge(title: "First Food", unlocked: game.state.foodServed >= 1)
                    AchievementBadge(title: "10 Foods", unlocked: game.state.foodServed >= 10)
                    AchievementBadge(title: "50 Foods", unlocked: game.state.foodServed >= 50)
                }
                .padding(.horizontal)
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    AchievementBadge(title: "First Fight", unlocked: game.state.fightsResolved >= 1)
                    AchievementBadge(title: "10 Fights", unlocked: game.state.fightsResolved >= 10)
                    AchievementBadge(title: "First Card Game", unlocked: game.state.cardGamesPlayed >= 1)
                    AchievementBadge(title: "10 Card Games", unlocked: game.state.cardGamesPlayed >= 10)
                    AchievementBadge(title: "First Sheriff", unlocked: game.state.sheriffVisits >= 1)
                    AchievementBadge(title: "10 Sheriffs", unlocked: game.state.sheriffVisits >= 10)
                    AchievementBadge(title: "First Rush", unlocked: game.state.rushHoursHandled >= 1)
                    AchievementBadge(title: "10 Rushes", unlocked: game.state.rushHoursHandled >= 10)
                }
                .padding(.horizontal)
            }
            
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
