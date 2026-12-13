//
//  PrixInstallationTests.swift
//  SolarClimate
//
//  Created by tplocal on 12/12/2026.
//

import Testing
@testable import SolarClimate

struct PrixInstallationTests {

    @Test func pointDeReferenceExact() {
        #expect(abs(PrixInstallation.estimer(puissanceKWc: 3)! - 7_500) < 0.01)
        #expect(abs(PrixInstallation.estimer(puissanceKWc: 6)! - 12_500) < 0.01)
        #expect(abs(PrixInstallation.estimer(puissanceKWc: 9)! - 17_000) < 0.01)
    }

    @Test func interpolationEntreDeuxPoints() {
        // 4,5 = milieu de 3 et 6 : milieu de 7 500 et 12 500
        #expect(abs(PrixInstallation.estimer(puissanceKWc: 4.5)! - 10_000) < 0.01)
        // 7,5 = milieu de 6 et 9 : milieu de 12 500 et 17 000
        #expect(abs(PrixInstallation.estimer(puissanceKWc: 7.5)! - 14_750) < 0.01)
    }

    @Test func sousLeMinimumUtiliseLePrixAuKWcDuPremierPoint() {
        // 1 kWc : 2 500 EUR/kWc, comme le premier point
        #expect(abs(PrixInstallation.estimer(puissanceKWc: 1)! - 2_500) < 0.01)
    }

    @Test func auDessusDuMaximumUtiliseLePrixAuKWcDuDernierPoint() {
        // 12 kWc : 17 000 / 9 EUR/kWc, comme le dernier point
        #expect(abs(PrixInstallation.estimer(puissanceKWc: 12)! - 22_666.67) < 0.01)
    }

    @Test func puissanceInvalideRenvoieNil() {
        #expect(PrixInstallation.estimer(puissanceKWc: 0) == nil)
        #expect(PrixInstallation.estimer(puissanceKWc: -2) == nil)
    }

    @Test func listeVideRenvoieNil() {
        #expect(PrixInstallation.estimer(puissanceKWc: 5, points: []) == nil)
    }
    
    @Test func detecteLesPuissancesHorsPlage() {
        #expect(PrixInstallation.estHorsPlage(puissanceKWc: 2))
        #expect(!PrixInstallation.estHorsPlage(puissanceKWc: 3))
        #expect(!PrixInstallation.estHorsPlage(puissanceKWc: 9))
        #expect(PrixInstallation.estHorsPlage(puissanceKWc: 12))
        #expect(!PrixInstallation.estHorsPlage(puissanceKWc: 5, points: []))
    }
}
