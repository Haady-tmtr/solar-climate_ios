//
//  CRETarifsTests.swift
//  SolarClimate
//
//  Created by tplocal on 12/12/2026.
//

import Testing
import Foundation
@testable import SolarClimate

struct CRETarifsTests {
    private let json = """
    {"data": [
      {"__id": 112, "DATE_DEBUT": "2026-01-08", "DATE_FIN": null, "P_SOUSCRITE": 6, "PART_FIXE_HT": 143.28, "PART_FIXE_TTC": 190.81, "PART_VARIABLE_HT": 0.1361, "PART_VARIABLE_TTC": 0.2001},
      {"__id": 107, "DATE_DEBUT": "2026-01-02", "DATE_FIN": "2026-07-31", "P_SOUSCRITE": 6, "PART_FIXE_HT": 141.6, "PART_FIXE_TTC": 188.2, "PART_VARIABLE_HT": 0.1308, "PART_VARIABLE_TTC": 0.194},
      {"__id": 102, "DATE_DEBUT": "2025-01-08", "DATE_FIN": "2026-01-31", "P_SOUSCRITE": 6, "PART_FIXE_HT": 132.84, "PART_FIXE_TTC": 185.94, "PART_VARIABLE_HT": 0.1327, "PART_VARIABLE_TTC": 0.1952}
    ]}
    """

    @Test func decodageTroisLignes() throws {
        let reponse = try JSONDecoder().decode(CREReponse.self, from: Data(json.utf8))

        #expect(reponse.data.count == 3)
        #expect(reponse.data[0].dateFin == nil)
        #expect(abs(reponse.data[0].partVariableTTC - 0.2001) < 1e-9)
        #expect(reponse.data[1].dateFin == "2026-07-31")
    }
}
