import Foundation

/// Une détection de feu (un pixel chaud vu par satellite), issue de NASA FIRMS.
/// Contrat commun entre le service FIRMS (Mohamed) et la carte F4 (Massinissa).
struct Detection: Identifiable {
    let id = UUID()
    let latitude: Double
    let longitude: Double
    let date: Date
    /// Puissance radiative du feu, en MW.
    let frp: Double
    let confiance: String
}
