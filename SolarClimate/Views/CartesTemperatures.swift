import SwiftUI

// une carte par annee, grille adaptee a la largeur
struct CartesTemperatures: View {
    let annees: [ValeurAnnuelle]
    let moyenne: Double

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 90), spacing: 10)], spacing: 10) {
            ForEach(annees.reversed()) { item in
                VStack(spacing: 4) {
                    Text(String(item.annee))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("\(item.valeur, format: .number.precision(.fractionLength(1))) °C")
                        .font(.title3.bold().monospacedDigit())
                    // rouge = plus chaud que la moyenne
                    Capsule()
                        .fill(item.valeur > moyenne ? Color.red : Color.blue)
                        .frame(height: 4)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .padding(.horizontal, 6)
                .background(.background, in: .rect(cornerRadius: 12))
            }
        }
    }
}
