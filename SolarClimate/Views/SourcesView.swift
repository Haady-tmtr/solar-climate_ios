import SwiftUI

// Les sources des donnees utilisees par l'application
struct SourcesView: View {
    var body: some View {
        List {
            Section("Climat et ensoleillement (F1, F2)") {
                Text("NASA POWER : température à 2 m (T2M) et ensoleillement (ALLSKY_SFC_SW_DWN), données mensuelles depuis 1981.")
                Link("power.larc.nasa.gov", destination: URL(string: "https://power.larc.nasa.gov")!)
            }
            Section("Prix de l'électricité (F3)") {
                Text("CRE : tarifs réglementés de vente de l'électricité.")
                Link("cre.fr", destination: URL(string: "https://www.cre.fr")!)
            }
            Section("Feux (F4)") {
                Text("NASA FIRMS : feux détectés par satellite.")
                Link("firms.modaps.eosdis.nasa.gov", destination: URL(string: "https://firms.modaps.eosdis.nasa.gov")!)
            }
            Section("Cartes et recherche de lieux") {
                Text("Apple Plans (MapKit).")
            }
        }
        .navigationTitle("Sources")
    }
}

#Preview {
    NavigationStack {
        SourcesView()
    }
}
