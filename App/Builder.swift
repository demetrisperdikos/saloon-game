import SwiftUI

/// One placed piece on the build grid.
struct PlacedPiece: Codable, Identifiable {
    var id = UUID()
    var kind: String      // "floor", "wall", "door", "window", "stairs", "bar", "table", "chair", "stool", "piano", "poker", "shelf", "bench", "lamp", "plant"
    var gx: Int           // grid column
    var gz: Int           // grid row
    var turn: Int = 0     // 0, 90, 180, 270 degrees
}

/// What the player can build, with price and grid footprint.
struct BuildItem: Identifiable {
    var id: String { kind }
    let kind: String
    let label: String
    let price: Double
    let w: Int            // footprint width in cells
    let d: Int            // footprint depth in cells
    let model: String     // usdz name
    let stackable: Bool   // walls/floors can sit on top of others
}

let buildCatalog: [BuildItem] = [
    BuildItem(kind: "floor",  label: "Floor",      price: 5,  w: 1, d: 1, model: "piece-floor",     stackable: true),
    BuildItem(kind: "wall",   label: "Wall",       price: 8,  w: 1, d: 1, model: "piece-wall",      stackable: true),
    BuildItem(kind: "door",   label: "Door",       price: 15, w: 1, d: 1, model: "piece-door",      stackable: true),
    BuildItem(kind: "window", label: "Window",     price: 12, w: 1, d: 1, model: "piece-window",    stackable: true),
    BuildItem(kind: "stairs", label: "Stairs",     price: 10, w: 1, d: 1, model: "piece-stairs",    stackable: false),
    BuildItem(kind: "bar",    label: "Bar",        price: 40, w: 2, d: 1, model: "furn-bar-counter", stackable: false),
    BuildItem(kind: "table",  label: "Table",      price: 20, w: 1, d: 1, model: "furn-table",      stackable: false),
    BuildItem(kind: "chair",  label: "Chair",      price: 8,  w: 1, d: 1, model: "furn-chair",      stackable: false),
    BuildItem(kind: "stool",  label: "Stool",      price: 6,  w: 1, d: 1, model: "furn-stool",      stackable: false),
    BuildItem(kind: "piano",  label: "Piano",      price: 60, w: 1, d: 1, model: "furn-piano",      stackable: false),
    BuildItem(kind: "poker",  label: "Poker Table", price: 35, w: 1, d: 1, model: "furn-poker-table", stackable: false),
    BuildItem(kind: "shelf",  label: "Shelf",      price: 30, w: 1, d: 1, model: "furn-shelf",      stackable: false),
    BuildItem(kind: "bench",  label: "Bench",      price: 15, w: 1, d: 1, model: "furn-bench",      stackable: false),
    BuildItem(kind: "lamp",   label: "Lamp",       price: 10, w: 1, d: 1, model: "furn-lamp",       stackable: true),
    BuildItem(kind: "plant",  label: "Plant",      price: 8,  w: 1, d: 1, model: "furn-plant",      stackable: false),
    BuildItem(kind: "rug",    label: "Rug",        price: 12, w: 2, d: 1, model: "furn-rug",        stackable: true),
    BuildItem(kind: "poster", label: "Wanted Poster", price: 6, w: 1, d: 1, model: "furn-wanted-poster", stackable: true),
]

/// The builder state: grid of placed pieces + selected tool.
final class BuilderState: ObservableObject {
    static let gridW = 8
    static let gridD = 6

    @Published var pieces: [PlacedPiece] = []

    init() {
        // Load saved layout on first launch
        if let data = UserDefaults.standard.data(forKey: "saloonPieces"),
           let saved = try? JSONDecoder().decode([PlacedPiece].self, from: data) {
            pieces = saved
        } else {
            // Starter saloon: a full 8×6 room so the first launch already looks like a real place
            pieces = BuilderState.starterSaloon()
        }
    }
    @Published var selected: String = "floor"
    @Published var turn: Int = 0

    /// Is this cell free for a non-stackable piece?
    func occupied(gx: Int, gz: Int) -> Bool {
        pieces.contains { $0.gx == gx && $0.gz == gz && !isStackable($0.kind) }
    }

    func stackCount(gx: Int, gz: Int) -> Int {
        pieces.filter { $0.gx == gx && $0.gz == gz }.count
    }

    func canPlace(gx: Int, gz: Int) -> Bool {
        guard gx >= 0, gx < BuilderState.gridW, gz >= 0, gz < BuilderState.gridD else { return false }
        let item = buildCatalog.first { $0.kind == selected } ?? buildCatalog[0]
        if item.stackable { return true }
        return !occupied(gx: gx, gz: gz)
    }

    func place(gx: Int, gz: Int, money: Double) -> Bool {
        let item = buildCatalog.first { $0.kind == selected } ?? buildCatalog[0]
        guard canPlace(gx: gx, gz: gz), money >= item.price else { return false }
        pieces.append(PlacedPiece(kind: item.kind, gx: gx, gz: gz, turn: turn))
        save()
        return true
    }
    
    /// Place with explicit money deduction (for Coordinator tap handler)
    func placeAndCharge(gx: Int, gz: Int, money: Double) -> Bool {
        let item = buildCatalog.first { $0.kind == selected } ?? buildCatalog[0]
        guard canPlace(gx: gx, gz: gz), money >= item.price else { return false }
        pieces.append(PlacedPiece(kind: item.kind, gx: gx, gz: gz, turn: turn))
        save()
        return true
    }

    /// Deduct the price of the selected piece from the given money value.
    func deductPrice(_ money: Double) -> Double {
        let item = buildCatalog.first { $0.kind == selected } ?? buildCatalog[0]
        return money - item.price
    }

    /// Helper: is this piece kind stackable?
    func isStackable(_ kind: String) -> Bool {
        return buildCatalog.first { $0.kind == kind }?.stackable ?? false
    }

    func removeAt(gx: Int, gz: Int) {
        // remove the topmost piece at this cell
        if let idx = pieces.lastIndex(where: { $0.gx == gx && $0.gz == gz }) {
            pieces.remove(at: idx)
            save()
        }
    }

    /// Persist the layout to UserDefaults so it survives app restarts.
    func save() {
        if let data = try? JSONEncoder().encode(pieces) {
            UserDefaults.standard.set(data, forKey: "saloonPieces")
        }
    }

    func rotate() {
        turn = (turn + 90) % 360
    }

    /// A complete starter saloon: floor everywhere, walls around the edges,
    /// a door, windows, the bar with stools, tables, chairs, piano, poker
    /// table, shelves, lamps, plants, rug and a wanted poster.
    static func starterSaloon() -> [PlacedPiece] {
        var p = [PlacedPiece]()
        // Floor: every cell
        for gx in 0..<gridW {
            for gz in 0..<gridD {
                p.append(PlacedPiece(kind: "floor", gx: gx, gz: gz, turn: 0))
            }
        }
        // Walls: back row (z=0) and side columns
        for gx in 0..<gridW { p.append(PlacedPiece(kind: "wall", gx: gx, gz: 0, turn: 0)) }
        for gz in 1..<gridD { p.append(PlacedPiece(kind: "wall", gx: 0, gz: gz, turn: 90)) }
        for gz in 1..<gridD { p.append(PlacedPiece(kind: "wall", gx: gridW - 1, gz: gz, turn: 270)) }
        // Door in the front wall (z = gridD-1), centre
        p.append(PlacedPiece(kind: "door", gx: 4, gz: gridD - 1, turn: 0))
        // Windows on the back wall
        p.append(PlacedPiece(kind: "window", gx: 2, gz: 0, turn: 0))
        p.append(PlacedPiece(kind: "window", gx: 6, gz: 0, turn: 0))
        // Bar counter along the back, with stools in front
        p.append(PlacedPiece(kind: "bar", gx: 3, gz: 1, turn: 0))
        p.append(PlacedPiece(kind: "bar", gx: 4, gz: 1, turn: 0))
        p.append(PlacedPiece(kind: "stool", gx: 3, gz: 2, turn: 0))
        p.append(PlacedPiece(kind: "stool", gx: 4, gz: 2, turn: 0))
        p.append(PlacedPiece(kind: "stool", gx: 5, gz: 2, turn: 0))
        // Shelf behind the bar
        p.append(PlacedPiece(kind: "shelf", gx: 3, gz: 0, turn: 0))
        p.append(PlacedPiece(kind: "shelf", gx: 4, gz: 0, turn: 0))
        // Piano in the corner
        p.append(PlacedPiece(kind: "piano", gx: 7, gz: 1, turn: 270))
        // Poker table with chairs
        p.append(PlacedPiece(kind: "poker", gx: 2, gz: 4, turn: 0))
        p.append(PlacedPiece(kind: "chair", gx: 1, gz: 4, turn: 90))
        p.append(PlacedPiece(kind: "chair", gx: 3, gz: 4, turn: 270))
        // Dining tables with chairs
        p.append(PlacedPiece(kind: "table", gx: 5, gz: 4, turn: 0))
        p.append(PlacedPiece(kind: "chair", gx: 5, gz: 3, turn: 0))
        p.append(PlacedPiece(kind: "chair", gx: 5, gz: 5, turn: 180))
        // Rug, lamps, plants, poster
        p.append(PlacedPiece(kind: "rug", gx: 3, gz: 3, turn: 0))
        p.append(PlacedPiece(kind: "rug", gx: 4, gz: 3, turn: 0))
        p.append(PlacedPiece(kind: "lamp", gx: 1, gz: 2, turn: 0))
        p.append(PlacedPiece(kind: "lamp", gx: 6, gz: 2, turn: 0))
        p.append(PlacedPiece(kind: "plant", gx: 0, gz: 5, turn: 0))
        p.append(PlacedPiece(kind: "plant", gx: 7, gz: 5, turn: 0))
        p.append(PlacedPiece(kind: "poster", gx: 1, gz: 0, turn: 0))
        return p
    }
}