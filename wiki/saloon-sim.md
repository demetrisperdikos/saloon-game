status: done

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

## Visual polish (this session)
- SaloonScene3D.syncCustomers: customers walk from door to bar slot (SCNAction.move, 1.5s),
  re-target smoothly when slots change; event effects on the customer node (barFight jitter,
  cardGame lean, sheriff turn).
- SaloonView: gold milestone celebration banner fires from game.message via .onChange
  ("making a name for itself"), auto-dismisses after 3s.