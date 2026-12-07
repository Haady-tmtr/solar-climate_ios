import SwiftUI

/// F1 – Massinissa
struct RechauffementView: View {
    @Environment(LieuSelectionne.self) private var lieu

    var body: some View {
        NavigationStack {
            Group {
                if lieu.estChoisi {
                    Text("À faire : Réchauffement pour \(lieu.nom ?? "ce lieu")")
                } else {
                    AucunLieuView()
                }
            }
            .navigationTitle("Réchauffement")
        }
    }
}

#Preview {
    RechauffementView()
        .environment(LieuSelectionne())
}
