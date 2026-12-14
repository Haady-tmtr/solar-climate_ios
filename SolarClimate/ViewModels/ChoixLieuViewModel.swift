import SwiftUI
import MapKit

// ViewModel du choix du lieu
@MainActor
@Observable
final class ChoixLieuViewModel {
    var texte = ""
    var position: MapCameraPosition = .automatic
    private(set) var resultats: [MKMapItem] = []
    private(set) var enRecherche = false
    private(set) var aucunResultat = false

    private let service = RechercheLieuService()

    func rechercher() async {
        let recherche = texte.trimmingCharacters(in: .whitespaces)
        if recherche.isEmpty {
            return
        }
        enRecherche = true
        aucunResultat = false
        resultats = (try? await service.rechercher(recherche)) ?? []
        enRecherche = false
        aucunResultat = resultats.isEmpty

        // cadre la carte sur les resultats
        withAnimation { position = .automatic }
    }

    // nom d'un point touche sur la carte
    func nomPoint(_ coordonnee: CLLocationCoordinate2D) -> String {
        let lat = coordonnee.latitude.formatted(.number.precision(.fractionLength(2)))
        let lon = coordonnee.longitude.formatted(.number.precision(.fractionLength(2)))
        return "ce point (\(lat) ; \(lon))"
    }
}
