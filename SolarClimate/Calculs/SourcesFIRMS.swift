//
//  SourcesFIRMS.swift
//  SolarClimate
//
//  Created by tplocal on 13/12/2026.
//

import Foundation

/// Plage de jours (UTC, bornes incluses) pour laquelle une source a des donnees.
struct PlageSource: Equatable {
    let debut: Date
    let fin: Date
}

struct SourceFIRMS: Equatable {
    let nom: String
    let plage: PlageSource
}

/// Une requete FIRMS prete a etre envoyee : une source, un jour de depart, 1 a 5 jours.
struct RequeteFIRMS: Equatable {
    let source: String
    let fenetre: FenetreFIRMS
}

/// "2026-12-13" -> minuit UTC de ce jour.
func jourUTC(texte: String) -> Date? {
    let morceaux = texte.split(separator: "-").compactMap { Int($0) }
    guard morceaux.count == 3 else { return nil }
    return calendrierUTC.date(from: DateComponents(year: morceaux[0], month: morceaux[1], day: morceaux[2]))
}

/// Lit la reponse de /api/data_availability (csv : data_id,min_date,max_date).
func lireDisponibilites(csv: String) throws -> [String: PlageSource] {
    let lignes = csv.split(whereSeparator: \.isNewline)
    guard let enTete = lignes.first,
          enTete.split(separator: ",").map({ $0.trimmingCharacters(in: .whitespaces) })
              == ["data_id", "min_date", "max_date"]
    else { throw ErreurCSV.enTeteInattendu }

    var plages: [String: PlageSource] = [:]
    for ligne in lignes.dropFirst() {
        let champs = ligne.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        guard champs.count == 3,
              let debut = jourUTC(texte: champs[1]),
              let fin = jourUTC(texte: champs[2]) else { continue }
        plages[champs[0]] = PlageSource(debut: debut, fin: fin)
    }
    return plages
}

/// Choisit, jour par jour, la source a utiliser : l'archive (SP) si elle couvre le jour,
/// sinon le quasi reel (NRT). Regroupe ensuite les jours consecutifs de meme source
/// en requetes. Les jours qu'aucune des deux sources ne couvre sont ignores.
func planifierRequetes(periode fenetres: [FenetreFIRMS],
                       archive: SourceFIRMS,
                       tempsReel: SourceFIRMS) -> [RequeteFIRMS] {

    func couvre(_ plage: PlageSource, _ jour: Date) -> Bool {
        jour >= plage.debut && jour <= plage.fin
    }
    func source(pour jour: Date) -> String? {
        if couvre(archive.plage, jour) { return archive.nom }
        if couvre(tempsReel.plage, jour) { return tempsReel.nom }
        return nil
    }

    var requetes: [RequeteFIRMS] = []
    for fenetre in fenetres {
        var courante: (source: String, debut: Date, nombre: Int)?

        for decalage in 0..<fenetre.nombreDeJours {
            guard let jour = calendrierUTC.date(byAdding: .day, value: decalage, to: fenetre.debut) else { continue }
            let sourceDuJour = source(pour: jour)

            if let s = sourceDuJour, let c = courante, c.source == s {
                courante = (source: c.source, debut: c.debut, nombre: c.nombre + 1)
            } else {
                if let c = courante {
                    requetes.append(RequeteFIRMS(source: c.source,
                                                 fenetre: FenetreFIRMS(debut: c.debut, nombreDeJours: c.nombre)))
                }
                courante = sourceDuJour.map { (source: $0, debut: jour, nombre: 1) }
            }
        }
        if let c = courante {
            requetes.append(RequeteFIRMS(source: c.source,
                                         fenetre: FenetreFIRMS(debut: c.debut, nombreDeJours: c.nombre)))
        }
    }
    return requetes
}
