//
//  SourcesFIRMSTests.swift
//  SolarClimate
//
//  Created by tplocal on 13/12/2026.
//

import Testing
import Foundation
@testable import SolarClimate

// vraie reponse de /api/data_availability/csv/<cle>/ALL (13/12/2026)
let disponibilitesTest = """
data_id,min_date,max_date
MODIS_NRT,2026-11-01,2026-12-13
MODIS_SP,2000-11-01,2026-10-31
VIIRS_NOAA20_NRT,2026-09-01,2026-12-13
VIIRS_NOAA20_SP,2018-04-01,2026-08-31
VIIRS_NOAA21_NRT,2024-01-17,2026-12-13
VIIRS_NOAA21_SP,2023-03-01,2026-08-31
VIIRS_SNPP_NRT,2026-09-01,2026-11-02
VIIRS_SNPP_SP,2012-01-20,2026-08-31
LANDSAT_NRT,2022-06-20,2026-12-13
GOES_NRT,2022-08-09,2026-12-13
BA_MODIS,2000-11-01,2026-09-01
BA_VIIRS,2012-03-01,2026-09-01
"""

struct SourcesFIRMSTests {

    private func utc(_ annee: Int, _ mois: Int, _ jour: Int) -> Date {
        calendrierUTC.date(from: DateComponents(year: annee, month: mois, day: jour))!
    }

    private var archive: SourceFIRMS {
        SourceFIRMS(nom: "SP", plage: PlageSource(debut: utc(2018, 4, 1), fin: utc(2026, 8, 31)))
    }
    private var tempsReel: SourceFIRMS {
        SourceFIRMS(nom: "NRT", plage: PlageSource(debut: utc(2026, 9, 1), fin: utc(2026, 12, 13)))
    }

    private func plan(_ du: Date, _ au: Date, tempsReel: SourceFIRMS? = nil) -> [RequeteFIRMS] {
        let fenetres = decouperPeriode(du: du, au: au, calendrier: calendrierUTC)!
        return planifierRequetes(periode: fenetres, archive: archive, tempsReel: tempsReel ?? self.tempsReel)
    }

    // lecture de data_availability

    // choix de la source

    @Test func uneFenetreACheval() {
        // 30 aout -> 3 septembre : 2 jours d'archive, puis 3 jours de quasi reel
        let requetes = plan(utc(2026, 8, 30), utc(2026, 9, 3))
        #expect(requetes == [
            RequeteFIRMS(source: "SP", fenetre: FenetreFIRMS(debut: utc(2026, 8, 30), nombreDeJours: 2)),
            RequeteFIRMS(source: "NRT", fenetre: FenetreFIRMS(debut: utc(2026, 9, 1), nombreDeJours: 3))
        ])
    }

}
