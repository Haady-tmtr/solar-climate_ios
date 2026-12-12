//
//  Constantes.swift
//  SolarClimate
//
//  Created by tplocal on 12/12/2026.
//


enum Constantes {

    // MARK: - Prix d'une installation photovoltaique (TTC, pose comprise)
    // Valeurs de reference, relevees le 12/12/2026. Il n'existe pas d'API publique :
    // Sont remplacees par le devis de l'utilisateur s'il en saisit un.

    struct PointPrix {
        let puissanceKWc: Double
        let prixEuros: Double
    }

    static let datePrixInstallation = "12/12/2026"

    static let prixInstallation: [PointPrix] = [
        PointPrix(puissanceKWc: 3, prixEuros: 7_500),   // enonce du projet : ~2 500 EUR/kWc en 2026
        PointPrix(puissanceKWc: 6, prixEuros: 12_500),  // quelleenergie.fr : 12 000 a 13 000 EUR (milieu)
        PointPrix(puissanceKWc: 9, prixEuros: 17_000)   // quelleenergie.fr : 16 000 a 18 000 EUR (milieu)
    ]
}
