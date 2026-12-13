//
//  ResultatRentabilite.swift
//  SolarClimate
//
//  Created by tplocal on 12/12/2026.
//

import Foundation

struct AnneeRentabilite: Identifiable, Equatable {
    let annee: Int               // 1, 2, 3...
    let gainEuros: Double        // gain de cette annee
    let gainCumuleEuros: Double  // somme des gains jusqu'a la fin de cette annee
    var id: Int { annee }
}

struct ResultatRentabilite: Equatable {
    let projection: [AnneeRentabilite]
    /// nil = pas amorti sur l'horizon
    let tempsDeRetourAnnees: Double?

    var gainPremiereAnnee: Double { projection.first?.gainEuros ?? 0 }
}
