import Foundation
import Observation

@Observable
final class LieuSelectionne {
    var nom: String?
    var latitude: Double?
    var longitude: Double?

    // true quand la feuille de choix du lieu est ouverte
    var montrerChoix = false

    // true quand le menu (favoris, sources) est ouvert
    var montrerMenu = false

    var estChoisi: Bool { latitude != nil && longitude != nil }

    // change quand le lieu change, sert a recharger les ecrans
    var cle: String { "\(latitude ?? 0);\(longitude ?? 0)" }

    func choisir(nom: String, latitude: Double, longitude: Double) {
        self.nom = nom
        self.latitude = latitude
        self.longitude = longitude
        montrerChoix = false
        montrerMenu = false
    }
}
