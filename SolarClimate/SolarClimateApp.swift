import SwiftUI
import SwiftData

@main
struct SolarClimateApp: App {
    // le lieu est partage par tous les onglets
    @State private var lieu = LieuSelectionne()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(lieu)
        }
        .modelContainer(for: Favori.self)
    }
}
