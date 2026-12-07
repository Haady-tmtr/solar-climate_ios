import Foundation

/// Calculs purs (sans réseau ni interface), donc testables unitairement.
enum Tendance {
    /// Pente de la droite des moindres carrés : unité de y par unité de x.
    /// Exemple : années en x, températures en y → °C par an.
    static func pente(x: [Double], y: [Double]) -> Double? {
        guard x.count == y.count, x.count >= 2 else { return nil }
        let n = Double(x.count)
        let moyenneX = x.reduce(0, +) / n
        let moyenneY = y.reduce(0, +) / n
        let numerateur = zip(x, y).reduce(0) { $0 + ($1.0 - moyenneX) * ($1.1 - moyenneY) }
        let denominateur = x.reduce(0) { $0 + ($1 - moyenneX) * ($1 - moyenneX) }
        return denominateur == 0 ? nil : numerateur / denominateur
    }
}
