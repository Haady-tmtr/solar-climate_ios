import Foundation
import Observation

// resultat affiche par F4
struct ResultatFeux {
    let detections: [Detection]
    let resume: ResumeFeux

    // au plus 1000 points sur la carte (les plus forts)
    var detectionsAffichees: [Detection] {
        if detections.count <= 1000 {
            return detections
        }
        let triees = detections.sorted { $0.frp > $1.frp }
        return Array(triees.prefix(1000))
    }
}

// ViewModel de F4
@MainActor
@Observable
final class FeuxViewModel {
    private(set) var state: LoadState<ResultatFeux> = .idle

    var rayonKm = 25.0
    var debut: Date
    var fin: Date

    private let service: FIRMSService

    init(service: FIRMSService = FIRMSService()) {
        self.service = service

        // par defaut : l'ete dernier
        let maintenant = Date()
        var annee = Calendar.current.component(.year, from: maintenant)
        let mois = Calendar.current.component(.month, from: maintenant)
        if mois < 9 {
            annee -= 1
        }
        debut = Calendar.current.date(from: DateComponents(year: annee, month: 7, day: 1)) ?? maintenant
        fin = Calendar.current.date(from: DateComponents(year: annee, month: 8, day: 31)) ?? maintenant
    }

    func load(latitude: Double, longitude: Double) async {
        state = .loading
        do {
            let detections = try await service.detections(latitude: latitude, longitude: longitude,
                                                          rayonKm: rayonKm, du: debut, au: fin)
            state = .loaded(ResultatFeux(detections: detections, resume: resumerFeux(detections)))
        } catch let error as NetworkError where error.isCancellation {
            // requete annulee (changement de lieu)
        } catch is CancellationError {
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}
