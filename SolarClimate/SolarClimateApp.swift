import SwiftUI

@main
struct SolarClimateApp: App {
    /// Lieu partagé par les 4 onglets (injecté dans l'environnement).
    @State private var lieu = LieuSelectionne()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(lieu)
        }
    }
}
