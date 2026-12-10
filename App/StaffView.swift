import SwiftUI

struct StaffView: View {
    @ObservedObject var game: GameState

    var body: some View {
        VStack(spacing: 12) {
            Text("Staff")
                .font(.system(size: 24, weight: .bold, design: .serif))
                .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85))

            // Current staff
            if game.state.staff.isEmpty {
                Text("No staff hired yet. The saloon runs slow!")
                    .font(.system(size: 14, design: .serif))
                    .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.75))
            }
            ForEach(game.state.staff) { member in
                staffRow(member)
            }

            // Hire buttons
            VStack(spacing: 8) {
                ForEach(StaffRole.allCases, id: \.self) { role in
                    if game.staff(with: role) == nil {
                        hireRow(role)
                    }
                }
            }

            // Achievements (unlocked ones shown here)
            let unlockedTitles = unlockedAchievements(game.state)
            if !unlockedTitles.isEmpty {
                VStack(spacing: 8) {
                    Text("Achievements")
                        .font(.system(size: 18, weight: .bold, design: .serif))
                        .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85))
                    ForEach(unlockedTitles, id: \.self) { title in
                        AchievementBadge(title: title, unlocked: true)
                    }
                }
            }
            // Next steps toward achievements
            let nextStep = nextAchievementStep(game.state)
            if let step = nextStep {
                Text(step)
                    .font(.system(size: 12, design: .serif))
                    .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.75))
                    .multilineTextAlignment(.center)
            }

            // Staff wages
            WoodPanel(title: "Wages", content: {
                VStack(spacing: 6) {
                    Text("Staff wages are paid every 30 seconds (one saloon day).")
                        .font(.system(size: 12, design: .serif))
                        .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.75))
                    Text("Total daily wages: $\(Int(game.state.staff.reduce(0) { $0 + $1.role.wage }))")
                        .font(.system(size: 14, weight: .semibold, design: .serif))
                        .foregroundStyle(Color(red: 0.92, green: 0.75, blue: 0.25))
                }
            })
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
    }

    private func staffRow(_ member: StaffMember) -> some View {
        HStack(spacing: 12) {
            StaffArt(role: member.role)
            VStack(alignment: .leading, spacing: 6) {
                Text(member.role.rawValue)
                    .font(.system(size: 16, weight: .bold, design: .serif))
                    .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85))
                Text("Skill: \(member.skill)/5")
                    .font(.system(size: 14, design: .serif))
                    .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.8))
                Text("Mood: \(String(format: "%.0f%%", member.mood * 100))")
                    .font(.system(size: 14, design: .serif))
                    .foregroundStyle(member.mood > 0.7 ? Color(red: 0.4, green: 0.7, blue: 0.3) : (member.mood > 0.4 ? Color(red: 0.9, green: 0.7, blue: 0.2) : Color(red: 0.8, green: 0.25, blue: 0.2)))
                Text("Days worked: \(member.daysWorked)")
                    .font(.system(size: 12, design: .serif))
                    .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.75))
                Text(member.role.description)
                    .font(.system(size: 12, design: .serif))
                    .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.75))
                if member.skill < 5 {
                    let cost = Int(Double(member.skill) * 15)
                    SaloonButton(title: "Train ($\(cost))", enabled: game.state.money >= Double(cost), action: { game.train(role: member.role) })
                }
            }
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 8).fill(Color(red: 0.35, green: 0.22, blue: 0.12)))
    }

    private func hireRow(_ role: StaffRole) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(role.rawValue)
                    .font(.system(size: 15, weight: .semibold, design: .serif))
                    .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85))
                Text(role.description)
                    .font(.system(size: 12, design: .serif))
                    .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.7))
                Text("Hire: $\(Int(role.hireCost))")
                    .font(.system(size: 12, design: .serif))
                    .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.75))
            }
            Spacer()
            SaloonButton(title: "Hire", enabled: game.state.money >= role.hireCost, action: { game.hire(role: role) })
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(red: 0.35, green: 0.22, blue: 0.12))
        )
    }
}
