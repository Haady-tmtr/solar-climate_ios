import Foundation
import Observation

@Observable
final class LieuSelectionne {
    var nom: String?
    var latitude: Double?
    var longitude: Double?

    var estChoisi: Bool { latitude != nil && longitude != nil }

    // change quand le lieu change, sert a recharger les ecrans
    var cle: String { "\(latitude ?? 0);\(longitude ?? 0)" }
}
