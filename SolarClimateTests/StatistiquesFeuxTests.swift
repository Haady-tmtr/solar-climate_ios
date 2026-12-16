//
//  StatistiquesFeuxTests.swift
//  SolarClimate
//
//  Created by tplocal on 13/12/2026.
//


import Testing
import Foundation
@testable import SolarClimate

struct StatistiquesFeuxTests {

    private func date(_ jour: Int, _ heure: Int = 12, _ minute: Int = 0) -> Date {
        calendrierUTC.date(from: DateComponents(year: 2025, month: 7, day: jour,
                                                hour: heure, minute: minute))!
    }

    private func detection(jour: Int, heure: Int = 12, minute: Int = 0, frp: Double = 10) -> Detection {
        Detection(latitude: 45, longitude: 1, date: date(jour, heure, minute), frp: frp, confiance: "n")
    }

    @Test func jourLePlusActif() {
        let detections = [
            detection(jour: 14), detection(jour: 14),
            detection(jour: 15, heure: 1), detection(jour: 15, heure: 12), detection(jour: 15, heure: 23),
            detection(jour: 16)
        ]
        let r = resumerFeux(detections)
        #expect(r.jourLePlusActif == date(15, 0))     // minuit UTC du 15
        #expect(r.nombreJourLePlusActif == 3)
    }

}
