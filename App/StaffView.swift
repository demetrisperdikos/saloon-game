import SwiftUI

struct StaffView: View {
    @ObservedObject var game: GameState

    var body: some View {
        VStack(spacing: 12) {
            Text("Staff")
                .font(.system(size: 24, weight: .bold, design: .serif))
                .foregroundStyle(Color("cream"))

            // Current staff
            if game.state.staff.isEmpty {
                Text("No staff hired yet. The saloon runs slow!")
                    .font(.system(size: 14, design: .serif))
                    .foregroundStyle(Color("cream").opacity(0.6))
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
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
    }

    private func staffRow(_ member: StaffMember) -> some View {
        WoodPanel(title: member.role.rawValue, content: {
            VStack(spacing: 6) {
                Text("Skill: \(member.skill)/5")
                    .font(.system(size: 14, design: .serif))
                    .foregroundStyle(Color("cream").opacity(0.8))
                Text(member.role.description)
                    .font(.system(size: 12, design: .serif))
                    .foregroundStyle(Color("cream").opacity(0.6))
                if member.skill < 5 {
                    SaloonButton(title: "Train ($\(Int(Double(member.skill) * 15)))", action: { game.train(role: member.role) })
                }
            }
        })
    }

    private func hireRow(_ role: StaffRole) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(role.rawValue)
                    .font(.system(size: 15, weight: .semibold, design: .serif))
                    .foregroundStyle(Color("cream"))
                Text(role.description)
                    .font(.system(size: 12, design: .serif))
                    .foregroundStyle(Color("cream").opacity(0.7))
                Text("Hire: $\(Int(role.hireCost))")
                    .font(.system(size: 12, design: .serif))
                    .foregroundStyle(Color("cream").opacity(0.6))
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
