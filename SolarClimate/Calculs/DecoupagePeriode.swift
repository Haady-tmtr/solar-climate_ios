//
//  DecoupagePeriode.swift
//  SolarClimate
//
//  Created by tplocal on 13/12/2026.
//

import Foundation

/// Calendrier gregorien en UTC : FIRMS date ses detections en UTC.
let calendrierUTC: Calendar = {
    var calendrier = Calendar(identifier: .gregorian)
    calendrier.timeZone = TimeZone(identifier: "UTC")!
    return calendrier
}()

/// Une requete FIRMS : `nombreDeJours` jours (1 a 5) a partir du jour UTC `debut`.
struct FenetreFIRMS: Equatable {
    let debut: Date            // minuit UTC
    let nombreDeJours: Int

    /// Date au format YYYY-MM-DD attendu par l'API.
    var dateFIRMS: String {
        let c = calendrierUTC.dateComponents([.year, .month, .day], from: debut)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
}

/// Minuit UTC du jour calendaire de `date` tel que le voit `calendrier`
func jourUTC(de date: Date, calendrier: Calendar = .current) -> Date? {
    let c = calendrier.dateComponents([.year, .month, .day], from: date)
    return calendrierUTC.date(from: DateComponents(year: c.year, month: c.month, day: c.day))
}

/// Decoupe la periode [debut, fin] (jours inclus) en fenetres de `joursParFenetre` jours au plus.
/// nil si la periode est inversee ou si `joursParFenetre` n'est pas entre 1 et 5.
func decouperPeriode(du debut: Date, au fin: Date,
                     joursParFenetre: Int = 5,
                     calendrier: Calendar = .current) -> [FenetreFIRMS]? {
    guard (1...5).contains(joursParFenetre),
          let premier = jourUTC(de: debut, calendrier: calendrier),
          let dernier = jourUTC(de: fin, calendrier: calendrier),
          dernier >= premier,
          let ecart = calendrierUTC.dateComponents([.day], from: premier, to: dernier).day
    else { return nil }

    let total = ecart + 1
    var fenetres: [FenetreFIRMS] = []
    var decalage = 0
    while decalage < total {
        guard let jour = calendrierUTC.date(byAdding: .day, value: decalage, to: premier) else {
            return nil
        }
        let nombre = min(joursParFenetre, total - decalage)
        fenetres.append(FenetreFIRMS(debut: jour, nombreDeJours: nombre))
        decalage += nombre
    }
    return fenetres
}
