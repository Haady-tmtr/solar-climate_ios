import SwiftUI

/// État « aucun lieu choisi », commun aux 4 onglets.
struct AucunLieuView: View {
    var body: some View {
        ContentUnavailableView(
            "Aucun lieu choisi",
            systemImage: "map",
            description: Text("Recherchez une ville, faites un appui long sur la carte ou utilisez votre position.")
        )
    }
}

#Preview {
    AucunLieuView()
}
