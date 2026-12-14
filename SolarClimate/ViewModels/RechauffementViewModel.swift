import Foundation
import Observation

// resultat affiche par F1
struct ResultatRechauffement {
    let annees: [ValeurAnnuelle]
    let moyenne: Double
    let pente: Double          // degres par an (droite de tendance)
    let total: Double          // rechauffement depuis la premiere annee

    var parDecennie: Double { pente * 10 }
    var premiereAnnee: Int { annees.first?.annee ?? 0 }
    var derniereAnnee: Int { annees.last?.annee ?? 0 }
}

// ViewModel de F1
@MainActor
@Observable
final class RechauffementViewModel {
    private(set) var state: LoadState<ResultatRechauffement> = .idle
    private(set) var depuisCache = false
    private let service: PowerService

    init(service: PowerService = PowerService()) {
        self.service = service
    }

    func load(latitude: Double, longitude: Double) async {
        state = .loading
        do {
            let donnees = try await service.donnees(latitude: latitude, longitude: longitude)
            let annees = donnees.temperaturesAnnuelles()
            depuisCache = donnees.depuisCache
            state = .loaded(ResultatRechauffement(annees: annees,
                                                  moyenne: moyenne(annees),
                                                  pente: calculerPente(annees),
                                                  total: calculerRechauffement(annees)))
        } catch let error as NetworkError where error.isCancellation {
            // requete annulee (changement de lieu)
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}
