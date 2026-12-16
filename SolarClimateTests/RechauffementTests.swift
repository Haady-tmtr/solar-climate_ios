import Testing
import Foundation
@testable import SolarClimate

// .serialized : les tests passent l'un apres l'autre car ils partagent le faux reseau
@Suite(.serialized)
struct RechauffementTests {

    @Test func viewModelCalculeLeResultat() async {
        FauxReseau.codeHTTP = 200
        FauxReseau.reponse = Data(reponseNasaTest.utf8)
        let viewModel = RechauffementViewModel(service: FauxReseau.powerService())

        await viewModel.load(latitude: 11, longitude: 21)

        if case .loaded(let resultat) = viewModel.state {
            #expect(resultat.annees.count == 2)
            #expect(resultat.moyenne == 13)
            #expect(resultat.pente == 2)            // +2 degres en 1 an
            #expect(resultat.parDecennie == 20)
            #expect(resultat.total == 2)
        } else {
            Issue.record("le chargement aurait du reussir")
        }
    }

}
