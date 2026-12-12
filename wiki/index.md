# Project map

_Written by capyHub from the actual files after every change. Do not edit: it is rebuilt._

## Files

- `App/AchievementsView.swift` (58 lines) — defines: AchievementsView, statRow — notes: [[bugs]]
- `App/Assets.xcassets/AppIcon.appiconset/Contents.json` (15 lines)
- `App/Assets.xcassets/Contents.json` (7 lines)
- `App/Builder.swift` (176 lines) — defines: PlacedPiece, BuildItem, BuilderState, occupied, stackCount, canPlace, place, placeAndCharge, deductPrice, isStackable, removeAt, save, rotate, starterSaloon — notes: [[bugs]]
- `App/GameState.swift` (423 lines) — defines: GameEvent, ActiveEvent, GameState, startTimer, tick, spawnCustomer, serviceSpeed, decorPatienceBonus, serveCustomer, staff, hire, train, payWages, upgrade — notes: [[bugs]] [[saloon-sim]] [[save]]
- `App/Models.swift` (206 lines) — defines: CustomerType, MenuItem, StaffRole, StaffMember, Customer, SaloonState, unlockedAchievements, allAchievements, nextAchievementStep — notes: [[bugs]] [[saloon-sim]]
- `App/SaloonApp.swift` (83 lines) — defines: SaloonApp, ContentView, tabButton — notes: [[bugs]] [[save]]
- `App/SaloonArt.swift` (249 lines) — defines: Palette, PlankFloor, LogWall, BarCounter, BottleShelf, Bottle, Piano, CardTable, Lantern, WantedPoster, SaloonDoors, DoorPanel, OrderBubble — notes: [[bugs]]
- `App/SaloonScene3D.swift` (388 lines) — defines: SaloonScene3D, SceneKitView, makeUIView, updateUIView, syncPieces, modelFor, addStaffNode, syncCustomers, customerNode, makeCoordinator, Coordinator, handleTap, showHighlight — notes: [[bugs]] [[style-polish]]
- `App/SaloonView.swift` (329 lines) — defines: SaloonView, eventBanner, iconName, CustomerAtBar, Customer3DModel, SceneKitCustomerView, makeUIView, updateUIView, makeCoordinator, Coordinator — notes: [[bugs]] [[events]] [[saloon-sim]]
- `App/ShopView.swift` (111 lines) — defines: ShopView, upgradeRow — notes: [[bugs]] [[saloon-sim]] [[shop]]
- `App/StaffView.swift` (120 lines) — defines: StaffView, staffRow, hireRow — notes: [[bugs]] [[saloon-sim]] [[staff]]
- `App/Widgets.swift` (350 lines) — defines: WoodPanel, CoinBadge, CustomerArt, Triangle, PatienceBar, barColor, SaloonButton, TabButton, AchievementBadge, iconForAchievement, DecorItem, iconForDecor, StaffArt, roleColor — notes: [[bugs]] [[style-polish]]
- `preview/index.html` (1 lines)
- `preview/log.txt` (0 lines)
- `project.yml` (24 lines)
- `README.md` (3 lines)

Assets: App/Assets.xcassets/AppIcon.appiconset/ 1 files, App/Models/ 24 files, models_preview/ 51 files, preview/ 3 files

## Notes

- [[bugs]] — Bugs
- [[events]] (done) — Events
- [[saloon-sim]] (done) — Saloon sim core
- [[save]] (done) — Save progress
- [[shop]] (done) — Shop: upgrades, rooms, recipes
- [[staff]] (done) — Staff & hiring
- [[style-polish]] (done) — Style polish (this session)
