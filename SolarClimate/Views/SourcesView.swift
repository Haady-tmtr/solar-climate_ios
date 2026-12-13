import SwiftUI

// Les sources des donnees utilisees par l'application
struct SourcesView: View {
    var body: some View {
        List {
            Section("Climat et ensoleillement (F1, F2)") {
                Text("NASA POWER : température à 2 m (T2M), moyennes annuelles depuis 1981 (F1), et ensoleillement (ALLSKY_SFC_SW_DWN), moyennes mensuelles 2001-2025 (F2).")
                Link("power.larc.nasa.gov", destination: URL(string: "https://power.larc.nasa.gov")!)
            }
            Section("Prix de l'électricité (F3)") {
                Text("CRE : tarifs réglementés de vente de l'électricité.")
                Link("cre.fr", destination: URL(string: "https://www.cre.fr")!)
                
                Link("Data Gouv", destination: URL(string:"https://www.data.gouv.fr/datasets/historique-des-tarifs-reglementes-de-vente-delectricite-pour-les-consommateurs-residentiels?resource_id=c13d05e5-9e55-4d03-bf7e-042a2ade7e49")!)
                
                Link("Dégradation des panneaux & Durée de vie", destination: URL(string:"https://www.photovoltaique.info/fr/realiser-une-installation/choix-du-materiel/caracteristiques-des-panneaux-photovoltaiques/performance-des-modules-photovoltaiques/duree-de-vie-des-modules/ ")!)
                
                Link("Référence d'autoconsommation", destination: URL(string:"https://evaluer-mon-devis.photovoltaique.info/?trk=public_post_comment-text")!)
                
                Link("Grille d'interpolation", destination: URL(string:"https://www.quelleenergie.fr/economies-energie/panneaux-solaires-photovoltaiques/prix-economies")!)
                
                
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
