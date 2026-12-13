//
//  StatistiquesFeux.swift
//  SolarClimate
//
//  Created by tplocal on 13/12/2026.
//

import Foundation

/// Resume d'une liste de detections.
/// - Les jours sont des jours UTC (FIRMS date ses detections en UTC).
/// - Egalites departagees par la date (le plus ancien gagne), donc le resultat
///   ne depend pas de l'ordre de la liste.
func resumerFeux(_ detections: [Detection]) -> ResumeFeux {
    // nombre de detections par jour UTC
    var parJour: [Date: Int] = [:]
    for detection in detections {
        parJour[calendrierUTC.startOfDay(for: detection.date), default: 0] += 1
    }

    let jourActif = parJour.max { a, b in
        a.value < b.value || (a.value == b.value && a.key > b.key)
    }
    let plusFort = detections.max { a, b in
        a.frp < b.frp || (a.frp == b.frp && a.date > b.date)
    }

    return ResumeFeux(nombre: detections.count,
                      jourLePlusActif: jourActif?.key,
                      nombreJourLePlusActif: jourActif?.value ?? 0,
                      feuLePlusFort: plusFort)
}
