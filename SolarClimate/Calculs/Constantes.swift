//
//  Constantes.swift
//  SolarClimate
//
//  Created by tplocal on 12/12/2026.
//

enum Constantes {

    // prix d'une installation (TTC), releves le 12/12/2026, remplaces par le devis s'il y en a un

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
    
    // rachat du surplus : photovoltaique.info, arrete de juin 2026 (garde constant)
    static let dateTarifRachat = "05/06/2026"
    static let tarifRachatSurplusEuroParKWh = 0.011

    // photovoltaique.info : les panneaux perdent 0,4 a 0,7 %/an, garantis 25 a 30 ans
    static let degradationAnnuelleModules = 0.005
    static let horizonCalculAnnees = 25

    static let tauxAutoconsommationProposes = [0.30, 0.50, 0.70, 1.00]
    static let tauxAutoconsommationParDefaut = 0.30
    
    // hausse du prix par an (CRE : 0,1952 -> 0,2001 cette annee, environ +2,5 %)
    static let hausseAnnuellePrixParDefaut = 0.02
    
    // FIRMS : satellite VIIRS NOAA-20, archive SP + temps reel NRT depuis 2018
    static let sourceFIRMSArchive = "VIIRS_NOAA20_SP"
    static let sourceFIRMSTempsReel = "VIIRS_NOAA20_NRT"
    // requetes en meme temps au plus (quota FIRMS)
    static let requetesFIRMSSimultanees = 4
}
