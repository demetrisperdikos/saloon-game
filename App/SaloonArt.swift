import SwiftUI

/// Hand-drawn Old West art, drawn with SwiftUI shapes (no images).
/// Everything here is a small, reusable piece of scenery or a character.

// MARK: - Palette

enum Palette {
    static let wood      = Color(red: 0.42, green: 0.27, blue: 0.16)
    static let woodDark  = Color(red: 0.28, green: 0.17, blue: 0.10)
    static let woodLight = Color(red: 0.58, green: 0.38, blue: 0.24)
    static let floor     = Color(red: 0.66, green: 0.47, blue: 0.30)
    static let wall      = Color(red: 0.78, green: 0.63, blue: 0.44)
    static let wallDark  = Color(red: 0.62, green: 0.47, blue: 0.31)
    static let cream     = Color(red: 0.97, green: 0.93, blue: 0.82)
    static let gold      = Color(red: 0.92, green: 0.75, blue: 0.25)
    static let red       = Color(red: 0.72, green: 0.28, blue: 0.24)
    static let green     = Color(red: 0.45, green: 0.62, blue: 0.35)
    static let ink       = Color(red: 0.20, green: 0.13, blue: 0.09)
}

// MARK: - Plank floor (repeating boards)

struct PlankFloor: View {
    var boardWidth: CGFloat = 26
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Palette.floor
                let count = Int(geo.size.width / boardWidth) + 1
                ForEach(0..<count, id: \.self) { i in
                    Rectangle()
                        .fill(Palette.woodDark.opacity(0.35))
                        .frame(width: 2)
                        .position(x: CGFloat(i) * boardWidth, y: geo.size.height / 2)
                }
            }
        }
    }
}

// MARK: - Log cabin wall (horizontal logs)

struct LogWall: View {
    var logHeight: CGFloat = 22
    var night: Bool = false
    var body: some View {
        GeometryReader { geo in
            ZStack {
                night ? Palette.wallDark : Palette.wall
                let count = Int(geo.size.height / logHeight) + 1
                ForEach(0..<count, id: \.self) { i in
                    VStack(spacing: 0) {
                        Rectangle().fill(Palette.ink.opacity(0.4)).frame(height: 3)
                        Rectangle().fill(night ? Palette.wallDark.opacity(0.8) : Palette.wall.opacity(0.9)).frame(height: logHeight - 3)
                    }
                    .position(y: CGFloat(i) * logHeight + logHeight / 2)
                }
            }
        }
    }
}

// MARK: - The bar counter (front of the saloon)

struct BarCounter: View {
    var level: Int
    var body: some View {
        VStack(spacing: 0) {
            // polished top
            RoundedRectangle(cornerRadius: 4)
                .fill(Palette.woodLight)
                .frame(height: 12)
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(Palette.ink.opacity(0.5), lineWidth: 1))
            // front panel with vertical slats
            ZStack {
                Palette.wood
                HStack(spacing: 10) {
                    ForEach(0..<8, id: \.self) { _ in
                        Rectangle().fill(Palette.woodDark.opacity(0.5)).frame(width: 3)
                    }
                }
            }
            .frame(height: 26)
            .overlay(Rectangle().fill(Palette.ink.opacity(0.4)).frame(height: 1))
        }
        .overlay(alignment: .topTrailing) {
            // brass foot rail
            Capsule().fill(Palette.gold).frame(width: 60, height: 5).offset(y: 34)
        }
    }
}

// MARK: - Bottles on a shelf

struct BottleShelf: View {
    var level: Int
    var body: some View {
        VStack(spacing: 6) {
            HStack(alignment: .bottom, spacing: 8) {
                Bottle(color: Palette.red, height: 34)
                Bottle(color: Palette.green, height: 28)
                Bottle(color: Palette.gold, height: 40)
                if level >= 2 { Bottle(color: Palette.ink, height: 32) }
                if level >= 3 { Bottle(color: Palette.cream, height: 26) }
                if level >= 4 { Bottle(color: Palette.red, height: 38) }
            }
            Rectangle().fill(Palette.woodDark).frame(height: 6)
        }
    }
}

struct Bottle: View {
    var color: Color
    var height: CGFloat
    var body: some View {
        VStack(spacing: 0) {
            Capsule().fill(color.opacity(0.85)).frame(width: 6, height: 8)      // neck
            RoundedRectangle(cornerRadius: 4).fill(color).frame(width: 14, height: height)
        }
    }
}

// MARK: - Piano

struct Piano: View {
    var body: some View {
        VStack(spacing: 0) {
            // lid
            RoundedRectangle(cornerRadius: 3).fill(Palette.woodDark).frame(height: 8)
            // body
            ZStack(alignment: .bottom) {
                Palette.wood
                // keys
                HStack(spacing: 2) {
                    ForEach(0..<10, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 1)
                            .fill(Palette.cream)
                            .frame(width: 8, height: 14)
                            .overlay(alignment: .top) {
                                if i % 7 == 2 {
                                    Rectangle().fill(Palette.ink).frame(width: 5, height: 8)
                                }
                            }
                    }
                }
            }
            .frame(height: 26)
            .overlay(Rectangle().fill(Palette.ink.opacity(0.4)).frame(height: 1))
        }
        .frame(width: 110)
    }
}

// MARK: - Card table

struct CardTable: View {
    var body: some View {
        VStack(spacing: 0) {
            Ellipse().fill(Palette.green).frame(width: 76, height: 34)
                .overlay(Ellipse().stroke(Palette.ink.opacity(0.5), lineWidth: 1))
            Rectangle().fill(Palette.woodDark).frame(width: 10, height: 18)
        }
    }
}

// MARK: - Lantern / lamp

struct Lantern: View {
    var body: some View {
        VStack(spacing: 0) {
            Capsule().fill(Palette.ink).frame(width: 3, height: 10)
            RoundedRectangle(cornerRadius: 6).fill(Palette.gold.opacity(0.9)).frame(width: 18, height: 22)
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Palette.ink.opacity(0.6), lineWidth: 1))
        }
    }
}

// MARK: - Wanted poster on the wall

struct WantedPoster: View {
    var body: some View {
        VStack(spacing: 3) {
            Text("WANTED").font(.system(size: 9, weight: .bold, design: .serif)).foregroundStyle(Palette.ink)
            Circle().fill(Palette.woodLight).frame(width: 26, height: 26)
            Text("$50").font(.system(size: 9, weight: .bold, design: .serif)).foregroundStyle(Palette.ink)
        }
        .padding(6)
        .background(Palette.cream)
        .overlay(Rectangle().stroke(Palette.ink.opacity(0.4), lineWidth: 1))
    }
}

// MARK: - Saloon doors (swinging)

struct SaloonDoors: View {
    var body: some View {
        HStack(spacing: 4) {
            DoorPanel()
            DoorPanel()
        }
        .frame(width: 74, height: 60)
    }
    struct DoorPanel: View {
        var body: some View {
            ZStack {
                Palette.woodLight
                VStack(spacing: 4) {
                    ForEach(0..<4, id: \.self) { _ in
                        Rectangle().fill(Palette.woodDark.opacity(0.6)).frame(height: 3)
                    }
                }
            }
            .frame(width: 34, height: 56)
            .overlay(Rectangle().stroke(Palette.ink.opacity(0.5), lineWidth: 1))
        }
    }
}

// MARK: - Customer character (cowboy / prospector / outlaw)



// MARK: - Order bubble above a customer

struct OrderBubble: View {
    var item: MenuItem
    var body: some View {
        VStack(spacing: 2) {
            Text(item.name)
                .font(.system(size: 11, weight: .bold, design: .serif))
                .foregroundStyle(Palette.ink)
            Text(item.isFood ? "🍖 food" : "🍺 drink")
                .font(.system(size: 9, design: .serif))
                .foregroundStyle(Palette.ink.opacity(0.7))
        }
        .padding(.horizontal, 10).padding(.vertical, 5)
        .background(
            LinearGradient(colors: [Palette.cream, Palette.cream.opacity(0.9)], 
                         startPoint: .top, endPoint: .bottom)
        )
        .overlay(
            Capsule().stroke(Palette.woodDark.opacity(0.6), lineWidth: 1.5)
        )
        .clipShape(Capsule())
        .shadow(color: Palette.ink.opacity(0.2), radius: 2, x: 0, y: 1)
    }
}
