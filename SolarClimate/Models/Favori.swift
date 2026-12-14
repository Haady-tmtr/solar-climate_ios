import Foundation
import SwiftData

// lieu favori enregistre avec SwiftData
@Model
final class Favori {
    var nom: String
    var latitude: Double
    var longitude: Double
    var ajouteLe: Date

    init(nom: String, latitude: Double, longitude: Double) {
        self.nom = nom
        self.latitude = latitude
        self.longitude = longitude
        self.ajouteLe = .now
    }
}
