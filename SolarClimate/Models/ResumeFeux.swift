//
//  ResumeFeux.swift
//  SolarClimate
//
//  Created by tplocal on 13/12/2026.
//

import Foundation

struct ResumeFeux {
    let nombre: Int
    let jourLePlusActif: Date? // minuit UTC
    let nombreJourLePlusActif: Int
    let feuLePlusFort: Detection? // en MW
}
