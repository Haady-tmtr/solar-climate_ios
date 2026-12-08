import SwiftUI

struct ProductionView: View {
    @Environment(LieuSelectionne.self) private var lieu

    var body: some View {
        NavigationStack {
            Group {
                if lieu.estChoisi {
                    Text("À faire : Production pour \(lieu.nom ?? "ce lieu")")
                } else {
                    AucunLieuView()
                }
            }
            .navigationTitle("Production")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { BoutonMenu() }
                ToolbarItem(placement: .topBarTrailing) { BoutonLieu() }
            }
        }
    }
}

#Preview {
    ProductionView()
        .environment(LieuSelectionne())
}
