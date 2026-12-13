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

    // MARK: lecture de data_availability

    @Test func litLesDisponibilites() throws {
        let plages = try lireDisponibilites(csv: disponibilitesTest)
        #expect(plages.count == 12)
        #expect(plages["VIIRS_NOAA20_SP"] == PlageSource(debut: utc(2018, 4, 1), fin: utc(2026, 8, 31)))
        #expect(plages["VIIRS_NOAA20_NRT"]?.debut == utc(2026, 9, 1))
    }

    @Test func unMessageDErreurLeveUneErreur() {
        #expect(throws: ErreurCSV.self) { try lireDisponibilites(csv: "Invalid MAP_KEY.") }
        #expect(throws: ErreurCSV.self) { try lireDisponibilites(csv: "") }
    }

    // MARK: choix de la source

    @Test func unEteEntierEnArchive() {
        let requetes = plan(utc(2026, 6, 1), utc(2026, 8, 31))
        #expect(requetes.count == 19)
        #expect(requetes.allSatisfy { $0.source == "SP" })
        #expect(requetes.map(\.fenetre.nombreDeJours).reduce(0, +) == 92)
    }

    @Test func uneFenetreACheval() {
        // 30 aout -> 3 septembre : 2 jours d'archive, puis 3 jours de quasi reel
        let requetes = plan(utc(2026, 8, 30), utc(2026, 9, 3))
        #expect(requetes == [
            RequeteFIRMS(source: "SP", fenetre: FenetreFIRMS(debut: utc(2026, 8, 30), nombreDeJours: 2)),
            RequeteFIRMS(source: "NRT", fenetre: FenetreFIRMS(debut: utc(2026, 9, 1), nombreDeJours: 3))
        ])
    }

    @Test func toutEnQuasiReel() {
        let requetes = plan(utc(2026, 12, 1), utc(2026, 12, 5))
        #expect(requetes == [
            RequeteFIRMS(source: "NRT", fenetre: FenetreFIRMS(debut: utc(2026, 12, 1), nombreDeJours: 5))
        ])
    }

    @Test func lesJoursFutursSontIgnores() {
        // le quasi reel s'arrete au 13 : les 14 et 15 n'existent pas encore
        let requetes = plan(utc(2026, 12, 12), utc(2026, 12, 15))
        #expect(requetes == [
            RequeteFIRMS(source: "NRT", fenetre: FenetreFIRMS(debut: utc(2026, 12, 12), nombreDeJours: 2))
        ])
    }

    @Test func avantLesPremieresDonneesRienAInterroger() {
        #expect(plan(utc(2010, 7, 1), utc(2010, 7, 5)).isEmpty)
    }

    @Test func unTrouEntreLesDeuxSourcesEstIgnore() {
        // le quasi reel ne commence que le 2 septembre : le 1er septembre n'est couvert par personne
        let tardif = SourceFIRMS(nom: "NRT", plage: PlageSource(debut: utc(2026, 9, 2), fin: utc(2026, 12, 13)))
        let requetes = plan(utc(2026, 8, 30), utc(2026, 9, 3), tempsReel: tardif)
        #expect(requetes == [
            RequeteFIRMS(source: "SP", fenetre: FenetreFIRMS(debut: utc(2026, 8, 30), nombreDeJours: 2)),
            RequeteFIRMS(source: "NRT", fenetre: FenetreFIRMS(debut: utc(2026, 9, 2), nombreDeJours: 2))
        ])
    }

    @Test func lArchivePrimeEnCasDeChevauchement() {
        let precoce = SourceFIRMS(nom: "NRT", plage: PlageSource(debut: utc(2026, 8, 25), fin: utc(2026, 12, 13)))
        let requetes = plan(utc(2026, 8, 30), utc(2026, 8, 31), tempsReel: precoce)
        #expect(requetes.map(\.source) == ["SP"])
    }
}
