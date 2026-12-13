//
//  Geometrie.swift
//  SolarClimate
//
//  Created by tplocal on 13/12/2026.
//

import Foundation

struct RectangleGeographique: Equatable {
    let ouest: Double
    let sud: Double
    let est: Double
    let nord: Double

    /// Format attendu par l'API FIRMS : west,south,east,north.
    /// String(format:) utilise toujours le point decimal (pas celui de la langue de l'appareil),
    /// sinon l'URL serait invalide avec une virgule.
    var pourFIRMS: String {
        String(format: "%.4f,%.4f,%.4f,%.4f", ouest, sud, est, nord)
    }
}

/// Longueur d'un degre de latitude (terre spherique de rayon 6 371 km), environ 111,195 km.
let kmParDegreDeLatitude = 2 * Double.pi * 6_371.0 / 360.0


/// - Latitude : 1 degre = kmParDegreDeLatitude partout.
/// - Longitude : 1 degre mesure kmParDegreDeLatitude x cos(latitude), donc plus de degres a haute latitude.
func rectangleAutour(latitude: Double, longitude: Double, rayonKm: Double) -> RectangleGeographique? {
    guard rayonKm > 0, (-90...90).contains(latitude), (-180...180).contains(longitude) else {
        return nil
    }
    let deltaLatitude = rayonKm / kmParDegreDeLatitude
    let cosinus = max(cos(latitude * .pi / 180), 0.01)   // evite la division par ~0 aux poles
    let deltaLongitude = rayonKm / (kmParDegreDeLatitude * cosinus)

    return RectangleGeographique(
        ouest: max(longitude - deltaLongitude, -180),
        sud: max(latitude - deltaLatitude, -90),
        est: min(longitude + deltaLongitude, 180),
        nord: min(latitude + deltaLatitude, 90))
}
