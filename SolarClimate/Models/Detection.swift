import Foundation

struct Detection: Identifiable {
    let id = UUID()
    let latitude: Double
    let longitude: Double
    let date: Date
    // puissance du feu en MW
    let frp: Double
    let confiance: String
}
