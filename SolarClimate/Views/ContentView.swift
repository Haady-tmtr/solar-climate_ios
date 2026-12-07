import SwiftUI

enum Onglet: Hashable {
    case rechauffement, production, rentabilite, feux
}

struct ContentView: View {
    @State private var onglet: Onglet = .rechauffement

    var body: some View {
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
    }
}

#Preview {
    ContentView()
        .environment(LieuSelectionne())
}
