//
//  ResumeFeux.swift
//  SolarClimate
//
//  Created by tplocal on 13/12/2026.
//

import Foundation

struct ResumeFeux {
    let nombre: Int
    let jourLePlusActif: Date?          // debut de la journee UTC (minuit UTC)
    let nombreJourLePlusActif: Int      // 0 s'il n'y a aucune detection
    let feuLePlusFort: Detection?       // plus grande puissance (frp), en MW
}
