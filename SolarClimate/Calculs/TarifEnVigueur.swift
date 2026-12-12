//
//  TarifEnVigueur.swift
//  SolarClimate
//
//  Created by tplocal on 12/12/2026.
//

import Foundation

enum TarifElectricite {
    /// Tarif actuellement applicable pour une puissance souscrite (en kVA).
    /// Règle : la ligne dont DATE_FIN est vide. On n'utilise pas DATE_DEBUT
    /// pour décider. S'il y a plusieurs lignes ouvertes, on prend la plus récente.
    static func enVigueur(parmi tarifs: [TarifCRE], puissance: Int) -> TarifCRE? {
        tarifs
            .filter { $0.puissanceSouscrite == puissance && $0.dateFin == nil }
            .max { $0.dateDebut < $1.dateDebut }
    }
}
