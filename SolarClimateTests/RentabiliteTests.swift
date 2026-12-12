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

    @Test func gainAnnuelAvecTousLesTauxPropose() {
        #expect(abs(gain(taux: 0.3)! - 203.19) < 0.01)
        #expect(abs(gain(taux: 0.7)! - 430.11) < 0.01)
        #expect(abs(gain(taux: 1.0)! - 600.30) < 0.01)
    }

    @Test func sansAutoconsommationTouteLaProductionEstVendue() {
        // 3 000 x 0,011
        #expect(abs(gain(taux: 0)! - 33.0) < 0.01)
    }

    @Test func entreesInvalidesRenvoientNil() {
        #expect(gain(taux: 1.5) == nil)
        #expect(gain(taux: -0.1) == nil)
        #expect(Rentabilite.gainAnnuel(productionKWh: -1, tauxAutoconsommation: 0.5,
                                       prixKWh: 0.2001, tarifRachatKWh: 0.011) == nil)
    }

    @Test func tempsDeRetourA50Pourcent() {
        let temps = Rentabilite.tempsDeRetourSimple(coutEuros: 7_500, gainAnnuelEuros: 316.65)!
        #expect(abs(temps - 23.69) < 0.01)
    }

    @Test func tempsDeRetourPourLesAutresTaux() {
        #expect(abs(Rentabilite.tempsDeRetourSimple(coutEuros: 7_500, gainAnnuelEuros: 203.19)! - 36.91) < 0.01)
        #expect(abs(Rentabilite.tempsDeRetourSimple(coutEuros: 7_500, gainAnnuelEuros: 430.11)! - 17.44) < 0.01)
        #expect(abs(Rentabilite.tempsDeRetourSimple(coutEuros: 7_500, gainAnnuelEuros: 600.30)! - 12.49) < 0.01)
    }

    @Test func gainNulOuNegatifRenvoieNil() {
        #expect(Rentabilite.tempsDeRetourSimple(coutEuros: 7_500, gainAnnuelEuros: 0) == nil)
        #expect(Rentabilite.tempsDeRetourSimple(coutEuros: 7_500, gainAnnuelEuros: -10) == nil)
    }

    @Test func coutNulDonneUnTempsNul() {
        #expect(Rentabilite.tempsDeRetourSimple(coutEuros: 0, gainAnnuelEuros: 300) == 0)
    }
}
