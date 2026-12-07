import SwiftUI
import Charts

// Courbe des temperatures moyennes par annee
// (meme principe que SelectableEvolutionChart dans TabBoardResultats)
struct GraphiqueTemperatures: View {
    let annees: [ValeurAnnuelle]
    let moyenne: Double
    @State private var anneeChoisie: Int?

    var body: some View {
        Chart {
            ForEach(annees) { item in
                LineMark(x: .value("Année", item.annee),
                         y: .value("Température", item.valeur))
                    .foregroundStyle(.red)
            }

            // ligne de la moyenne en pointilles
            RuleMark(y: .value("Moyenne", moyenne))
                .foregroundStyle(.primary)
                .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 3]))
                .annotation(position: .top, alignment: .leading) {
                    Text("moy. \(moyenne, format: .number.precision(.fractionLength(1))) °C")
                        .font(.caption2.bold())
                }

            // annee touchee du doigt
            if let anneeChoisie, let choisie = annees.first(where: { $0.annee == anneeChoisie }) {
                RuleMark(x: .value("Année", anneeChoisie))
                    .foregroundStyle(.gray.opacity(0.4))
                    .annotation(position: .top, overflowResolution: .init(x: .fit(to: .chart), y: .disabled)) {
                        VStack(spacing: 2) {
                            Text(String(choisie.annee)).font(.caption.bold())
                            Text("\(choisie.valeur, format: .number.precision(.fractionLength(1))) °C")
                                .font(.caption2.monospacedDigit())
                        }
                        .padding(6)
                        .background(.background.secondary, in: .rect(cornerRadius: 6))
                    }
            }
        }
        .chartXSelection(value: $anneeChoisie)
        .chartXScale(domain: (annees.first?.annee ?? 1981)...(annees.last?.annee ?? 2025))
        .chartXAxis {
            AxisMarks(values: .stride(by: 10)) { value in
                AxisGridLine()
                AxisValueLabel {
                    if let annee = value.as(Int.self) { Text(String(annee)) }
                }
            }
        }
        .chartYScale(domain: .automatic(includesZero: false))
        .frame(height: 240)
    }
}
