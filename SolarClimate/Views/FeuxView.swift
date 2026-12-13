import SwiftUI

// F4 : les feux detectes par satellite autour du lieu
struct FeuxView: View {
    @Environment(LieuSelectionne.self) private var lieu
    @State private var viewModel = FeuxViewModel()
    // .regular sur iPad (ecran large), .compact sur iPhone
    @Environment(\.horizontalSizeClass) private var tailleEcran

    var body: some View {
        NavigationStack {
            Group {
                if lieu.estChoisi {
                    ScrollView {
                        VStack(spacing: 16) {
                            reglages
                            content
                        }
                        .padding()
                    }
                    .background(Color(.systemGroupedBackground))
                } else {
                    AucunLieuView()
                }
            }
            .navigationTitle("Feux")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { BoutonMenu() }
                ToolbarItem(placement: .topBarTrailing) { BoutonLieu() }
            }
        }
        // se relance a chaque changement de lieu
        .task(id: lieu.cle) {
            await charger()
        }
    }

    private func charger() async {
        if let latitude = lieu.latitude, let longitude = lieu.longitude {
            await viewModel.load(latitude: latitude, longitude: longitude)
        }
    }

    // periode et rayon choisis par l'utilisateur
    private var reglages: some View {
        @Bindable var vm = viewModel

        return ChartCard(title: "Recherche") {
            DatePicker("Du", selection: $vm.debut, in: ...Date(), displayedComponents: .date)
            DatePicker("Au", selection: $vm.fin, in: ...Date(), displayedComponents: .date)

            Picker("Rayon", selection: $vm.rayonKm) {
                Text("10 km").tag(10.0)
                Text("25 km").tag(25.0)
                Text("50 km").tag(50.0)
                Text("100 km").tag(100.0)
            }
            .pickerStyle(.segmented)

            Button {
                Task { await charger() }
            } label: {
                Label("Rechercher les feux", systemImage: "magnifyingglass")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
        }
    }

    // les differents etats (comme PostsListView dans le cours)
    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView("Chargement des détections…")
                .padding(.top, 40)
        case .failed(let message):
            ContentUnavailableView {
                Label("Impossible de charger", systemImage: "wifi.exclamationmark")
            } description: {
                Text(message)
            } actions: {
                Button("Réessayer") { Task { await charger() } }
            }
        case .loaded(let resultat):
            resultatView(resultat)
        }
    }

    private func resultatView(_ resultat: ResultatFeux) -> some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                KPI(title: "détections", value: "\(resultat.resume.nombre)")
                KPI(title: "jour le plus actif (\(resultat.resume.nombreJourLePlusActif))", value: jourLePlusActif(resultat.resume))
                KPI(title: "feu le plus fort", value: feuLePlusFort(resultat.resume))
            }

            if resultat.resume.nombre == 0 {
                Text("Aucun feu détecté sur cette période dans un rayon de \(Int(viewModel.rayonKm)) km.")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(.background, in: .rect(cornerRadius: 16))
            }

            ChartCard(title: "Carte des détections") {
                if let latitude = lieu.latitude, let longitude = lieu.longitude {
                    CarteFeux(detections: resultat.detectionsAffichees,
                              latitude: latitude, longitude: longitude,
                              rayonKm: viewModel.rayonKm,
                              hauteur: tailleEcran == .regular ? 550 : 300)
                }
                if resultat.detections.count > resultat.detectionsAffichees.count {
                    Text("Seules les \(resultat.detectionsAffichees.count) détections les plus fortes sont affichées.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            // demande par l'enonce : une detection n'est pas un incendie
            Label("Une détection est un pixel chaud vu par le satellite, pas un incendie : un même feu peut donner des dizaines de détections.",
                  systemImage: "info.circle")
                .font(.footnote)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(.background, in: .rect(cornerRadius: 16))

            Text("Source : NASA FIRMS, satellite VIIRS NOAA-20 (archive SP puis quasi temps réel NRT). Le nombre affiché est un minimum : un seul satellite est utilisé.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // ex : "14 août"
    private func jourLePlusActif(_ resume: ResumeFeux) -> String {
        if let jour = resume.jourLePlusActif {
            // les jours FIRMS sont en UTC
            var format = Date.FormatStyle(timeZone: TimeZone(identifier: "UTC")!)
            format = format.day().month(.abbreviated)
            return jour.formatted(format)
        }
        return "-"
    }

    // ex : "85 MW"
    private func feuLePlusFort(_ resume: ResumeFeux) -> String {
        if let feu = resume.feuLePlusFort {
            return "\(feu.frp.formatted(.number.precision(.fractionLength(0)))) MW"
        }
        return "-"
    }
}

#Preview {
    let lieu = LieuSelectionne()
    lieu.nom = "Marseille"
    lieu.latitude = 43.30
    lieu.longitude = 5.37
    return FeuxView()
        .environment(lieu)
}
