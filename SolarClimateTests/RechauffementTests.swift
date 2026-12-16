import Testing
import Foundation
@testable import SolarClimate

// .serialized : les tests passent l'un apres l'autre car ils partagent le faux reseau
@Suite(.serialized)
struct RechauffementTests {

    @Test func serviceLitLaReponseEtUtiliseLeCache() async throws {
        FauxReseau.codeHTTP = 200
        FauxReseau.reponse = Data(reponseNasaTest.utf8)
        let service = FauxReseau.powerService()

        let premier = try await service.donnees(latitude: 10, longitude: 20)
        #expect(premier.temperaturesAnnuelles().count == 2)
        #expect(premier.depuisCache == false)

        // deuxieme appel pour le meme lieu : vient du cache
        let deuxieme = try await service.donnees(latitude: 10, longitude: 20)
        #expect(deuxieme.depuisCache == true)
    }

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

    @Test func viewModelAfficheUneErreur() async {
        FauxReseau.codeHTTP = 500
        FauxReseau.reponse = Data()
        let viewModel = RechauffementViewModel(service: FauxReseau.powerService())

        await viewModel.load(latitude: 12, longitude: 22)

        if case .failed(let message) = viewModel.state {
            #expect(message == "Le serveur a répondu avec le code 500.")
        } else {
            Issue.record("le chargement aurait du echouer")
        }
    }

    // sur iOS 18, un chemin qui finit par "/" donnait ".../data//" (erreur 404 pour la CRE)
    @Test func adresseSansDoubleSlash() async throws {
        FauxReseau.codeHTTP = 200
        FauxReseau.reponse = Data("{}".utf8)
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [FauxReseau.self]
        let client = APIClient(baseURL: URL(string: "https://exemple.fr")!,
                               session: URLSession(configuration: configuration))

        _ = try await client.getTexte("api/resources/abc/data/")
        #expect(FauxReseau.derniereURL?.absoluteString == "https://exemple.fr/api/resources/abc/data/")

        _ = try await client.getTexte("api/temporal/monthly/point")
        #expect(FauxReseau.derniereURL?.absoluteString == "https://exemple.fr/api/temporal/monthly/point")
    }

    @Test func moyenneDesAnnees() {
        let valeurs = [ValeurAnnuelle(annee: 2000, valeur: 10),
                       ValeurAnnuelle(annee: 2001, valeur: 12)]
        #expect(moyenne(valeurs) == 11)
    }
}
