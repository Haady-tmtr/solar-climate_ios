//
//  FIRMSServicesTests.swift
//  SolarClimate
//
//  Created by tplocal on 13/12/2026.
//

import Testing
import Foundation
@testable import SolarClimate

// Faux reseau FIRMS : la reponse depend de l'URL demandee, et on garde la liste des URL reçues.
nonisolated final class FauxReseauFIRMS: URLProtocol {
    nonisolated(unsafe) static var reponse: (URL) -> (code: Int, corps: String) = { _ in (200, "") }
    nonisolated(unsafe) static var urls: [URL] = []
    private static let verrou = NSLock()

    static func remettreAZero() {
        verrou.lock(); urls = []; verrou.unlock()
        reponse = reponseParDefaut
    }

    static func urlsRecues() -> [URL] {
        verrou.lock(); defer { verrou.unlock() }
        return urls
    }

    // data_availability : la vraie reponse. Zone : une detection a la date demandee.
    static func reponseParDefaut(_ url: URL) -> (code: Int, corps: String) {
        if url.absoluteString.contains("data_availability") { return (200, disponibilitesTest) }
        return (200, "latitude,longitude,acq_date,acq_time,confidence,frp\n45.0,1.0,\(url.lastPathComponent),1200,n,10.0")
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        let url = request.url!
        Self.verrou.lock(); Self.urls.append(url); Self.verrou.unlock()

        let (code, corps) = Self.reponse(url)
        let http = HTTPURLResponse(url: url, statusCode: code, httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: http, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(corps.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}

    static func service(cle: String? = "CLE_DE_TEST") -> FIRMSService {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [FauxReseauFIRMS.self]
        let client = APIClient(baseURL: URL(string: "https://firms.modaps.eosdis.nasa.gov")!,
                               session: URLSession(configuration: configuration))
        return FIRMSService(client: client, cle: cle)
    }
}

// les tests partagent l'etat du faux reseau : on les lance l'un après l'autre
@Suite(.serialized)
struct FIRMSServiceTests {

    // jour choisi par l'utilisateur : minuit heure locale
    private func jour(_ annee: Int, _ mois: Int, _ jour: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: annee, month: mois, day: jour))!
    }

    private let zone = rectangleAutour(latitude: 47.9, longitude: 1.91, rayonKm: 50)!.pourFIRMS

    private func appeler(du: Date, au: Date, cle: String? = "CLE_DE_TEST") async throws -> [Detection] {
        try await FauxReseauFIRMS.service(cle: cle)
            .detections(latitude: 47.9, longitude: 1.91, rayonKm: 50, du: du, au: au)
    }

    private func urlsDeZone() -> [String] {
        FauxReseauFIRMS.urlsRecues().map(\.absoluteString).filter { $0.contains("/api/area/") }
    }

    @Test func unEteEntier() async throws {
        FauxReseauFIRMS.remettreAZero()
        let detections = try await appeler(du: jour(2026, 6, 1), au: jour(2026, 8, 31))

        let urls = urlsDeZone()
        #expect(urls.count == 19)
        #expect(urls.allSatisfy { $0.contains("VIIRS_NOAA20_SP") && $0.contains(zone) })
        #expect(FauxReseauFIRMS.urlsRecues().filter { $0.absoluteString.contains("data_availability") }.count == 1)

        #expect(detections.count == 19)   // le faux reseau renvoie une detection par requete
        #expect(detections.map(\.date) == detections.map(\.date).sorted())
    }

    @Test func uneFenetreACheval() async throws {
        FauxReseauFIRMS.remettreAZero()
        _ = try await appeler(du: jour(2026, 8, 30), au: jour(2026, 9, 3))

        let urls = urlsDeZone()
        #expect(urls.count == 2)
        #expect(urls.contains { $0.hasSuffix("/VIIRS_NOAA20_SP/\(zone)/2/2026-08-30") })
        #expect(urls.contains { $0.hasSuffix("/VIIRS_NOAA20_NRT/\(zone)/3/2026-09-01") })
    }

    @Test func cleManquante() async {
        FauxReseauFIRMS.remettreAZero()
        await #expect(throws: ErreurFIRMS.cleManquante) {
            try await appeler(du: jour(2026, 6, 1), au: jour(2026, 6, 5), cle: nil)
        }
        #expect(FauxReseauFIRMS.urlsRecues().isEmpty)   // aucune requete envoyee
    }

    @Test func periodeInversee() async {
        FauxReseauFIRMS.remettreAZero()
        await #expect(throws: ErreurFIRMS.periodeInvalide) {
            try await appeler(du: jour(2026, 6, 10), au: jour(2026, 6, 1))
        }
    }

    @Test func periodeSansDonnees() async {
        FauxReseauFIRMS.remettreAZero()
        await #expect(throws: ErreurFIRMS.periodeNonCouverte) {
            try await appeler(du: jour(2010, 7, 1), au: jour(2010, 7, 5))
        }
    }

    @Test func uneRequeteEnEchecFaitToutEchouer() async {
        FauxReseauFIRMS.remettreAZero()
        FauxReseauFIRMS.reponse = { url in
            // la deuxieme fenetre (commence le 6 juin) repond 500
            if url.absoluteString.contains("/api/area/") && url.lastPathComponent == "2026-06-06" {
                return (500, "")
            }
            return FauxReseauFIRMS.reponseParDefaut(url)
        }
        await #expect(throws: NetworkError.self) {
            try await appeler(du: jour(2026, 6, 1), au: jour(2026, 6, 20))
        }
    }

    @Test func cleInvalideDonneUneErreurClaire() async {
        FauxReseauFIRMS.remettreAZero()
        FauxReseauFIRMS.reponse = { _ in (200, "Invalid MAP_KEY.") }
        await #expect(throws: ErreurFIRMS.reponseInattendue) {
            try await appeler(du: jour(2026, 6, 1), au: jour(2026, 6, 5))
        }
    }
}
