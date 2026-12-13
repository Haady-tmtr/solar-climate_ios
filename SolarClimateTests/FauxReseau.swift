import Foundation
@testable import SolarClimate

// Faux reseau pour les tests : renvoie toujours la meme reponse, sans internet.
// On le donne a l'APIClient a la place du vrai reseau (URLSession de test).
nonisolated final class FauxReseau: URLProtocol {
    nonisolated(unsafe) static var codeHTTP = 200
    nonisolated(unsafe) static var reponse = Data()
    // adresse de la derniere requete recue (pour verifier l'url construite)
    nonisolated(unsafe) static var derniereURL: URL?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        FauxReseau.derniereURL = request.url
        let http = HTTPURLResponse(url: request.url!, statusCode: FauxReseau.codeHTTP,
                                   httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: http, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: FauxReseau.reponse)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}

    // un PowerService qui passe par le faux reseau
    static func powerService() -> PowerService {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [FauxReseau.self]
        let client = APIClient(baseURL: URL(string: "https://power.larc.nasa.gov")!,
                               session: URLSession(configuration: configuration))
        return PowerService(client: client)
    }
}

// petite reponse nasa pour les tests : 2020 a 12 degres, 2021 a 14 degres
let reponseNasaTest = """
{
  "properties": {
    "parameter": {
      "T2M": { "202001": 4.0, "202013": 12.0, "202101": 6.0, "202113": 14.0 },
      "ALLSKY_SFC_SW_DWN": { "202001": 1.0, "202013": 3.0, "202101": 2.0, "202113": 3.5 }
    }
  }
}
"""
