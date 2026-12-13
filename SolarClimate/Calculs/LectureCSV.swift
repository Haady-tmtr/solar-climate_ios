//
//  LectureCSV.swift
//  SolarClimate
//
//  Created by tplocal on 13/12/2026.
//

import Foundation

enum ErreurCSV: Error {
    /// Ce n'est pas un CSV de detections FIRMS (cle invalide, message d'erreur de l'API, reponse vide...).
    case enTeteInattendu
}

/// Lit le CSV renvoye par l'API FIRMS (une ligne par detection).
/// Les colonnes sont retrouvees par leur nom : leur ordre n'a pas d'importance.
/// Une ligne illisible est ignoree. Une en-tete seule donne une liste vide (aucune detection).
func lireDetections(csv: String) throws -> [Detection] {
    let lignes = csv.split(whereSeparator: \.isNewline)
    guard let enTete = lignes.first else { throw ErreurCSV.enTeteInattendu }

    let noms = enTete
        .split(separator: ",", omittingEmptySubsequences: false)
        .map { $0.trimmingCharacters(in: .whitespaces) }

    guard let iLatitude = noms.firstIndex(of: "latitude"),
          let iLongitude = noms.firstIndex(of: "longitude"),
          let iDate = noms.firstIndex(of: "acq_date"),
          let iHeure = noms.firstIndex(of: "acq_time"),
          let iFrp = noms.firstIndex(of: "frp"),
          let iConfiance = noms.firstIndex(of: "confidence")
    else { throw ErreurCSV.enTeteInattendu }

    let derniereColonneUtile = [iLatitude, iLongitude, iDate, iHeure, iFrp, iConfiance].max()!

    var detections: [Detection] = []
    for ligne in lignes.dropFirst() {
        let champs = ligne.split(separator: ",", omittingEmptySubsequences: false)
        guard champs.count > derniereColonneUtile,
              let latitude = Double(champs[iLatitude]),
              let longitude = Double(champs[iLongitude]),
              let frp = Double(champs[iFrp]),
              let date = dateAcquisition(jour: String(champs[iDate]), heure: String(champs[iHeure]))
        else { continue }

        detections.append(Detection(latitude: latitude, longitude: longitude, date: date,
                                    frp: frp, confiance: String(champs[iConfiance])))
    }
    return detections
}

/// "2025-07-15" + "1157" (HHMM, UTC) -> Date. nil si illisible.
func dateAcquisition(jour: String, heure: String) -> Date? {
    let morceaux = jour.split(separator: "-").compactMap { Int($0) }
    guard morceaux.count == 3 else { return nil }

    // "7" -> "0007"
    let hhmm = String(repeating: "0", count: max(0, 4 - heure.count)) + heure
    guard hhmm.count == 4,
          let heures = Int(hhmm.prefix(2)), let minutes = Int(hhmm.suffix(2)),
          (0..<24).contains(heures), (0..<60).contains(minutes)
    else { return nil }

    return calendrierUTC.date(from: DateComponents(year: morceaux[0], month: morceaux[1],
                                                   day: morceaux[2], hour: heures, minute: minutes))
}
