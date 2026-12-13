//
//  FIRMSServices.swift
//  SolarClimate
//
//  Created by tplocal on 13/12/2026.
//

import Foundation

enum ErreurFIRMS: LocalizedError {
    case cleManquante
    case zoneInvalide
    case periodeInvalide
    case periodeNonCouverte
    case reponseInattendue

    var errorDescription: String? {
        switch self {
        case .cleManquante:       "Clé NASA FIRMS manquante : renseignez-la dans Secrets.xcconfig."
        case .zoneInvalide:       "Zone de recherche invalide."
        case .periodeInvalide:    "Période invalide : la date de fin doit suivre la date de début."
        case .periodeNonCouverte: "Aucune donnée satellite disponible pour cette période."
        case .reponseInattendue:  "Réponse inattendue de NASA FIRMS (clé invalide ?)."
        }
    }
}

// Recupère les detections de feux de NASA FIRMS autour d'un lieu.
struct FIRMSService {
    var client = APIClient(baseURL: URL(string: "https://firms.modaps.eosdis.nasa.gov")!)
    var cle: String? = Secrets.firmsMapKey

    func detections(latitude: Double, longitude: Double, rayonKm: Double,
                    du debut: Date, au fin: Date) async throws -> [Detection] {
        guard let cle, !cle.isEmpty else { throw ErreurFIRMS.cleManquante }
        guard let rectangle = rectangleAutour(latitude: latitude, longitude: longitude, rayonKm: rayonKm) else {
            throw ErreurFIRMS.zoneInvalide
        }
        guard let fenetres = decouperPeriode(du: debut, au: fin) else { throw ErreurFIRMS.periodeInvalide }

        // 1 requete : quelles dates sont disponibles pour chaque source ?
        let disponibilites: [String: PlageSource]
        do {
            disponibilites = try lireDisponibilites(
                csv: try await client.getTexte("api/data_availability/csv/\(cle)/ALL"))
        } catch is ErreurCSV {
            throw ErreurFIRMS.reponseInattendue
        }
        guard let plageArchive = disponibilites[Constantes.sourceFIRMSArchive],
              let plageTempsReel = disponibilites[Constantes.sourceFIRMSTempsReel] else {
            throw ErreurFIRMS.reponseInattendue
        }

        let requetes = planifierRequetes(
            periode: fenetres,
            archive: SourceFIRMS(nom: Constantes.sourceFIRMSArchive, plage: plageArchive),
            tempsReel: SourceFIRMS(nom: Constantes.sourceFIRMSTempsReel, plage: plageTempsReel))
        guard !requetes.isEmpty else { throw ErreurFIRMS.periodeNonCouverte }

        let zone = rectangle.pourFIRMS

        // Fenêtre glissante : au plus `requetesFIRMSSimultanees` requêtes en vol.
        // Dès qu'une se termine, la suivante part. Si une échoue, les autres sont annulées.
        let toutes: [Detection] = try await withThrowingTaskGroup(of: [Detection].self) { groupe in
            var prochaine = 0
            var resultat: [Detection] = []

            while prochaine < min(Constantes.requetesFIRMSSimultanees, requetes.count) {
                let requete = requetes[prochaine]
                groupe.addTask { try await self.detectionsDeLaRequete(requete, zone: zone, cle: cle) }
                prochaine += 1
            }
            while let lot = try await groupe.next() {
                resultat.append(contentsOf: lot)
                if prochaine < requetes.count {
                    let requete = requetes[prochaine]
                    groupe.addTask { try await self.detectionsDeLaRequete(requete, zone: zone, cle: cle) }
                    prochaine += 1
                }
            }
            return resultat
        }

        // les requetes arrivent dans un ordre quelconque : on trie pour un resultat stable
        return toutes.sorted { $0.date < $1.date }
    }

    private func detectionsDeLaRequete(_ requete: RequeteFIRMS, zone: String, cle: String) async throws -> [Detection] {
        let csv = try await client.getTexte(
            "api/area/csv/\(cle)/\(requete.source)/\(zone)/\(requete.fenetre.nombreDeJours)/\(requete.fenetre.dateFIRMS)")
        do {
            return try lireDetections(csv: csv)
        } catch is ErreurCSV {
            throw ErreurFIRMS.reponseInattendue
        }
    }
}
