import SwiftUI

struct AucunLieuView: View {
    @Environment(LieuSelectionne.self) private var lieu

    var body: some View {
        ContentUnavailableView {
            Label("Aucun lieu choisi", systemImage: "map")
        } description: {
            Text("Recherchez une ville, faites un appui long sur la carte ou utilisez votre position.")
        } actions: {
            Button("Choisir un lieu") { lieu.montrerChoix = true }
                .buttonStyle(.borderedProminent)
        }
    }
}

#Preview {
    AucunLieuView()
        .environment(LieuSelectionne())
}
