status: building

# Saloon sim core
The game loop lives in App/GameState.swift (ObservableObject). A 0.5s Timer ticks:
spawn customers (based on reputation), decay patience, serve orders (speed from staff),
pay money+tips, fire random events (bar fight, card game, sheriff, rush).

- Models.swift: CustomerType (cowboy/prospector/outlaw), MenuItem (drink/food, price, unlock),
  StaffRole (bartender/cook/piano), SaloonState (upgrades, rooms, reputation).
- SaloonView.swift: floor with customer slots, tap customer to serve, event banner.
- StaffView.swift: hire staff with wages. ShopView.swift: upgrades/rooms/recipes.
- Save: JSON to UserDefaults key "saloon.save" on every change.

Tricky: keep files under 300 lines; split views.