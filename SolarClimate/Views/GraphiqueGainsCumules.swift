//
//  GraphiqueGainsCumules.swift
//  SolarClimate
//
//  Created by tplocal on 12/12/2026.
//

import SwiftUI
import Charts

struct GraphiqueGainsCumules: View {
    let resultat: ResultatRentabilite
    let coutEuros: Double

    private struct Point: Identifiable {
        let annee: Double
        let cumul: Double
        var id: Double { annee }
    }

    // on part de (0 an, 0 euro)
    private var points: [Point] {
        [Point(annee: 0, cumul: 0)] + resultat.projection.map {
            Point(annee: Double($0.annee), cumul: $0.gainCumuleEuros)
        }
    }

    private var yMax: Double {
        max(max(coutEuros, resultat.projection.last?.gainCumuleEuros ?? 0) * 1.1, 1)
    }

    var body: some View {
        Chart {
            ForEach(points) { p in
                AreaMark(x: .value("Année", p.annee), y: .value("Gains cumulés", p.cumul))
                    .foregroundStyle(.green.opacity(0.12))
                LineMark(x: .value("Année", p.annee), y: .value("Gains cumulés", p.cumul))
                    .foregroundStyle(.green)
            }

            // ligne du cout de l'installation
            RuleMark(y: .value("Coût", coutEuros))
                .foregroundStyle(.red)
                .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                .annotation(position: .top, alignment: .leading) {
                    Text("coût \(coutEuros.formatted(.number.precision(.fractionLength(0)))) €")
                        .font(.caption2.bold())
                        .foregroundStyle(.red)
                }

            // point de retour sur investissement
            if let temps = resultat.tempsDeRetourAnnees {
                RuleMark(x: .value("Retour", temps),
                         yStart: .value("Début", 0),
                         yEnd: .value("Coût", coutEuros))
                    .foregroundStyle(.gray.opacity(0.5))
                PointMark(x: .value("Retour", temps), y: .value("Coût", coutEuros))
                    .foregroundStyle(.green)
                    .symbolSize(90)
            }
        }
        .chartXScale(domain: 0...Double(resultat.projection.count))
        .chartYScale(domain: 0...yMax)
        .chartXAxis {
            AxisMarks(values: .stride(by: 5)) { valeur in
                AxisGridLine()
                AxisValueLabel {
                    if let a = valeur.as(Double.self) { Text("\(Int(a)) a") }
                }
            }
        }
        .chartYAxis {
            AxisMarks { valeur in
                AxisGridLine()
                AxisValueLabel {
                    if let v = valeur.as(Double.self) {
                        Text(v >= 1000 ? "\(Int(v / 1000))k€" : "\(Int(v))€")
                    }
                }
            }
        }
    }
}
