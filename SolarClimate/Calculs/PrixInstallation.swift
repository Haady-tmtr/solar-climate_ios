//
//  PrixInstallation.swift
//  SolarClimate
//
//  Created by tplocal on 12/12/2026.
//

import Foundation

enum PrixInstallation {
    // prix estime : interpolation entre les points de reference
    static func estimer(puissanceKWc: Double,
                        points: [Constantes.PointPrix] = Constantes.prixInstallation) -> Double? {
        let tries = points.sorted { $0.puissanceKWc < $1.puissanceKWc }
        guard puissanceKWc > 0, let premier = tries.first, let dernier = tries.last else {
            return nil
        }

        if puissanceKWc <= premier.puissanceKWc {
            return puissanceKWc * premier.prixEuros / premier.puissanceKWc
        }
        if puissanceKWc >= dernier.puissanceKWc {
            return puissanceKWc * dernier.prixEuros / dernier.puissanceKWc
        }
        for i in 0..<(tries.count - 1) {
            let a = tries[i]
            let b = tries[i + 1]
            if puissanceKWc <= b.puissanceKWc {
                let t = (puissanceKWc - a.puissanceKWc) / (b.puissanceKWc - a.puissanceKWc)
                return a.prixEuros + t * (b.prixEuros - a.prixEuros)
            }
        }
        return nil
    }
    
    // vrai si on sort de 3-9 kWc
    static func estHorsPlage(puissanceKWc: Double,
                             points: [Constantes.PointPrix] = Constantes.prixInstallation) -> Bool {
        let puissances = points.map(\.puissanceKWc)
        guard let minimum = puissances.min(), let maximum = puissances.max() else { return false }
        return puissanceKWc < minimum || puissanceKWc > maximum
    }
}
