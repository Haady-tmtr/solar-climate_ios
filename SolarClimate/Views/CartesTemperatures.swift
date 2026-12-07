import SwiftUI

// Une carte par annee, autant de cartes par ligne que l'ecran le permet
// (LazyVGrid avec .adaptive, cours chapitre 5)
struct CartesTemperatures: View {
    let annees: [ValeurAnnuelle]
    let moyenne: Double

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 90), spacing: 10)], spacing: 10) {
            // les plus recentes en premier
            ForEach(annees.reversed()) { item in
                VStack(spacing: 4) {
                    Text(String(item.annee))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("\(item.valeur, format: .number.precision(.fractionLength(1))) °C")
                        .font(.title3.bold().monospacedDigit())
                    // rouge = plus chaud que la moyenne, bleu = plus froid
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
