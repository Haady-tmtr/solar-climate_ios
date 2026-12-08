import SwiftUI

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
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { BoutonMenu() }
                ToolbarItem(placement: .topBarTrailing) { BoutonLieu() }
            }
        }
    }
}

#Preview {
    FeuxView()
        .environment(LieuSelectionne())
}
