//
//  CREServiceTests.swift
//  SolarClimate
//
//  Created by tplocal on 12/12/2026.
//

import Testing
import Foundation
@testable import SolarClimate

// Faux reseau pour le CREService (etat separe de FauxReseau, pour que les
// tests NASA et CRE lances en parallele ne s'ecrasent pas).
nonisolated final class FauxReseauCRE: URLProtocol {
    nonisolated(unsafe) static var codeHTTP = 200
    nonisolated(unsafe) static var reponse = Data()
    nonisolated(unsafe) static var derniereURL: URL?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        FauxReseauCRE.derniereURL = request.url
        let http = HTTPURLResponse(url: request.url!, statusCode: FauxReseauCRE.codeHTTP,
                                   httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: http, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: FauxReseauCRE.reponse)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}

    // un CREService qui passe par le faux reseau
    static func service() -> CREService {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [FauxReseauCRE.self]
        let client = APIClient(baseURL: URL(string: "https://tabular-api.data.gouv.fr")!,
                               session: URLSession(configuration: configuration))
        return CREService(client: client)
    }
}

// vraie reponse de l'API (6 kVA), tronquee a 3 lignes
let reponseCRETest = """
{"data": [
  {"__id": 112, "DATE_DEBUT": "2026-01-08", "DATE_FIN": null, "P_SOUSCRITE": 6, "PART_FIXE_HT": 143.28, "PART_FIXE_TTC": 190.81, "PART_VARIABLE_HT": 0.1361, "PART_VARIABLE_TTC": 0.2001},
  {"__id": 107, "DATE_DEBUT": "2026-01-02", "DATE_FIN": "2026-07-31", "P_SOUSCRITE": 6, "PART_FIXE_HT": 141.6, "PART_FIXE_TTC": 188.2, "PART_VARIABLE_HT": 0.1308, "PART_VARIABLE_TTC": 0.194},
  {"__id": 102, "DATE_DEBUT": "2025-01-08", "DATE_FIN": "2026-01-31", "P_SOUSCRITE": 6, "PART_FIXE_HT": 132.84, "PART_FIXE_TTC": 185.94, "PART_VARIABLE_HT": 0.1327, "PART_VARIABLE_TTC": 0.1952}
]}
"""

@Suite(.serialized)
struct CREServiceTests {

    @Test func renvoieLeTarifSansDateDeFin() async throws {
        FauxReseauCRE.codeHTTP = 200
        FauxReseauCRE.reponse = Data(reponseCRETest.utf8)

        let tarif = try await FauxReseauCRE.service().tarifEnVigueur(puissance: 6)

        #expect(abs(tarif.partVariableTTC - 0.2001) < 1e-9)
        #expect(tarif.dateFin == nil)
    }

    @Test func laRequeteContientLeBonFiltre() async throws {
        FauxReseauCRE.codeHTTP = 200
        FauxReseauCRE.reponse = Data(reponseCRETest.utf8)

        _ = try await FauxReseauCRE.service().tarifEnVigueur(puissance: 6)

        let url = FauxReseauCRE.derniereURL?.absoluteString ?? ""
        #expect(url.contains(CREService.idRessource))
        #expect(url.contains("P_SOUSCRITE__exact=6"))
        #expect(url.contains("page_size=50"))
    }

    @Test func aucuneLigneOuverteLeveUneErreur() async {
        FauxReseauCRE.codeHTTP = 200
        FauxReseauCRE.reponse = Data("""
        {"data": [
          {"__id": 102, "DATE_DEBUT": "2025-01-08", "DATE_FIN": "2026-01-31", "P_SOUSCRITE": 6, "PART_FIXE_HT": 132.84, "PART_FIXE_TTC": 185.94, "PART_VARIABLE_HT": 0.1327, "PART_VARIABLE_TTC": 0.1952}
        ]}
        """.utf8)

        await #expect(throws: CREErreur.self) {
            try await FauxReseauCRE.service().tarifEnVigueur(puissance: 6)
        }
    }

    @Test func erreurServeurLeveUneErreurReseau() async {
        FauxReseauCRE.codeHTTP = 500
        FauxReseauCRE.reponse = Data()

        await #expect(throws: NetworkError.self) {
            try await FauxReseauCRE.service().tarifEnVigueur(puissance: 6)
        }
    }

    @Test func reponseInattendueLeveUneErreurDeDecodage() async {
        FauxReseauCRE.codeHTTP = 200
        FauxReseauCRE.reponse = Data("{}".utf8)

        await #expect(throws: NetworkError.self) {
            try await FauxReseauCRE.service().tarifEnVigueur(puissance: 6)
        }
        
    }
    
}
