//
//  DecoupagePeriodeTests.swift
//  SolarClimate
//
//  Created by tplocal on 13/12/2026.
//

import Testing
import Foundation
@testable import SolarClimate

struct DecoupagePeriodeTests {

    private func jour(_ annee: Int, _ mois: Int, _ jour: Int) -> Date {
        calendrierUTC.date(from: DateComponents(year: annee, month: mois, day: jour))!
    }

    private func decouper(_ debut: Date, _ fin: Date, par n: Int = 5) -> [FenetreFIRMS]? {
        decouperPeriode(du: debut, au: fin, joursParFenetre: n, calendrier: calendrierUTC)
    }

    @Test func unSeulJour() {
        let f = decouper(jour(2026, 6, 1), jour(2026, 6, 1))!
        #expect(f.count == 1)
        #expect(f[0].nombreDeJours == 1)
        #expect(f[0].dateFIRMS == "2026-06-01")
    }

    @Test func cinqJoursTiennentDansUneFenetre() {
        let f = decouper(jour(2026, 6, 1), jour(2026, 6, 5))!
        #expect(f.map(\.nombreDeJours) == [5])
    }

    @Test func sixJoursDonnentDeuxFenetres() {
        let f = decouper(jour(2026, 6, 1), jour(2026, 6, 6))!
        #expect(f.map(\.nombreDeJours) == [5, 1])
        #expect(f[1].dateFIRMS == "2026-06-06")
    }

    @Test func unEteEntier() {
        // 1er juin au 31 aout : 92 jours = 18 fenetres de 5 + 1 fenetre de 2
        let f = decouper(jour(2026, 6, 1), jour(2026, 8, 31))!
        #expect(f.count == 19)
        #expect(f.map(\.nombreDeJours).reduce(0, +) == 92)
        #expect(f.last?.nombreDeJours == 2)
        #expect(f.last?.dateFIRMS == "2026-08-30")
    }

    @Test func lesFenetresSeSuiventSansTrouNiChevauchement() {
        let f = decouper(jour(2026, 6, 1), jour(2026, 8, 31))!
        for i in 0..<(f.count - 1) {
            let suivant = calendrierUTC.date(byAdding: .day, value: f[i].nombreDeJours, to: f[i].debut)!
            #expect(suivant == f[i + 1].debut)
        }
    }

    @Test func lHeureEstIgnoree() {
        let matin = calendrierUTC.date(from: DateComponents(year: 2026, month: 6, day: 1, hour: 3))!
        let soir = calendrierUTC.date(from: DateComponents(year: 2026, month: 6, day: 1, hour: 22))!
        let f = decouper(matin, soir)!
        #expect(f.map(\.nombreDeJours) == [1])
    }

    @Test func minuitHeureLocaleNeDecalePasLeJour() {
        // 1er juin 00:00 a Paris = 31 mai 22:00 UTC : le jour choisi doit rester le 1er juin
        var paris = Calendar(identifier: .gregorian)
        paris.timeZone = TimeZone(identifier: "Europe/Paris")!
        let minuitParis = paris.date(from: DateComponents(year: 2026, month: 6, day: 1))!

        let f = decouperPeriode(du: minuitParis, au: minuitParis, calendrier: paris)!
        #expect(f[0].dateFIRMS == "2026-06-01")
    }

    @Test func entreesInvalidesRenvoientNil() {
        #expect(decouper(jour(2026, 6, 10), jour(2026, 6, 1)) == nil)          // periode inversee
        #expect(decouper(jour(2026, 6, 1), jour(2026, 6, 10), par: 0) == nil)
        #expect(decouper(jour(2026, 6, 1), jour(2026, 6, 10), par: 6) == nil)  // l'API plafonne a 5 jours
    }
}
