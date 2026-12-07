import SwiftUI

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
