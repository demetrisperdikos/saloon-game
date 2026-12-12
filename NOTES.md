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
- Lighting: ambient 200 + directional sun 500
- SceneKit view syncs pieces and customers via updateUIView
- All 3D models loaded from App/Models/*.usdz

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
- Fixed handleTap logic: added occupied cell check before placement
- Fixed staff lookup using game.staff(with:) method for bartender and pianoplayer
- SceneKit view syncs pieces and customers via updateUIView
- Camera positioned at (0, 6, 10) looking at (0, 1, 0) with FOV 60
- Lighting: ambient 200 + directional sun 500
- All 3D models loaded from App/Models/*.usdz (room, floor, furniture, customers, staff)
- Interactive 3D scene with tap-to-place furniture and orbit/zoom camera control
- Added model scaling to fit grid cells (customers normalized to 1 metre tall)
- Customer nodes added to 3D scene via syncCustomers in updateUIView
- Reduced customer row height to 140pt to make 3D scene more dominant
- SceneKit view height increased to 420pt as the dominant visual element

## Not done yet
- furn-table model: legs are floating/disconnected from the tabletop. The blender tool refuses to rebuild it (same call repeated). Blocked on a different approach to build a connected table.ected pedestal table.