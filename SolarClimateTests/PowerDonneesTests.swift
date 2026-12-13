import Testing
import Foundation
@testable import SolarClimate

struct PowerDonneesTests {
    // faux json avec la meme forme que la reponse de la nasa
    let json = """
    {
      "properties": {
        "parameter": {
          "T2M": {
            "202001": 4.0, "202013": 12.0,
            "202101": 2.0, "202113": 11.0,
            "202213": -999.0
          }
        }
      }
    }
    """

    func lireDonnees() throws -> PowerDonnees {
        let reponse = try JSONDecoder().decode(PowerReponse.self, from: Data(json.utf8))
        return PowerDonnees(mesures: reponse.properties.parameter)
    }

    @Test func temperaturesAnnuelles() throws {
        let annees = try lireDonnees().temperaturesAnnuelles()
        // 2022 vaut -999 donc il reste 2 annees
        #expect(annees.count == 2)
        #expect(annees[0].annee == 2020)
        #expect(annees[0].valeur == 12.0)
        #expect(annees[1].annee == 2021)
        #expect(annees[1].valeur == 11.0)
    }
}
