//
//  GeometrieTests.swift
//  SolarClimate
//
//  Created by tplocal on 13/12/2026.
//

import Testing
@testable import SolarClimate

struct GeometrieTests {

    @Test func aLEquateurLesDeuxDimensionsSontEgales() {
        let r = rectangleAutour(latitude: 0, longitude: 10, rayonKm: 50)!
        let hauteur = r.nord - r.sud
        let largeur = r.est - r.ouest
        #expect(abs(hauteur - 0.8993) < 0.001)     // 100 km / 111,195 km par degre
        #expect(abs(largeur - hauteur) < 1e-9)
    }

    @Test func aLatitude60LaLargeurEnDegresEstDoublee() {
        // cos(60 deg) = 0,5 : un degre de longitude est deux fois plus court
        let r = rectangleAutour(latitude: 60, longitude: 10, rayonKm: 50)!
        #expect(abs((r.est - r.ouest) / (r.nord - r.sud) - 2.0) < 1e-6)
    }

}
