//
//  TarifEnVigueur.swift
//  SolarClimate
//
//  Created by tplocal on 12/12/2026.
//

import Foundation

enum TarifElectricite {
    // tarif en vigueur = la ligne sans date de fin
    static func enVigueur(parmi tarifs: [TarifCRE], puissance: Int) -> TarifCRE? {
        tarifs
            .filter { $0.puissanceSouscrite == puissance && $0.dateFin == nil }
            .max { $0.dateDebut < $1.dateDebut }
    }
}
