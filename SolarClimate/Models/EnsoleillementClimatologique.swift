//
//  EnsoleillementClimatologique.swift
//  SolarClimate
//
//  Created by tplocal on 11/12/2026.
//

import Foundation

/// Réponse brute NASA POWER (climatologie).
struct PowerClimatologieReponse: Codable {
    let properties: Properties
    struct Properties: Codable {
        let parameter: [String: [String: Double]]
    }
}

/// Ensoleillement moyen par mois, en kWh/m^2/jour
/// (surface horizontale, ciel réel, moyenne 2001-2025).
struct EnsoleillementClimatologique: Equatable {
    /// 12 valeurs, de janvier à décembre.
    let parMois: [Double]
    /// Moyenne annuelle fournie par la NASA.
    let moyenneAnnuelle: Double

    static let clesMois = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN",
                           "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
    static let valeurManquante = -999.0

    enum Erreur: Error { case parametreAbsent, donneeManquante }

    init(parMois: [Double], moyenneAnnuelle: Double) {
        self.parMois = parMois
        self.moyenneAnnuelle = moyenneAnnuelle
    }

    init(reponse: PowerClimatologieReponse,
         parametre: String = "ALLSKY_SFC_SW_DWN") throws {
        guard let valeurs = reponse.properties.parameter[parametre] else {
            throw Erreur.parametreAbsent
        }
        var mois: [Double] = []
        for cle in Self.clesMois {
            guard let v = valeurs[cle], v != Self.valeurManquante else {
                throw Erreur.donneeManquante
            }
            mois.append(v)
        }
        guard let annuel = valeurs["ANN"], annuel != Self.valeurManquante else {
            throw Erreur.donneeManquante
        }
        self.parMois = mois
        self.moyenneAnnuelle = annuel
    }
}
