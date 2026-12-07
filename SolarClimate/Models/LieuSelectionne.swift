import Foundation
import Observation

@Observable
final class LieuSelectionne {
    var nom: String?
    var latitude: Double?
    var longitude: Double?

    var estChoisi: Bool { latitude != nil && longitude != nil }
}
