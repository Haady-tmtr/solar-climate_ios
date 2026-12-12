//
//  CREService.swift
//  SolarClimate
//
//  Created by tplocal on 12/12/2026.
//

import Foundation

enum CREErreur: LocalizedError {
    case aucunTarif

    var errorDescription: String? {
        "Aucun tarif en vigueur trouvé pour cette puissance."
    }
}

// Recupere le tarif reglemente de l'electricite (CRE) via l'API tabulaire de data.gouv.fr
struct CREService {
    var client = APIClient(baseURL: URL(string: "https://tabular-api.data.gouv.fr")!)

    // ressource "tarifs reglementes, option Base" du jeu de donnees de la CRE
    static let idRessource = "c13d05e5-9e55-4d03-bf7e-042a2ade7e49"

    func tarifEnVigueur(puissance: Int = 6) async throws -> TarifCRE {
        let reponse: CREReponse = try await client.get(
            "api/resources/\(Self.idRessource)/data/",
            query: [
                URLQueryItem(name: "P_SOUSCRITE__exact", value: String(puissance)),
                URLQueryItem(name: "page_size", value: "50")
            ])

        guard let tarif = TarifElectricite.enVigueur(parmi: reponse.data,
                                                     puissance: puissance) else {
            throw CREErreur.aucunTarif
        }
        return tarif
    }
}
