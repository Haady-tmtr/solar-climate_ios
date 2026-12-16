//
//  PrixInstallationTests.swift
//  SolarClimate
//
//  Created by tplocal on 12/12/2026.
//

import Testing
@testable import SolarClimate

struct PrixInstallationTests {

    @Test func interpolationEntreDeuxPoints() {
        // 4,5 = milieu de 3 et 6 : milieu de 7 500 et 12 500
        #expect(abs(PrixInstallation.estimer(puissanceKWc: 4.5)! - 10_000) < 0.01)
        // 7,5 = milieu de 6 et 9 : milieu de 12 500 et 17 000
        #expect(abs(PrixInstallation.estimer(puissanceKWc: 7.5)! - 14_750) < 0.01)
    }

    @Test func detecteLesPuissancesHorsPlage() {
        #expect(PrixInstallation.estHorsPlage(puissanceKWc: 2))
        #expect(!PrixInstallation.estHorsPlage(puissanceKWc: 3))
        #expect(!PrixInstallation.estHorsPlage(puissanceKWc: 9))
        #expect(PrixInstallation.estHorsPlage(puissanceKWc: 12))
        #expect(!PrixInstallation.estHorsPlage(puissanceKWc: 5, points: []))
    }
}
