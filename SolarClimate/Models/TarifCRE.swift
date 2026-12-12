//
//  TarifCRE.swift
//  SolarClimate
//
//  Created by tplocal on 12/12/2026.
//

import Foundation

struct CREReponse: Codable {
    let data: [TarifCRE]
}

struct TarifCRE: Codable, Equatable {
    let dateDebut: String      // gardée en texte : voir le piège des dates
    let dateFin: String?       // nil = tarif actuellement ouvert
    let puissanceSouscrite: Int
    let partFixeTTC: Double
    let partVariableTTC: Double

    enum CodingKeys: String, CodingKey {
        case dateDebut = "DATE_DEBUT"
        case dateFin = "DATE_FIN"
        case puissanceSouscrite = "P_SOUSCRITE"
        case partFixeTTC = "PART_FIXE_TTC"
        case partVariableTTC = "PART_VARIABLE_TTC"
    }
}
