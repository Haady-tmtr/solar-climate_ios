import Foundation
import Observation

@Observable
final class LieuSelectionne {
    var nom: String?
    var latitude: Double?
    var longitude: Double?

    // feuille de choix du lieu ouverte
    var montrerChoix = false

    // menu ouvert
    var montrerMenu = false

    var estChoisi: Bool { latitude != nil && longitude != nil }

    // change avec le lieu, sert a recharger les ecrans
    var cle: String { "\(latitude ?? 0);\(longitude ?? 0)" }

    func choisir(nom: String, latitude: Double, longitude: Double) {
        self.nom = nom
        self.latitude = latitude
        self.longitude = longitude
        montrerChoix = false
        montrerMenu = false
    }
}
