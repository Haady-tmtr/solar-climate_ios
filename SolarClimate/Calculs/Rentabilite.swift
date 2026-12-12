//
//  Rentabilite.swift
//  SolarClimate
//
//  Created by tplocal on 12/12/2026.
//

import Foundation

enum Rentabilite {

    /// Gain annuel en euros.
    /// - Chaque kWh autoconsommé évite un achat : il fait économiser `prixKWh`.
    /// - Chaque kWh injecté sur le réseau est racheté au tarif `tarifRachatKWh`.
    /// `tauxAutoconsommation` est entre 0 et 1 (0,3 = 30 %).
    static func gainAnnuel(productionKWh: Double,
                           tauxAutoconsommation: Double,
                           prixKWh: Double,
                           tarifRachatKWh: Double) -> Double? {
        guard productionKWh >= 0, (0...1).contains(tauxAutoconsommation) else { return nil }
        let autoconsomme = productionKWh * tauxAutoconsommation
        let injecte = productionKWh - autoconsomme
        return autoconsomme * prixKWh + injecte * tarifRachatKWh
    }

    /// Temps de retour simple en années = coût / gain annuel.
    /// Renvoie nil si le gain est nul ou négatif (l'installation ne sera jamais amortie).
    static func tempsDeRetourSimple(coutEuros: Double, gainAnnuelEuros: Double) -> Double? {
        guard coutEuros >= 0, gainAnnuelEuros > 0 else { return nil }
        return coutEuros / gainAnnuelEuros
    }
}
