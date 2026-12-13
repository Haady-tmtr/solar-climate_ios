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

    @Test func leRectangleEstCentreSurLePoint() {
        let r = rectangleAutour(latitude: 47.9, longitude: 1.91, rayonKm: 30)!
        #expect(abs((r.nord + r.sud) / 2 - 47.9) < 1e-9)
        #expect(abs((r.est + r.ouest) / 2 - 1.91) < 1e-9)
    }

    @Test func formatPourFIRMSUtiliseLePointDecimal() {
        let r = rectangleAutour(latitude: 0, longitude: 0, rayonKm: kmParDegreDeLatitude)!
        #expect(r.pourFIRMS == "-1.0000,-1.0000,1.0000,1.0000")
    }

    @Test func entreesInvalidesRenvoientNil() {
        #expect(rectangleAutour(latitude: 95, longitude: 0, rayonKm: 10) == nil)
        #expect(rectangleAutour(latitude: 0, longitude: 200, rayonKm: 10) == nil)
        #expect(rectangleAutour(latitude: 0, longitude: 0, rayonKm: 0) == nil)
    }

    @Test func leRectangleEstTronqueAuxBornes() {
        let r = rectangleAutour(latitude: 89, longitude: 179.9, rayonKm: 500)!
        #expect(r.nord <= 90)
        #expect(r.est <= 180)
    }
}
