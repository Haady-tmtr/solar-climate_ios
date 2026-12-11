//
//  EnsoleillementTests.swift
//  SolarClimate
//
//  Created by tplocal on 11/12/2026.
//

import Testing
import Foundation
@testable import SolarClimate

struct EnsoleillementTests {

    @Test func decodageClimatologieOrleans() throws {
        let json = """
        { "properties": { "parameter": { "ALLSKY_SFC_SW_DWN": {
            "JAN": 1.074,
            "FEB": 1.909,
            "MAR": 3.138,
            "APR": 4.5662,
            "MAY": 5.341,
            "JUN": 5.9023,
            "JUL": 5.8387,
            "AUG": 5.0275,
            "SEP": 3.9439,
            "OCT": 2.3244,
            "NOV": 1.2986,
            "DEC": 0.9079,
            "ANN": 3.4457
        } } } }
        """
        let reponse = try JSONDecoder().decode(PowerClimatologieReponse.self,
                                               from: Data(json.utf8))
        let ensoleillement = try EnsoleillementClimatologique(reponse: reponse)

        #expect(ensoleillement.parMois.count == 12)
        #expect(abs(ensoleillement.moyenneAnnuelle - 3.4457) < 0.00001)
    }

    @Test func valeurManquanteLeveUneErreur() {
        let reponse = PowerClimatologieReponse(
            properties: .init(parameter: ["ALLSKY_SFC_SW_DWN": ["JAN": -999]]))

        #expect(throws: EnsoleillementClimatologique.Erreur.self) {
            try EnsoleillementClimatologique(reponse: reponse)
        }
    }
}
