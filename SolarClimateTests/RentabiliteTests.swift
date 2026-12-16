//
//  RentabiliteTests.swift
//  SolarClimate
//
//  Created by tplocal on 12/12/2026.
//

import Testing
@testable import SolarClimate

struct RentabiliteTests {

    // Exemple : 3 kWc, 3 000 kWh/an, kWh a 0,2001 EUR, rachat a 0,011 EUR, cout 7 500 EUR
    private func gain(taux: Double) -> Double? {
        Rentabilite.gainAnnuel(productionKWh: 3_000, tauxAutoconsommation: taux,
                               prixKWh: 0.2001, tarifRachatKWh: 0.011)
    }

    @Test func gainAnnuelA50Pourcent() {
        // 1 500 x 0,2001 + 1 500 x 0,011 = 300,15 + 16,50
        #expect(abs(gain(taux: 0.5)! - 316.65) < 0.01)
    }

}
