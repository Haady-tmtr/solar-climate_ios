
import SwiftUI
import Charts

struct ProductionView: View {
    @Environment(LieuSelectionne.self) private var lieu
    // partage avec l'onglet Rentabilite (F3 utilise la production de F2)
    @Environment(ProductionViewModel.self) private var viewModel

    @State private var modeSurface = false
    @State private var surface = 15.0
    @State private var puissance = 3.0

    var body: some View {
        @Bindable var viewModel = viewModel
        NavigationStack {
            Group {
                if lieu.estChoisi {
                    contenu
                } else {
                    AucunLieuView()
                }
            }
            .navigationTitle("Production solaire")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    BoutonMenu()
                }
                ToolbarItem(placement: .topBarTrailing) {
                    BoutonLieu()
                }
            }
            .task(id: lieu.cle) {
                guard let latitude = lieu.latitude,
                      let longitude = lieu.longitude else {
                    return
                }

                await viewModel.load(
                    latitude: latitude,
                    longitude: longitude
                )
            }
        }
    }

    private var contenu: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                configuration

                switch viewModel.state {
                case .idle, .loading:
                    ProgressView("Chargement des données solaires...")

                case .failed(let message):
                    ContentUnavailableView(
                        "Données indisponibles",
                        systemImage: "exclamationmark.triangle",
                        description: Text(message)
                    )

                case .loaded(let resultat):
                    resultatView(resultat)
                }
            }
            .padding()
        }
    }

    private var configuration: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Votre installation")
                .font(.headline)

            Picker("Configuration", selection: $modeSurface) {
                Text("Surface").tag(true)
                Text("Puissance").tag(false)
                
            }
            .pickerStyle(.segmented)

            if modeSurface {
                ajustement(
                    titre: "Surface des panneaux",
                    valeur: "\(Int(surface)) m²",
                    diminuer: {
                        surface = max(1, surface - 1)
                        viewModel.configurer(.surface(surface))
                    },
                    augmenter: {
                        surface += 1
                        viewModel.configurer(.surface(surface))
                    }
                )
            } else {
                ajustement(
                    titre: "Puissance crête",
                    valeur: String(format: "%.1f kWc", puissance),
                    diminuer: {
                        puissance = max(0.1, puissance - 0.1)
                        viewModel.configurer(.puissanceCrete(puissance))
                    },
                    augmenter: {
                        puissance += 0.1
                        viewModel.configurer(.puissanceCrete(puissance))
                    }
                )
            }

            Text(modeSurface
                 ? "Rendement du module : 20 %"
                 : "Puissance nominale de votre installation.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .onChange(of: modeSurface) {
            if modeSurface {
                viewModel.configurer(.surface(surface))
            } else {
                viewModel.configurer(.puissanceCrete(puissance))
            }
        }
    }

    private func ajustement(
        titre: String,
        valeur: String,
        diminuer: @escaping () -> Void,
        augmenter: @escaping () -> Void
    ) -> some View {
        VStack(spacing: 10) {
            Text(titre)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack {
                Button(action: diminuer) {
                    Image(systemName: "minus.circle.fill")
                        .font(.title)
                }

                Spacer()

                Text(valeur)
                    .font(.title2.bold())
                    .monospacedDigit()

                Spacer()

                Button(action: augmenter) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title)
                }
            }
            .buttonStyle(.plain)
        }
    }

    private func resultatView(_ resultat: ResultatProduction) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Production annuelle estimée")
                    .font(.headline)

                Text("\(resultat.annuelle, specifier: "%.0f") kWh")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.green)

                Text("Irradiation annuelle : \(resultat.irradiationAnnuelle, specifier: "%.0f") kWh/m²")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Divider()

            VStack(alignment: .leading, spacing: 12) {
                Text("Production mensuelle")
                    .font(.headline)

                Chart(resultat.mensuelles) { mois in
                    BarMark(
                        x: .value("Mois", abreger(mois.mois)),
                        y: .value("Production", mois.energie)
                    )
                    .foregroundStyle(.orange.gradient)
                }
                .frame(height: 220)

                Text("Estimations basées sur la climatologie NASA POWER (2001–2025).")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                Text("À propos du calcul")
                    .font(.headline)

                Text("Le rendement des modules est fixé à 20 % lorsque la surface est renseignée. Un ratio de performance (PR) de 0,80 est appliqué pour tenir compte des pertes de l'installation.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    // nom court d'un mois pour l'axe du graphique
    // (juin et juillet commencent tous les deux par "Jui", il faut les distinguer)
    private func abreger(_ mois: String) -> String {
        if mois == "Juillet" {
            return "Juil"
        }
        if mois.count <= 4 {
            return mois
        }
        return String(mois.prefix(3))
    }
}

#Preview {
    ProductionView()
        .environment(LieuSelectionne())
        .environment(ProductionViewModel())
}

