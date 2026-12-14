import SwiftUI
import SwiftData

@main
struct SolarClimateApp: App {
    // lieu partage par tous les onglets
    @State private var lieu = LieuSelectionne()
    
    // F3 utilise la production de F2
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
