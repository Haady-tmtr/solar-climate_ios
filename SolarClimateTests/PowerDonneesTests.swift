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
          },
          "ALLSKY_SFC_SW_DWN": {
            "202001": 1.2, "202002": 2.0, "202013": 3.0,
            "202101": 1.0, "202102": -999.0, "202113": 3.5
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

    /*@Test func ensoleillementMensuel() throws {
        let mois = try lireDonnees().ensoleillementMensuel()
        #expect(mois.count == 12)
        // janvier : (1.2 + 1.0) / 2
        #expect(mois[0] > 1.09 && mois[0] < 1.11)
        // fevrier : le -999 est ignore donc 2.0
        #expect(mois[1] == 2.0)
        // mars : pas de donnee
        #expect(mois[2] == 0)
    }*/
}
