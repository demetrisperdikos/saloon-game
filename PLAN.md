# Saloon Keeper — cowboy saloon management sim (iPhone, SwiftUI)

## Requirements (must all be delivered)
1. iPhone game — SwiftUI app, iOS 17+, portrait, TestFlight via ios_build.
2. Cowboy saloon management sim — real-time sim loop (Timer tick), customers, staff, money.
3. Old West setting — sepia/wood UI, hand-drawn style shapes, western names & copy.
4. Serve drinks and food to cowboys, prospectors and outlaws — 3 customer types, each orders
   drinks/food items; serving earns money + tips.
5. Hire and manage staff (bartender, cook, piano player) — hire panel with wages, each has an
   effect: bartender speeds drink service, cook unlocks/speeds food, piano player raises
   patience and tips.
6. Earn money — cash currency; spend on staff, upgrades (bar, kitchen, piano, decor), rooms
   (card room unlocks card-game events; guest rooms raise capacity).

## Extra content (depth)
- Events: bar fights (outlaws brawl, need bartender), card games (card room), sheriff visits
  (outlaws must leave or you pay a fine), rush hour.
- Unlockable recipes: menu grows as you upgrade kitchen / earn reputation.
- Progression: reputation levels unlock customer types and rooms.
- Save progress: GameState encoded to JSON in UserDefaults, saved on every change + background.

## Core mechanic (real, not fake)
A real simulation tick (0.5 s Timer): customers spawn based on reputation, pick an order from
the unlocked menu, wait with patience (boosted by piano player), get served by staff (service
speed depends on bartender/cook skill), pay price + tip. Money accumulates and is spent in the
Shop and Staff tabs. Events fire on a timer with real effects on state.

## Files
- App/SaloonApp.swift — entry, loads saved game.
- App/Models.swift — Customer, MenuItem, StaffMember, SaloonState structs + enums.
- App/GameState.swift — ObservableObject: tick loop, spawn/serve logic, events, save/load.
- App/SaloonView.swift — main floor: customer slots, tap-to-serve, event banner.
- App/StaffView.swift — hire/manage staff.
- App/ShopView.swift — upgrades, rooms, recipes.
- App/Widgets.swift — shared hand-drawn style components (wood panel, coin, customer art).

## Proof it works
ios_build compiles on the Mac and ships to TestFlight. Fix every compiler error each round.