import Foundation
import Observation

// Ce qu'affiche l'ecran F4 apres le chargement
struct ResultatFeux {
    let detections: [Detection]
    let resume: ResumeFeux

    // au plus 1000 points sur la carte (les plus forts), sinon elle devient trop lente
    var detectionsAffichees: [Detection] {
        if detections.count <= 1000 {
            return detections
        }
        let triees = detections.sorted { $0.frp > $1.frp }
        return Array(triees.prefix(1000))
    }
}

// ViewModel de F4 (meme principe que PostsViewModel dans le cours)
@MainActor
@Observable
final class FeuxViewModel {
    private(set) var state: LoadState<ResultatFeux> = .idle

    // les choix de l'utilisateur
    var rayonKm = 25.0
    var debut: Date
    var fin: Date

    private let service: FIRMSService

    init(service: FIRMSService = FIRMSService()) {
        self.service = service

        // par defaut : l'ete dernier (1er juillet au 31 aout)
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
            // requete annulee (on a change de lieu) : ce n'est pas une erreur
        } catch is CancellationError {
            // pareil
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}
