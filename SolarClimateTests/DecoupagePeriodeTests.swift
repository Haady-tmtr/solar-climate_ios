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

    @Test func unEteEntier() {
        // 1er juin au 31 aout : 92 jours = 18 fenetres de 5 + 1 fenetre de 2
        let f = decouper(jour(2026, 6, 1), jour(2026, 8, 31))!
        #expect(f.count == 19)
        #expect(f.map(\.nombreDeJours).reduce(0, +) == 92)
        #expect(f.last?.nombreDeJours == 2)
        #expect(f.last?.dateFIRMS == "2026-08-30")
    }

}
