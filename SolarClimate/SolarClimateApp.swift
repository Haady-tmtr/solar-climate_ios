import SwiftUI
import SwiftData

@main
struct SolarClimateApp: App {
    // le lieu est partage par tous les onglets
    @State private var lieu = LieuSelectionne()
    
    // Les vues F2 et F3 se parlent
    @State private var productionVM = ProductionViewModel()
    @State private var rentabiliteVM = RentabiliteViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(lieu)
                .environment(productionVM)
                .environment(rentabiliteVM)
        }
        .modelContainer(for: Favori.self)
    }
}
