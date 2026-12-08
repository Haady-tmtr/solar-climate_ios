import Foundation
import SwiftData

// Un lieu enregistre en favori, garde entre deux lancements de l'app
// (meme principe que Book dans l'exemple Librairie)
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
