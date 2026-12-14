import MapKit

// recherche d'un lieu par texte
struct RechercheLieuService {
    func rechercher(_ texte: String) async throws -> [MKMapItem] {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = texte
        request.resultTypes = [.address, .pointOfInterest]

        do {
            let response = try await MKLocalSearch(request: request).start()
            return response.mapItems
        } catch let error as MKError where error.code == .placemarkNotFound {
            return []
        }
    }
}

// coordonnees et adresse d'un lieu trouve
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
