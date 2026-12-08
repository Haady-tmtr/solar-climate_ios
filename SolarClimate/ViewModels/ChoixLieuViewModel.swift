import SwiftUI
import MapKit

// ViewModel de l'ecran de choix du lieu
// (meme principe que PlaceSearchViewModel dans le cours chapitre 11.4.2)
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

        // on cadre la carte sur tous les resultats
        withAnimation { position = .automatic }
    }

    // nom affiche pour un point choisi sur la carte ou par le gps
    // ex : "ce point (47,90 ; 1,90)"
    func nomPoint(_ coordonnee: CLLocationCoordinate2D) -> String {
        let lat = coordonnee.latitude.formatted(.number.precision(.fractionLength(2)))
        let lon = coordonnee.longitude.formatted(.number.precision(.fractionLength(2)))
        return "ce point (\(lat) ; \(lon))"
    }
}
