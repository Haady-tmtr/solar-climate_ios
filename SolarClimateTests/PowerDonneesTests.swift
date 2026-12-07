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
            "202001": 4.0, "202002": 6.0, "202013": 12.0,
            "202101": 2.0, "202102": -999.0, "202113": 11.0,
            "202213": -999.0
          }
        }
      }
    }
    """

    func lireDonnees() throws -> PowerDonnees {
        let reponse = try JSONDecoder().decode(PowerReponse.self, from: Data(json.utf8))
        return PowerDonnees(parametres: reponse.properties.parameter)
    }

    @Test func moyennesAnnuelles() throws {
        let annees = try lireDonnees().annuelles("T2M")
        #expect(annees.count == 2)
        #expect(annees[0].annee == 2020)
        #expect(annees[0].valeur == 12.0)
        #expect(annees[1].annee == 2021)
    }

    @Test func moyennesParMois() throws {
        let mois = try lireDonnees().moyennesMensuelles("T2M")
        #expect(mois.count == 12)
        #expect(mois[0] == 3.0)
        #expect(mois[1] == 6.0)
    }

    @Test func parametreQuiNexistePas() throws {
        #expect(try lireDonnees().annuelles("XXX").isEmpty)
    }
}
