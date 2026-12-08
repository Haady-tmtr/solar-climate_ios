import MapKit

// Recherche d'un lieu a partir d'un texte (ville, adresse, pays)
// Repris du cours chapitre 11.3.3 (MapKitPlaceSearch)
struct RechercheLieuService {
    func rechercher(_ texte: String) async throws -> [MKMapItem] {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = texte
        request.resultTypes = [.address, .pointOfInterest]

        do {
            let response = try await MKLocalSearch(request: request).start()
            return response.mapItems
        } catch let error as MKError where error.code == .placemarkNotFound {
            // aucun resultat : on renvoie une liste vide
            return []
        }
    }
}

// Repris du cours chapitre 11.3.2 : coordonnees et adresse d'un MKMapItem
extension MKMapItem {
    var mapCoordinate: CLLocationCoordinate2D {
        if #available(iOS 26, *) {
            return location.coordinate
        } else {
            return placemark.coordinate
        }
    }

    var displaySubtitle: String? {
        if #available(iOS 26, *) {
            return address?.shortAddress ?? address?.fullAddress
        } else {
            return placemark.title
        }
    }
}
