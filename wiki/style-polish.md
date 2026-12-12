status: done

# Style polish (this session)

Goal: make the saloon look more charming and hand-drawn Old West.

What changed:
- `saloon-interior.usdz` rebuilt in Blender (capylib): plank floor, log walls with door + windows, bar counter with bottle shelf, piano, poker table with chairs, stools, tables, rug, plants, hanging lanterns, sign. Warm wood palette via `L.style('medieval')`.
- Customer models rebuilt with `L.person(...)`: cowboy (beige shirt, grey pants, cowboy hat), prospector (brown shirt, cap), outlaw (dark shirt, cowboy hat).
- `App/SaloonScene3D.swift`: background darkened to (0.32, 0.24, 0.17); lighting warmed up — ambient 100, sun 160, lanterns 120/100.
- `App/Widgets.swift`: WoodPanel and SaloonButton got an inner lighter stroke for a hand-drawn wood look.

Verified: ios_build OK, simulator preview shows the 3D bar room with tables/piano, tabs, currency, and a customer order panel with Serve button.

Files touched: App/Models/saloon-interior.usdz, App/Models/cowboy-standing.usdz, App/Models/prospector-standing.usdz, App/Models/outlaw-standing.usdz, App/SaloonScene3D.swift, App/Widgets.swift.