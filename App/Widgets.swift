import SwiftUI

// MARK: - Hand-drawn western style helpers

/// Wooden panel background with a rough border.
struct WoodPanel<Content: View>: View {
    var title: String? = nil
    @ViewBuilder var content: () -> Content
    var body: some View {
        VStack(spacing: 8) {
            if let title {
                Text(title)
                    .font(.system(size: 20, weight: .bold, design: .serif))
                    .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85))
            }
            content()
        }
        .padding(12)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(red: 0.42, green: 0.27, blue: 0.15))
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(Color(red: 0.55, green: 0.38, blue: 0.22), lineWidth: 1)
                    .padding(2)
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(Color(red: 0.25, green: 0.15, blue: 0.08), lineWidth: 3)
        )
    }
}

/// A coin badge showing money.
struct CoinBadge: View {
    var amount: Double
    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(Color(red: 0.92, green: 0.75, blue: 0.25))
                .frame(width: 22, height: 22)
                .overlay(
                    Circle()
                        .strokeBorder(Color(red: 0.6, green: 0.45, blue: 0.1), lineWidth: 2)
                )
            Text("$\(String(format: "%.0f", amount))")
                .font(.system(size: 18, weight: .bold, design: .serif))
                .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Capsule().fill(Color(red: 0.3, green: 0.18, blue: 0.1)))
    }
}

/// Hand-drawn western customer art: warm skin, hat, kerchief, eyes - never a black silhouette.
/// Cowboy: brown hat + red kerchief. Prospector: grey hat + beard. Outlaw: black hat + dark bandana.
struct CustomerArt: View {
    var type: CustomerType
    var served: Bool

    var body: some View {
        ZStack {
            // warm backdrop
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(red: 0.32, green: 0.22, blue: 0.14))
            // face
            Circle()
                .fill(skinColor)
                .frame(width: 36, height: 36)
                .offset(y: 4)
            // hat brim + crown
            VStack(spacing: 0) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(hatColor)
                    .frame(width: 30, height: 10)
                RoundedRectangle(cornerRadius: 3)
                    .fill(hatColor)
                    .frame(width: 46, height: 6)
            }
            .offset(y: -16)
            // kerchief / bandana
            Triangle()
                .foregroundColor(kerchiefColor)
                .frame(width: 26, height: 14)
                .offset(y: 14)
            // eyes
            HStack(spacing: 8) {
                Circle().fill(Color(red: 0.15, green: 0.1, blue: 0.06)).frame(width: 5, height: 5)
                Circle().fill(Color(red: 0.15, green: 0.1, blue: 0.06)).frame(width: 5, height: 5)
            }
            .offset(y: -2)
            // prospector beard
            if type == .prospector {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(red: 0.55, green: 0.5, blue: 0.45))
                    .frame(width: 22, height: 12)
                    .offset(y: 16)
            }
            // outlaw scar
            if type == .outlaw {
                Rectangle()
                    .fill(Color(red: 0.7, green: 0.3, blue: 0.25))
                    .frame(width: 10, height: 2)
                    .rotationEffect(.degrees(-25))
                    .offset(x: 8, y: -6)
            }
            // served checkmark
            if served {
                Text("✓")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color(red: 0.4, green: 0.75, blue: 0.35))
                    .offset(x: 22, y: -22)
            }
        }
        .frame(width: 64, height: 64)
    }

    private var skinColor: Color {
        switch type {
        case .cowboy: return Color(red: 0.85, green: 0.62, blue: 0.45)
        case .prospector: return Color(red: 0.88, green: 0.7, blue: 0.55)
        case .outlaw: return Color(red: 0.72, green: 0.5, blue: 0.38)
        }
    }
    private var hatColor: Color {
        switch type {
        case .cowboy: return Color(red: 0.45, green: 0.3, blue: 0.16)
        case .prospector: return Color(red: 0.55, green: 0.52, blue: 0.48)
        case .outlaw: return Color(red: 0.2, green: 0.16, blue: 0.12)
        }
    }
    private var kerchiefColor: Color {
        switch type {
        case .cowboy: return Color(red: 0.75, green: 0.25, blue: 0.2)
        case .prospector: return Color(red: 0.6, green: 0.55, blue: 0.4)
        case .outlaw: return Color(red: 0.25, green: 0.2, blue: 0.18)
        }
    }
}

/// A downward-pointing triangle for kerchiefs.
struct Triangle: View {
    var body: some View {
        GeometryReader { geo in
            Path { p in
                p.move(to: CGPoint(x: geo.size.width / 2, y: geo.size.height))
                p.addLine(to: CGPoint(x: 0, y: 0))
                p.addLine(to: CGPoint(x: geo.size.width, y: 0))
                p.closeSubpath()
            }
        }
    }
}

/// Patience bar under a customer.
struct PatienceBar: View {
    var patience: Double
    var maxPatience: Double
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color(red: 0.2, green: 0.12, blue: 0.08))
                RoundedRectangle(cornerRadius: 4)
                    .fill(barColor())
                    .frame(width: geo.size.width * max(0, min(1, patience / maxPatience)))
            }
        }
        .frame(height: 8)
    }
    private func barColor() -> Color {
        let ratio = patience / maxPatience
        if ratio > 0.5 { return Color(red: 0.4, green: 0.7, blue: 0.3) }
        if ratio > 0.25 { return Color(red: 0.9, green: 0.7, blue: 0.2) }
        return Color(red: 0.8, green: 0.25, blue: 0.2)
    }
}

/// A chunky western button.
struct SaloonButton: View {
    var title: String
    var enabled: Bool = true
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .bold, design: .serif))
                .foregroundStyle(enabled ? Color(red: 0.98, green: 0.96, blue: 0.85) : Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.4))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(enabled ? Color(red: 0.6, green: 0.35, blue: 0.15) : Color(red: 0.35, green: 0.25, blue: 0.18))
                        RoundedRectangle(cornerRadius: 8)
                            .strokeBorder(Color(red: 0.75, green: 0.55, blue: 0.3), lineWidth: 1)
                            .padding(1.5)
                    }
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(Color(red: 0.2, green: 0.12, blue: 0.06), lineWidth: 2)
                )
        }
        .disabled(!enabled)
    }
}

/// Small western-style icon button for tabs
struct TabButton: View {
    var title: String
    var selected: Bool
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(title)
                    .font(.system(size: 14, weight: selected ? .bold : .medium, design: .serif))
                    .foregroundStyle(selected ? Color(red: 0.98, green: 0.96, blue: 0.85) : Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.6))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                Rectangle()
                    .fill(selected ? Color(red: 0.9, green: 0.7, blue: 0.3) : Color.clear)
                    .frame(height: 3)
            }
        }
    }
}

/// Achievement badge - shows a small icon and label for unlocked achievements
struct AchievementBadge: View {
    var title: String
    var unlocked: Bool
    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                Circle()
                    .fill(unlocked ? Color(red: 0.92, green: 0.75, blue: 0.25) : Color(red: 0.3, green: 0.2, blue: 0.12))
                    .frame(width: 50, height: 50)
                Text(iconForAchievement(title))
                    .font(.system(size: 24))
                    .foregroundStyle(unlocked ? Color(red: 0.2, green: 0.12, blue: 0.06) : Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.3))
            }
            Text(title)
                .font(.system(size: 11, design: .serif))
                .foregroundStyle(unlocked ? Color(red: 0.98, green: 0.96, blue: 0.85) : Color(red: 0.98, green: 0.96, blue: 0.85).opacity(0.4))
                .multilineTextAlignment(.center)
        }
        .frame(width: 80)
    }
    
    private func iconForAchievement(_ title: String) -> String {
        if title.contains("Drink") { return "🍺" }
        if title.contains("Food") { return "🍖" }
        if title.contains("Fight") { return "👊" }
        if title.contains("Card") { return "🃏" }
        if title.contains("Sheriff") { return "⭐" }
        if title.contains("Rush") { return "⚡" }
        return "🏆"
    }
}

// MARK: - Decorative items for saloon upgrades
struct DecorItem: View {
    var name: String
    var level: Int
    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(red: 0.45, green: 0.3, blue: 0.18))
                    .frame(width: 60, height: 60)
                Text(iconForDecor(name))
                    .font(.system(size: 28))
                    .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85))
                // A little ribbon of stars showing how fancy the room is
                HStack(spacing: 2) {
                    ForEach(Array(0..<max(1, level)), id: \.self) { _ in
                        Text("⭐").font(.system(size: 8))
                    }
                }
                .offset(y: 22)
            }
            Text(name)
                .font(.system(size: 11, design: .serif))
                .foregroundStyle(Color(red: 0.98, green: 0.96, blue: 0.85))
            Text("Level \(level)")
                .font(.system(size: 10, design: .serif))
                .foregroundStyle(Color(red: 0.9, green: 0.85, blue: 0.7))
        }
        .frame(width: 80)
    }
    
    private func iconForDecor(_ name: String) -> String {
        if name.contains("Bar") { return "🍸" }
        if name.contains("Kitchen") { return "🍳" }
        if name.contains("Decor") { return "🖼️" }
        if name.contains("Card") { return "🃏" }
        if name.contains("Guest") { return "🛏️" }
        return "🪑"
    }
}

// MARK: - Staff art (hand-drawn style)
struct StaffArt: View {
    var role: StaffRole
    var body: some View {
        ZStack {
            Circle()
                .fill(roleColor(role))
                .frame(width: 40, height: 40)
            // hat or accessory
            VStack(spacing: 0) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(hatColor(role))
                    .frame(width: 28, height: 7)
                RoundedRectangle(cornerRadius: 2)
                    .fill(hatColor(role))
                    .frame(width: 42, height: 5)
            }
            .offset(y: -24)
            // eyes
            HStack(spacing: 7) {
                Circle().fill(Color.black).frame(width: 5, height: 5)
                Circle().fill(Color.black).frame(width: 5, height: 5)
            }
            .offset(y: -7)
        }
        .frame(height: 52)
    }
    private func roleColor(_ r: StaffRole) -> Color {
        switch r {
        case .bartender: return Color(red: 0.7, green: 0.5, blue: 0.3)
        case .cook: return Color(red: 0.8, green: 0.7, blue: 0.6)
        case .piano: return Color(red: 0.6, green: 0.55, blue: 0.7)
        }
    }
    private func hatColor(_ r: StaffRole) -> Color {
        switch r {
        case .bartender: return Color(red: 0.4, green: 0.25, blue: 0.12)
        case .cook: return Color(red: 0.9, green: 0.9, blue: 0.9)
        case .piano: return Color(red: 0.3, green: 0.25, blue: 0.4)
        }
    }
}


