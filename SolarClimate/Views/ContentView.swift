import SwiftUI

enum Onglet: Hashable {
    case rechauffement, production, rentabilite, feux
}

struct ContentView: View {
    @Environment(LieuSelectionne.self) private var lieu
    @State private var onglet: Onglet = .rechauffement

    var body: some View {
        @Bindable var lieu = lieu

        TabView(selection: $onglet) {
            Tab("Réchauffement", systemImage: "thermometer.medium", value: .rechauffement) {
                RechauffementView()
            }
            Tab("Production", systemImage: "sun.max", value: .production) {
                ProductionView()
            }
            Tab("Rentabilité", systemImage: "eurosign.circle", value: .rentabilite) {
                RentabiliteView()
            }
            Tab("Feux", systemImage: "flame", value: .feux) {
                FeuxView()
            }
        }
        .sheet(isPresented: $lieu.montrerChoix) {
            ChoixLieuView()
        }
        .sheet(isPresented: $lieu.montrerMenu) {
            MenuView()
        }
    }
}

#Preview {
    ContentView()
        .environment(LieuSelectionne())
        .modelContainer(for: Favori.self, inMemory: true)
}
