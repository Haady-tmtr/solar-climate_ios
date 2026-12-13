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
    
    
    
    /// Projette les gains annee par annee.
    /// - La production baisse de `degradationAnnuelle` chaque annee.
    /// - Le prix du kWh achete augmente de `hausseAnnuellePrix` chaque annee (0 = prix constant).
    /// - Le tarif de rachat reste constant.
    /// Le temps de retour est interpole dans l'annee ou le cumul depasse le cout.
    static func projeter(productionAnnee1KWh: Double,
                         tauxAutoconsommation: Double,
                         prixKWh: Double,
                         tarifRachatKWh: Double,
                         coutEuros: Double,
                         degradationAnnuelle: Double,
                         hausseAnnuellePrix: Double,
                         horizonAnnees: Int) -> ResultatRentabilite? {
        guard horizonAnnees >= 1, coutEuros >= 0,
              (0...1).contains(degradationAnnuelle) else { return nil }

        var projection: [AnneeRentabilite] = []
        var cumul = 0.0
        var tempsDeRetour: Double? = coutEuros == 0 ? 0 : nil

        for annee in 1...horizonAnnees {
            let production = productionAnnee1KWh * pow(1 - degradationAnnuelle, Double(annee - 1))
            let prixAnnee = prixKWh * pow(1 + hausseAnnuellePrix, Double(annee - 1))
            guard let gain = gainAnnuel(productionKWh: production,
                                        tauxAutoconsommation: tauxAutoconsommation,
                                        prixKWh: prixAnnee,
                                        tarifRachatKWh: tarifRachatKWh) else { return nil }

            let cumulAvant = cumul
            cumul += gain
            projection.append(AnneeRentabilite(annee: annee, gainEuros: gain, gainCumuleEuros: cumul))

            if tempsDeRetour == nil, gain > 0, cumul >= coutEuros {
                tempsDeRetour = Double(annee - 1) + (coutEuros - cumulAvant) / gain
            }
        }
        return ResultatRentabilite(projection: projection, tempsDeRetourAnnees: tempsDeRetour)
    }
}
