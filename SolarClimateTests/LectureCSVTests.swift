//
//  LectureCSVTests.swift
//  SolarClimate
//
//  Created by tplocal on 13/12/2026.
//

import Testing
import Foundation
@testable import SolarClimate

struct LectureCSVTests {

    // vraie reponse de l'API (VIIRS_SNPP_SP, 2025-07-15), tronquee a 5 detections
    private let csv = """
    latitude,longitude,bright_ti4,scan,track,acq_date,acq_time,satellite,instrument,confidence,version,bright_ti5,frp,daynight,type
    45.46983,1.04358,367,0.33,0.55,2025-07-15,1157,N,VIIRS,h,2,300.49,11.6,D,0
    45.46544,1.05182,352.93,0.36,0.58,2025-07-15,1338,N,VIIRS,n,2,300.08,16.33,D,0
    45.46564,1.05643,352.69,0.36,0.58,2025-07-15,1338,N,VIIRS,n,2,295.45,18.72,D,0
    45.47047,1.04239,339.84,0.36,0.58,2025-07-15,1338,N,VIIRS,n,2,293.45,5.07,D,0
    45.47066,1.04687,355.18,0.36,0.58,2025-07-15,1338,N,VIIRS,n,2,296.2,16.33,D,0
    """

    private func utc(_ h: Int, _ m: Int) -> Date {
        calendrierUTC.date(from: DateComponents(year: 2025, month: 7, day: 15, hour: h, minute: m))!
    }

    @Test func litLesCinqDetectionsDeLEchantillon() throws {
        let detections = try lireDetections(csv: csv)
        #expect(detections.count == 5)

        let premiere = detections[0]
        #expect(premiere.latitude == 45.46983)
        #expect(premiere.longitude == 1.04358)
        #expect(premiere.frp == 11.6)
        #expect(premiere.confiance == "h")
        #expect(premiere.date == utc(11, 57))

        #expect(detections[1].frp == 16.33)
        #expect(detections[1].confiance == "n")
        #expect(detections[1].date == utc(13, 38))
    }

    @Test func enTeteSeuleDonneUneListeVide() throws {
        let enTete = "latitude,longitude,bright_ti4,scan,track,acq_date,acq_time,satellite,instrument,confidence,version,bright_ti5,frp,daynight,type"
        #expect(try lireDetections(csv: enTete).isEmpty)
    }

    @Test func unMessageDErreurLeveUneErreur() {
        #expect(throws: ErreurCSV.self) { try lireDetections(csv: "Invalid MAP_KEY.") }
        #expect(throws: ErreurCSV.self) { try lireDetections(csv: "") }
    }

    @Test func uneLigneIllisibleEstIgnoree() throws {
        let texte = """
        latitude,longitude,acq_date,acq_time,confidence,frp
        abc,1.0,2025-07-15,1157,n,10.0
        45.0,1.0,2025-07-15,1157,n
        45.0,1.0,2025-07-15,1157,n,10.0
        """
        let detections = try lireDetections(csv: texte)
        #expect(detections.count == 1)
        #expect(detections[0].frp == 10.0)
    }

    @Test func lOrdreDesColonnesNImportePas() throws {
        let texte = "frp,confidence,acq_time,acq_date,longitude,latitude\n10.5,n,0007,2025-07-15,1.0,45.0"
        let detections = try lireDetections(csv: texte)
        #expect(detections.count == 1)
        #expect(detections[0].latitude == 45.0)
        #expect(detections[0].date == utc(0, 7))
    }

    @Test func finsDeLigneWindows() throws {
        let texte = "latitude,longitude,acq_date,acq_time,confidence,frp\r\n45.0,1.0,2025-07-15,1157,n,10.0\r\n"
        #expect(try lireDetections(csv: texte).count == 1)
    }

    @Test func heureSansZeroDevant() {
        #expect(dateAcquisition(jour: "2025-07-15", heure: "7") == utc(0, 7))
        #expect(dateAcquisition(jour: "2025-07-15", heure: "0007") == utc(0, 7))
    }

    @Test func dateOuHeureInvalidesRenvoientNil() {
        #expect(dateAcquisition(jour: "2025-07-15", heure: "2460") == nil)
        #expect(dateAcquisition(jour: "2025-07", heure: "1157") == nil)
        #expect(dateAcquisition(jour: "n'importe quoi", heure: "1157") == nil)
    }
}
