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

    // format demande par FIRMS : ouest,sud,est,nord (avec un point decimal)
    var pourFIRMS: String {
        String(format: "%.4f,%.4f,%.4f,%.4f", ouest, sud, est, nord)
    }
}

// 1 degre de latitude = environ 111 km
let kmParDegreDeLatitude = 2 * Double.pi * 6_371.0 / 360.0

// 1 degre de longitude = 111 km x cos(latitude)
func rectangleAutour(latitude: Double, longitude: Double, rayonKm: Double) -> RectangleGeographique? {
    guard rayonKm > 0, (-90...90).contains(latitude), (-180...180).contains(longitude) else {
        return nil
    }
    let deltaLatitude = rayonKm / kmParDegreDeLatitude
    let cosinus = max(cos(latitude * .pi / 180), 0.01) // evite de diviser par 0 aux poles
    let deltaLongitude = rayonKm / (kmParDegreDeLatitude * cosinus)

    return RectangleGeographique(
        ouest: max(longitude - deltaLongitude, -180),
        sud: max(latitude - deltaLatitude, -90),
        est: min(longitude + deltaLongitude, 180),
        nord: min(latitude + deltaLatitude, 90))
}
