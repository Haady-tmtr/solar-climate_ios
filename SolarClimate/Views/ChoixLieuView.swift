import SwiftUI
import MapKit

// Ecran pour choisir le lieu : recherche, appui long sur la carte, ou position
// (repris du cours chapitre 11 : PlaceSearchView et MyLocationMapView)
struct ChoixLieuView: View {
    @Environment(LieuSelectionne.self) private var lieu
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = ChoixLieuViewModel()
    @State private var localisation = LocationManager()
    @State private var attendPosition = false
    @State private var repereTouche: MKMapItem?
    @FocusState private var rechercheActive: Bool

    var body: some View {
        @Bindable var vm = viewModel

        NavigationStack {
            VStack(spacing: 0) {
                barreRecherche

                // appui long sur la carte : MapReader donne les coordonnees du point touche
                MapReader { proxy in
                    Map(position: $vm.position, selection: $repereTouche) {
                        ForEach(viewModel.resultats, id: \.self) { item in
                            Marker(item: item)
                                .tag(item)
                        }
                        if let latitude = lieu.latitude, let longitude = lieu.longitude {
                            Marker(lieu.nom ?? "Lieu", systemImage: "mappin",
                                   coordinate: CLLocationCoordinate2D(latitude: latitude, longitude: longitude))
                                .tint(.red)
                        }
                    }
                    .simultaneousGesture(
                        LongPressGesture(minimumDuration: 0.5)
                            .sequenced(before: DragGesture(minimumDistance: 0))
                            .onEnded { value in
                                if case .second(true, let drag?) = value,
                                   let point = proxy.convert(drag.location, from: .local) {
                                    lieu.choisir(nom: viewModel.nomPoint(point),
                                                 latitude: point.latitude,
                                                 longitude: point.longitude)
                                }
                            }
                    )
                }
                .overlay(alignment: .bottom) { boutonPosition }

                if !viewModel.resultats.isEmpty {
                    listeResultats
                }
            }
            .navigationTitle("Choisir un lieu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") { dismiss() }
                }
            }
        }
        // un repere touche sur la carte : on choisit ce lieu
        .onChange(of: repereTouche) {
            if let item = repereTouche {
                choisir(item)
            }
        }
        // la position est arrivee apres un appui sur "Ma position"
        .onChange(of: localisation.lastLocation) {
            if attendPosition, let position = localisation.lastLocation {
                attendPosition = false
                localisation.stop()
                lieu.choisir(nom: "votre position",
                             latitude: position.coordinate.latitude,
                             longitude: position.coordinate.longitude)
            }
        }
    }

    private var barreRecherche: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Ville, adresse ou pays", text: $viewModel.texte)
                    .focused($rechercheActive)
                    .submitLabel(.search)
                    .autocorrectionDisabled()
                    .onSubmit {
                        rechercheActive = false
                        Task {
                            await viewModel.rechercher()
                            // un seul resultat : on le choisit directement (comme dans le cours)
                            if viewModel.resultats.count == 1 {
                                choisir(viewModel.resultats[0])
                            }
                        }
                    }
                if viewModel.enRecherche { ProgressView() }
            }
            .padding(12)
            .background(.regularMaterial, in: .rect(cornerRadius: 12))

            if viewModel.resultats.count > 1 {
                Label("\(viewModel.resultats.count) lieux trouvés : touchez celui que vous voulez", systemImage: "hand.tap")
                    .font(.footnote.bold())
                    .foregroundStyle(.blue)
            } else if viewModel.aucunResultat {
                Label("Aucun lieu trouvé pour « \(viewModel.texte) »", systemImage: "mappin.slash")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                Text("Ou faites un appui long sur la carte.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
    }

    private var listeResultats: some View {
        List(viewModel.resultats, id: \.self) { item in
            Button {
                choisir(item)
            } label: {
                VStack(alignment: .leading) {
                    Text(item.name ?? "Lieu").font(.headline)
                    if let sousTitre = item.displaySubtitle {
                        Text(sousTitre).font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            .tint(.primary)
        }
        .listStyle(.plain)
        .frame(maxHeight: 220)
    }

    private func choisir(_ item: MKMapItem) {
        lieu.choisir(nom: item.name ?? "Lieu",
                     latitude: item.mapCoordinate.latitude,
                     longitude: item.mapCoordinate.longitude)
    }

    @ViewBuilder
    private var boutonPosition: some View {
        if localisation.authorization == .denied || localisation.authorization == .restricted {
            Text("Position refusée : autorisez-la dans Réglages.")
                .font(.footnote)
                .padding(10)
                .background(.regularMaterial, in: .capsule)
                .padding(.bottom, 20)
        } else {
            Button {
                attendPosition = true
                localisation.requestPermissionIfNeeded()
            } label: {
                if attendPosition {
                    ProgressView()
                } else {
                    Label("Ma position", systemImage: "location.fill")
                }
            }
            .buttonStyle(.borderedProminent)
            .clipShape(.capsule)
            .padding(.bottom, 20)
        }
    }
}

// Bouton en haut de chaque onglet pour ouvrir le choix du lieu
struct BoutonLieu: View {
    @Environment(LieuSelectionne.self) private var lieu

    var body: some View {
        Button {
            lieu.montrerChoix = true
        } label: {
            Label(lieu.nom ?? "Choisir un lieu", systemImage: "mappin.and.ellipse")
                .labelStyle(.titleAndIcon)
        }
    }
}

#Preview {
    ChoixLieuView()
        .environment(LieuSelectionne())
}
