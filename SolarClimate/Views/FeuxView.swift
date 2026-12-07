import SwiftUI

/// F4 – Massinissa (affichage) / Mohamed (données)
struct FeuxView: View {
    @Environment(LieuSelectionne.self) private var lieu

    var body: some View {
        NavigationStack {
            Group {
                if lieu.estChoisi {
                    Text("À faire : Feux pour \(lieu.nom ?? "ce lieu")")
                } else {
                    AucunLieuView()
                }
            }
            .navigationTitle("Feux")
        }
    }
}

#Preview {
    FeuxView()
        .environment(LieuSelectionne())
}
