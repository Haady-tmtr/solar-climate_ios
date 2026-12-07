import SwiftUI

/// F3 – Mohamed
struct RentabiliteView: View {
    @Environment(LieuSelectionne.self) private var lieu

    var body: some View {
        NavigationStack {
            Group {
                if lieu.estChoisi {
                    Text("À faire : Rentabilité pour \(lieu.nom ?? "ce lieu")")
                } else {
                    AucunLieuView()
                }
            }
            .navigationTitle("Rentabilité")
        }
    }
}

#Preview {
    RentabiliteView()
        .environment(LieuSelectionne())
}
