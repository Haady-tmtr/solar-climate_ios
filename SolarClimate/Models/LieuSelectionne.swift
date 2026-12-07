import Foundation
import Observation

/// Lieu choisi par l'utilisateur, partagé entre les 4 onglets.
/// Contrat commun : ne pas renommer les propriétés sans prévenir le binôme.
@Observable
final class LieuSelectionne {
    var nom: String?
    var latitude: Double?
    var longitude: Double?

    var estChoisi: Bool { latitude != nil && longitude != nil }
}
