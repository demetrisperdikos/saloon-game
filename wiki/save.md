status: building

# Save progress
GameState.swift encodes SaloonState to JSON in UserDefaults ("saloon.save").
Saved on every money/staff/upgrade change and on app background. Loaded at launch in
SaloonApp.swift.