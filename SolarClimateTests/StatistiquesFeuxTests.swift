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

    @Test func listeVide() {
        let r = resumerFeux([])
        #expect(r.nombre == 0)
        #expect(r.jourLePlusActif == nil)
        #expect(r.nombreJourLePlusActif == 0)
        #expect(r.feuLePlusFort == nil)
    }

    @Test func compteLesDetections() {
        let r = resumerFeux([detection(jour: 14), detection(jour: 15), detection(jour: 15)])
        #expect(r.nombre == 3)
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

    @Test func egaliteDeJoursPrendLePlusAncien() {
        let detections = [detection(jour: 15), detection(jour: 15), detection(jour: 14), detection(jour: 14)]
        #expect(resumerFeux(detections).jourLePlusActif == date(14, 0))
    }

    @Test func leJourSeCompteEnUTC() {
        // 23:00 et 23:30 UTC le 15, 00:30 UTC le 16 : le 15 a 2 detections.
        // Compte en heure de Paris, 23:00 UTC serait deja le 16 (01:00) et le 16 en aurait 3.
        let detections = [detection(jour: 15, heure: 23), detection(jour: 15, heure: 23, minute: 30),
                          detection(jour: 16, heure: 0, minute: 30)]
        let r = resumerFeux(detections)
        #expect(r.jourLePlusActif == date(15, 0))
        #expect(r.nombreJourLePlusActif == 2)
    }

    @Test func feuLePlusFort() {
        let detections = [detection(jour: 14, frp: 5), detection(jour: 15, frp: 52.1), detection(jour: 16, frp: 12)]
        #expect(resumerFeux(detections).feuLePlusFort?.frp == 52.1)
    }

    @Test func egaliteDePuissancePrendLaPlusAncienne() {
        let detections = [detection(jour: 16, frp: 30), detection(jour: 14, frp: 30)]
        #expect(resumerFeux(detections).feuLePlusFort?.date == date(14))
    }

    @Test func lOrdreDeLaListeNImportePas() {
        let detections = [detection(jour: 14, frp: 30), detection(jour: 15, frp: 30),
                          detection(jour: 15, frp: 5), detection(jour: 14, frp: 5)]
        let a = resumerFeux(detections)
        let b = resumerFeux(detections.reversed())
        #expect(a.jourLePlusActif == b.jourLePlusActif)
        #expect(a.nombreJourLePlusActif == b.nombreJourLePlusActif)
        #expect(a.feuLePlusFort?.date == b.feuLePlusFort?.date)
    }
}
