//
//  StatistiquesFeux.swift
//  SolarClimate
//
//  Created by tplocal on 13/12/2026.
//

import Foundation

// nombre, jour le plus actif et feu le plus fort (jours en UTC)
func resumerFeux(_ detections: [Detection]) -> ResumeFeux {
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
