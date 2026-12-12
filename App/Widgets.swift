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
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(red: 0.42, green: 0.27, blue: 0.15))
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
struct CustomerArt: View {
    var type: CustomerType
    var body: some View {
        let skin = faceColor(type)
        let hat = hatColor(type)
        ZStack {
            // Head: warm skin tone with a soft outline so it never reads as black
            RoundedRectangle(cornerRadius: 10)
                .fill(skin)
                .frame(width: 44, height: 46)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(Color(red: 0.25, green: 0.15, blue: 0.08).opacity(0.5), lineWidth: 2)
                )
            // Hat brim
            RoundedRectangle(cornerRadius: 4)
                .fill(hat)
                .frame(width: 54, height: 8)
                .offset(y: -26)
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .strokeBorder(Color(red: 0.2, green: 0.12, blue: 0.06), lineWidth: 1.5)
                )
            // Hat crown
            RoundedRectangle(cornerRadius: 6)
                .fill(hat)
                .frame(width: 34, height: 13)
                .offset(y: -34)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .strokeBorder(Color(red: 0.2, green: 0.12, blue: 0.06), lineWidth: 1.5)
                )
            // Eyes: white with dark pupils, friendly
            HStack(spacing: 9) {
                ZStack {
                    Circle().fill(Color.white).frame(width: 9, height: 9)
                    Circle().fill(Color(red: 0.2, green: 0.12, blue: 0.06)).frame(width: 5, height: 5)
                }
                ZStack {
                    Circle().fill(Color.white).frame(width: 9, height: 9)
                    Circle().fill(Color(red: 0.2, green: 0.12, blue: 0.06)).frame(width: 5, height: 5)
                }
            }
            .offset(y: -8)
            // Kerchief / beard detail per type
            if type == .cowboy {
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color(red: 0.75, green: 0.25, blue: 0.2))
                    .frame(width: 22, height: 6)
                    .offset(y: 14)
            } else if type == .prospector {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color(red: 0.55, green: 0.48, blue: 0.38))
                    .frame(width: 24, height: 8)
                    .offset(y: 14)
            } else {
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color(red: 0.65, green: 0.2, blue: 0.18))
                    .frame(width: 24, height: 7)
                    .offset(y: 13)
            }
        }
        .frame(height: 60)
    }
    private func faceColor(_ t: CustomerType) -> Color {
        switch t {
        case .cowboy: return Color(red: 0.91, green: 0.72, blue: 0.54)
        case .prospector: return Color(red: 0.85, green: 0.66, blue: 0.47)
        case .outlaw: return Color(red: 0.79, green: 0.6, blue: 0.44)
        }
    }
    private func hatColor(_ t: CustomerType) -> Color {
        switch t {
        case .cowboy: return Color(red: 0.48, green: 0.32, blue: 0.19)
        case .prospector: return Color(red: 0.48, green: 0.29, blue: 0.16)
        case .outlaw: return Color(red: 0.16, green: 0.16, blue: 0.2)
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
                    RoundedRectangle(cornerRadius: 8)
                        .fill(enabled ? Color(red: 0.6, green: 0.35, blue: 0.15) : Color(red: 0.35, green: 0.25, blue: 0.18))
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


