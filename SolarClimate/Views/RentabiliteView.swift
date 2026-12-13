import SwiftUI

struct RentabiliteView: View {
    @Environment(LieuSelectionne.self) private var lieu
    @Environment(ProductionViewModel.self) private var productionVM
    @Environment(RentabiliteViewModel.self) private var viewModel

    // la production calculee dans F2, si elle existe
    private var production: RentabiliteViewModel.ProductionEntree? {
        guard case .loaded(let resultat) = productionVM.state else { return nil }
        return .init(annuelleKWh: resultat.annuelle, puissanceKWc: resultat.puissanceCrete)
    }

    var body: some View {
        NavigationStack {
            Group {
                if lieu.estChoisi {
                    contenu
                } else {
                    AucunLieuView()
                }
            }
            .navigationTitle("Rentabilité")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { BoutonMenu() }
                ToolbarItem(placement: .topBarTrailing) { BoutonLieu() }
            }
        }
        // F3 a besoin de la production de F2 : on la charge pour le lieu actuel,
        // meme si l'utilisateur n'est pas passe par l'onglet Production
        .task(id: lieu.cle) {
            if let latitude = lieu.latitude, let longitude = lieu.longitude {
                await productionVM.load(latitude: latitude, longitude: longitude)
            }
        }
    }

    private var contenu: some View {
        List {
            HypothesesSection(vm: viewModel)
            ResultatSection(vm: viewModel)
            GraphiqueSection(vm: viewModel)
        }
        .task { await viewModel.chargerTarif() }
        // le branchement F2 -> F3 : a l'ouverture, puis a chaque changement
        .onChange(of: production, initial: true) { _, nouvelle in
            viewModel.definirProduction(nouvelle)
        }
    }
}

// MARK: - Hypotheses modifiables

private struct HypothesesSection: View {
    @Bindable var vm: RentabiliteViewModel

    private var placeholderDevis: String {
        vm.coutReferenceEuros.map { $0.formatted(.number.precision(.fractionLength(0))) }
            ?? "Montant du devis"
    }

    var body: some View {
        Section {
            LabeledContent("Coût du devis") {
                HStack(spacing: 4) {
                    TextField(placeholderDevis, value: $vm.coutDevis,
                              format: .number.precision(.fractionLength(0...2)))
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                    Text("€")
                }
            }
            
            if vm.prixReferenceExtrapole {
                Label("Estimation hors de la plage sourcée (3 à 9 kWc) : saisissez votre devis pour un résultat plus fiable.",
                      systemImage: "exclamationmark.triangle")
                    .font(.footnote)
                    .foregroundStyle(.orange)
            }
            

            if vm.coutDevis != nil {
                Button("Revenir au prix de référence") { vm.coutDevis = nil }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Autoconsommation")
                Picker("Autoconsommation", selection: $vm.tauxAutoconsommation) {
                    ForEach(Constantes.tauxAutoconsommationProposes, id: \.self) { taux in
                        Text(taux, format: .percent.precision(.fractionLength(0))).tag(taux)
                    }
                }
                .pickerStyle(.segmented)
            }

            Stepper(value: $vm.hausseAnnuellePrix, in: 0...0.10, step: 0.01) {
                Text("Hausse du prix : \(vm.hausseAnnuellePrix, format: .percent.precision(.fractionLength(0)))/an")
            }
        } header: {
            Text("Hypothèses")
        } footer: {
            Text("Sans devis, le coût est un prix de référence estimé (\(Constantes.datePrixInstallation)). Le taux d'autoconsommation dépend de votre consommation : 30 % est une hypothèse prudente, 100 % un cas théorique (sans batterie).")
        }
    }
}

// MARK: - Resultat

private struct ResultatSection: View {
    let vm: RentabiliteViewModel

    var body: some View {
        Section {
            if vm.production == nil {
                HStack(spacing: 12) {
                    ProgressView()
                    Text("Calcul de la production du lieu…")
                }
            } else {
                switch vm.tarifState {
                case .idle, .loading:
                    HStack(spacing: 12) {
                        ProgressView()
                        Text("Chargement du tarif…")
                    }
                case .failed(let message):
                    VStack(alignment: .leading, spacing: 8) {
                        Label(message, systemImage: "exclamationmark.triangle")
                        Button("Réessayer") { Task { await vm.chargerTarif() } }
                    }
                case .loaded:
                    if let resultat = vm.resultat {
                        detail(resultat)
                    }
                }
            }
        } header: {
            Text("Retour sur investissement")
        } footer: {
            Text("Calcul année par année : production en baisse de \(Constantes.degradationAnnuelleModules.formatted(.percent.precision(.fractionLength(0...1)))) par an, tarif de rachat constant, horizon de \(Constantes.horizonCalculAnnees) ans.")
        }
    }

    @ViewBuilder
    private func detail(_ resultat: ResultatRentabilite) -> some View {
        if let temps = resultat.tempsDeRetourAnnees {
            Text("\(temps.formatted(.number.precision(.fractionLength(1)))) ans")
                .font(.largeTitle.bold())
                .foregroundStyle(.green)
        } else {
            Text("Non amorti sur \(Constantes.horizonCalculAnnees) ans")
                .font(.title2.bold())
                .foregroundStyle(.orange)
        }

        LabeledContent("Gain annuel (1re année)") {
            Text(resultat.gainPremiereAnnee,
                 format: .currency(code: "EUR").precision(.fractionLength(0)))
        }
        if let prix = vm.prixKWh {
            LabeledContent("Tarif Base (CRE)") {
                Text("\(prix.formatted(.number.precision(.fractionLength(4)))) €/kWh")
            }
        }
        LabeledContent("Rachat du surplus") {
            Text("\(vm.tarifRachatKWh.formatted(.number.precision(.fractionLength(3)))) €/kWh")
        }
    }
}


private struct GraphiqueSection: View {
    let vm: RentabiliteViewModel

    var body: some View {
        if let resultat = vm.resultat, let cout = vm.coutRetenuEuros {
            Section {
                GraphiqueGainsCumules(resultat: resultat, coutEuros: cout)
                    .frame(height: 220)
                if let dernier = resultat.projection.last {
                    LabeledContent("Gains cumulés sur \(resultat.projection.count) ans") {
                        Text(dernier.gainCumuleEuros,
                             format: .currency(code: "EUR").precision(.fractionLength(0)))
                    }
                }
            } header: {
                Text("Gains cumulés")
            }
        }
    }
}






#Preview {
    RentabiliteView()
        .environment(LieuSelectionne())
        .environment(ProductionViewModel())
        .environment(RentabiliteViewModel())
}
