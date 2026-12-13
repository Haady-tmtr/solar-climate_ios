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

    @Test func sansDegradationNiHausseOnRetrouveLeCalculSimple() {
        let resultat = projeter()!
        #expect(resultat.projection.count == 25)
        #expect(abs(resultat.gainPremiereAnnee - 316.65) < 0.01)
        #expect(abs(resultat.tempsDeRetourAnnees! - 23.69) < 0.01)   // 7 500 / 316,65
        #expect(abs(resultat.projection.last!.gainCumuleEuros - 7_916.25) < 0.01)
    }

    @Test func laDegradationReduitLeGainChaqueAnnee() {
        let resultat = projeter(degradation: 0.005)!
        // annee 2 : gain de l'annee 1 x 0,995
        #expect(abs(resultat.projection[1].gainEuros - 315.06675) < 0.001)
    }

    @Test func laHausseDuPrixAugmenteLeGainChaqueAnnee() {
        let resultat = projeter(hausse: 0.02)!
        // annee 2 : 1 500 x 0,2001 x 1,02 + 1 500 x 0,011
        #expect(abs(resultat.projection[1].gainEuros - 322.653) < 0.001)
    }

    @Test func nonAmortiSurLHorizonRenvoieNil() {
        // 30 % : 203,19 EUR/an x 25 ans = 5 079,75 EUR < 7 500 EUR
        let resultat = projeter(taux: 0.3)!
        #expect(resultat.tempsDeRetourAnnees == nil)
        #expect(resultat.projection.count == 25)
    }

    @Test func coutNulDonneUnTempsNul() {
        #expect(projeter(cout: 0)!.tempsDeRetourAnnees == 0)
    }

    @Test func entreesInvalidesRenvoientNil() {
        #expect(projeter(taux: 1.5) == nil)
        #expect(projeter(horizon: 0) == nil)
        #expect(projeter(degradation: 2) == nil)
    }
}
