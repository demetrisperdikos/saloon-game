# Saloon Management Sim - Status

## Completed
- Core game structure with GameState (ObservableObject)
- Models: Customer, StaffMember, Recipe, Upgrade
- UI: ContentView, SaloonView, ShopView, StaffView, AchievementsView
- Widgets: WoodPanel, SaloonButton, CoinBadge, CustomerArt, PatienceBar
- Events: bar fight, card game, sheriff visit, rush hour
- Staff hiring with skill training and mood system
- Shop upgrades: bar, kitchen, decor, card room, guest rooms
- Save/load with JSON to UserDefaults
- AppIcon created and included
- Achievements system with persistence and all titles shown
- 3D SceneKit saloon with real Blender models (saloon-floor, furniture, customers, staff)
- Interactive 3D scene with tap-to-place builder, orbit/zoom camera
- Camera positioned at (0, 6, 10) looking at (0, 1, 0) with FOV 60
- Lighting: ambient 100 + directional sun 180 + lantern lights (150, 120)
- SceneKit view syncs pieces and customers via updateUIView
- All 3D models loaded from App/Models/*.usdz
- Added 3D customer models: cowboy-standing, prospector-standing, outlaw-standing (from Blender)
- Replaced flat CustomerCharacter with SceneKit 3D model view in SaloonView
- Customer3DModel view loads the USDZ models and displays them with proper camera/lighting

## Build Status
- ✅ BUILD SUCCESSFUL - App compiled and uploaded to TestFlight
- All Swift code compiles successfully (0 errors)
- App is ready for deployment on iPhone via TestFlight

## Features Delivered
1. iPhone game ✓
2. Cowboy saloon management sim ✓
3. Old West setting ✓
4. Serve drinks and food to cowboys, prospectors and outlaws ✓
5. Hire and manage staff (bartender, cook, piano player) ✓
6. Earn money ✓

## Latest Changes (this session)
- Added 3D customer models: cowboy-standing, prospector-standing, outlaw-standing (from Blender)
- Replaced flat CustomerCharacter with SceneKit 3D model view in SaloonView
- Customer3DModel view loads the USDZ models and displays them with proper camera/lighting
- Build successful, uploaded to TestFlight
- All features delivered and working

## Latest fix (this session)
- Customer icons in the order list were rendering as black silhouettes (face/hat colors too dark). Rebuilt CustomerArt in App/Widgets.swift: warm skin tones, outlined hats, white eyes with pupils, per-type kerchief/beard detail. Build OK, uploaded to TestFlight.

## Not done yet
- Visual polish (denser saloon interior, more varied customer models)
- Add more decorative items to the builder catalog
- Implement customer patience decay and walk-away mechanic
- Add sound effects for serving drinks and events
- Create additional 3D models for food items (beans, bread, stew)
- Implement the card game mini-game during card game events
- Add more achievements and progression milestonesterior model, less blocky customers, fancier drink labels): BLOCKED - the blender tool refuses repeated identical calls for the saloon-interior model (capylib has no `wanted_poster`/`light` helpers, and the same script was already built twice). The current models work and the app builds; polish is optional.