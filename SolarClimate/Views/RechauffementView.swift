import SwiftUI

// F1 : de combien le lieu s'est-il rechauffe depuis 1981 ?
struct RechauffementView: View {
    @Environment(LieuSelectionne.self) private var lieu
    @State private var viewModel = RechauffementViewModel()
    // .regular sur iPad (ecran large), .compact sur iPhone
    @Environment(\.horizontalSizeClass) private var tailleEcran
    // retenu entre deux lancements (comme l'exemple AppStorage1)
    @AppStorage("affichageF1") private var affichage = "Graphique"

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Réchauffement")
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) { BoutonMenu() }
                    ToolbarItem(placement: .topBarTrailing) { BoutonLieu() }
                }
        }
        // se relance a chaque changement de lieu (comme .task(id:) dans le cours)
        .task(id: lieu.cle) {
            await charger()
        }
    }

    private func charger() async {
        if let latitude = lieu.latitude, let longitude = lieu.longitude {
            await viewModel.load(latitude: latitude, longitude: longitude)
        }
    }

    // les differents etats de l'ecran (comme PostsListView dans le cours)
    @ViewBuilder
    private var content: some View {
        if !lieu.estChoisi {
            AucunLieuView()
        } else {
            switch viewModel.state {
            case .idle, .loading:
                ProgressView("Chargement…")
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
    }

    private func resultatView(_ resultat: ResultatRechauffement) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                kpis(resultat)

                // la reponse a la question en une phrase
                Text(phrase(resultat))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(.background, in: .rect(cornerRadius: 16))

                if tailleEcran == .regular {
                    // iPad : le graphique et les cartes cote a cote
                    HStack(alignment: .top, spacing: 16) {
                        ChartCard(title: "Température moyenne par année") {
                            GraphiqueTemperatures(annees: resultat.annees, moyenne: resultat.moyenne)
                        }
                        CartesTemperatures(annees: resultat.annees, moyenne: resultat.moyenne)
                    }
                } else {
                    // iPhone : un bouton pour passer de l'un a l'autre
                    Picker("Affichage", selection: $affichage) {
                        Text("Graphique").tag("Graphique")
                        Text("Cartes").tag("Cartes")
                    }
                    .pickerStyle(.segmented)

                    if affichage == "Graphique" {
                        ChartCard(title: "Température moyenne par année") {
                            GraphiqueTemperatures(annees: resultat.annees, moyenne: resultat.moyenne)
                        }
                    } else {
                        CartesTemperatures(annees: resultat.annees, moyenne: resultat.moyenne)
                    }
                }

                if viewModel.depuisCache {
                    Label("Données en cache", systemImage: "clock.arrow.circlepath")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Text("Source : NASA POWER, température à 2 m du sol (T2M), moyennes annuelles de \(String(resultat.premiereAnnee)) à \(String(resultat.derniereAnnee)). Mesure : pente de la droite de tendance (moindres carrés).")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }

    private func kpis(_ resultat: ResultatRechauffement) -> some View {
        HStack(spacing: 12) {
            KPI(title: "depuis \(String(resultat.premiereAnnee))",
                value: "\(resultat.total.formatted(.number.precision(.fractionLength(1)).sign(strategy: .always()))) °C")
            KPI(title: "par décennie",
                value: "\(resultat.parDecennie.formatted(.number.precision(.fractionLength(2)).sign(strategy: .always()))) °C")
            KPI(title: "moyenne",
                value: "\(resultat.moyenne.formatted(.number.precision(.fractionLength(1)))) °C")
        }
    }

    private func phrase(_ resultat: ResultatRechauffement) -> String {
        let nom = lieu.nom ?? "ce lieu"
        let total = resultat.total.formatted(.number.precision(.fractionLength(1)))
        let decennie = resultat.parDecennie.formatted(.number.precision(.fractionLength(2)))
        if resultat.total >= 0 {
            return "Depuis \(resultat.premiereAnnee), la température à \(nom) a augmenté d'environ \(total) °C, soit \(decennie) °C par décennie."
        } else {
            return "Depuis \(resultat.premiereAnnee), la température à \(nom) a baissé d'environ \(total) °C."
        }
    }
}

#Preview {
    let lieu = LieuSelectionne()
    lieu.nom = "Orléans"
    lieu.latitude = 47.90
    lieu.longitude = 1.90
    return RechauffementView()
        .environment(lieu)
}
