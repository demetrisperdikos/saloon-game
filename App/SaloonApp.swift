import SwiftUI

@main
struct SaloonApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    var body: some View {
        Text("Saloon")
            .font(.largeTitle)
            .padding()
    }
}
