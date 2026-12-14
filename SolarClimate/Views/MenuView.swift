import SwiftUI
import SwiftData

// menu : favoris et sources
struct MenuView: View {
    @Environment(LieuSelectionne.self) private var lieu
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Favori.nom) private var favoris: [Favori]

    var body: some View {
        NavigationStack {
            List {
                Section("Lieu actuel") {
                    if let nom = lieu.nom, let latitude = lieu.latitude, let longitude = lieu.longitude {
                        Text(nom)
                        if estDejaFavori(latitude: latitude, longitude: longitude) {
                            Label("Déjà dans les favoris", systemImage: "star.fill")
                                .foregroundStyle(.secondary)
                        } else {
                            Button("Ajouter aux favoris", systemImage: "star") {
                                context.insert(Favori(nom: nom, latitude: latitude, longitude: longitude))
                            }
                        }
                    } else {
                        Text("Aucun lieu choisi").foregroundStyle(.secondary)
                    }
                }

                Section("Favoris") {
                    if favoris.isEmpty {
                        Text("Aucun favori pour l'instant").foregroundStyle(.secondary)
                    }
                    ForEach(favoris) { favori in
                        Button {
                            lieu.choisir(nom: favori.nom, latitude: favori.latitude, longitude: favori.longitude)
                        } label: {
                            Label(favori.nom, systemImage: "star.fill")
                        }
                        .tint(.primary)
                    }
                    .onDelete { positions in
                        for i in positions { context.delete(favoris[i]) }
                    }
                }

                Section("À propos") {
                    NavigationLink("Sources des données") { SourcesView() }
                }
            }
            .navigationTitle("Menu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") { dismiss() }
                }
                if !favoris.isEmpty {
                    ToolbarItem(placement: .primaryAction) { EditButton() }
                }
            }
        }
    }

    private func estDejaFavori(latitude: Double, longitude: Double) -> Bool {
        for favori in favoris {
            if abs(favori.latitude - latitude) < 0.01 && abs(favori.longitude - longitude) < 0.01 {
                return true
            }
        }
        return false
    }
}

// bouton menu en haut a gauche
struct BoutonMenu: View {
    @Environment(LieuSelectionne.self) private var lieu

    var body: some View {
        Button("Menu", systemImage: "line.3.horizontal") {
            lieu.montrerMenu = true
        }
    }
}

#Preview {
    MenuView()
        .environment(LieuSelectionne())
        .modelContainer(for: Favori.self, inMemory: true)
}
