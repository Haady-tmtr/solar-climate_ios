import SwiftUI

enum Onglet: Hashable {
    case rechauffement, production, rentabilite, feux
}

struct ContentView: View {
    @Environment(LieuSelectionne.self) private var lieu
    @State private var onglet: Onglet = .rechauffement

    // dernier lieu choisi, retenu entre deux lancements (comme l'exemple AppStorage1)
    @AppStorage("dernierNom") private var dernierNom = ""
    @AppStorage("derniereLatitude") private var derniereLatitude = 0.0
    @AppStorage("derniereLongitude") private var derniereLongitude = 0.0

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
        // au lancement : on reprend le dernier lieu
        .onAppear {
            if !dernierNom.isEmpty && !lieu.estChoisi {
                lieu.choisir(nom: dernierNom, latitude: derniereLatitude, longitude: derniereLongitude)
            }
        }
        // a chaque changement de lieu : on l'enregistre
        .onChange(of: lieu.cle) {
            if let nom = lieu.nom, let latitude = lieu.latitude, let longitude = lieu.longitude {
                dernierNom = nom
                derniereLatitude = latitude
                derniereLongitude = longitude
            }
        }
    }
}

#Preview {
    ContentView()
        .environment(LieuSelectionne())
        .modelContainer(for: Favori.self, inMemory: true)
}
