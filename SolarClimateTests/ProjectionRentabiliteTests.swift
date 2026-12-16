//
//  ProjectionRentabiliteTests.swift
//  SolarClimate
//
//  Created by tplocal on 12/12/2026.
//

import Testing
@testable import SolarClimate

struct ProjectionRentabiliteTests {

    // 3 kWc, 3 000 kWh/an, kWh a 0,2001 EUR, rachat a 0,011 EUR, cout 7 500 EUR
    private func projeter(taux: Double = 0.5,
                          cout: Double = 7_500,
                          degradation: Double = 0,
                          hausse: Double = 0,
                          horizon: Int = 25) -> ResultatRentabilite? {
        Rentabilite.projeter(productionAnnee1KWh: 3_000, tauxAutoconsommation: taux,
                             prixKWh: 0.2001, tarifRachatKWh: 0.011, coutEuros: cout,
                             degradationAnnuelle: degradation, hausseAnnuellePrix: hausse,
                             horizonAnnees: horizon)
    }

    @Test func laDegradationReduitLeGainChaqueAnnee() {
        let resultat = projeter(degradation: 0.005)!
        // annee 2 : gain de l'annee 1 x 0,995
        #expect(abs(resultat.projection[1].gainEuros - 315.06675) < 0.001)
    }

    @Test func nonAmortiSurLHorizonRenvoieNil() {
        // 30 % : 203,19 EUR/an x 25 ans = 5 079,75 EUR < 7 500 EUR
        let resultat = projeter(taux: 0.3)!
        #expect(resultat.tempsDeRetourAnnees == nil)
        #expect(resultat.projection.count == 25)
    }

}
