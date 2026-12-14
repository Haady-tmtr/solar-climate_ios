//
//  ResultatRentabilite.swift
//  SolarClimate
//
//  Created by tplocal on 12/12/2026.
//

import Foundation

struct AnneeRentabilite: Identifiable, Equatable {
    let annee: Int
    let gainEuros: Double
    let gainCumuleEuros: Double // somme des gains depuis l'annee 1
    var id: Int { annee }
}

struct ResultatRentabilite: Equatable {
    let projection: [AnneeRentabilite]
    // nil = pas amorti
    let tempsDeRetourAnnees: Double?

    var gainPremiereAnnee: Double { projection.first?.gainEuros ?? 0 }
}
