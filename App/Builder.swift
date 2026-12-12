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
            // Starter saloon so the first launch already looks like a real room
            pieces = [
                PlacedPiece(kind: "floor", gx: 3, gz: 2, turn: 0),
                PlacedPiece(kind: "floor", gx: 4, gz: 2, turn: 0),
                PlacedPiece(kind: "floor", gx: 3, gz: 3, turn: 0),
                PlacedPiece(kind: "floor", gx: 4, gz: 3, turn: 0),
                PlacedPiece(kind: "bar", gx: 3, gz: 2, turn: 0),
                PlacedPiece(kind: "stool", gx: 3, gz: 3, turn: 0),
                PlacedPiece(kind: "stool", gx: 4, gz: 3, turn: 0),
            ]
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
}