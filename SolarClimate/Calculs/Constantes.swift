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
    
    // MARK: - Tarif de rachat du surplus
    // Source : photovoltaique.info, rubrique « Tarifs d'achat » (arrete du 1er juin 2026).
    // Vente du surplus, installations P+Q <= 100 kWc, demandes de contrat a partir du 5 juin 2026.
    // Plus de prime a l'investissement. Tarif indexe de 2 % par an pendant le contrat.
    // Ce tarif est minuscule (0,011 €/kWh), cette augmentation ne change presque rien au résultat: gardes le tarif constant à 0,011 €/kWh
    static let dateTarifRachat = "05/06/2026"
    static let tarifRachatSurplusEuroParKWh = 0.011
    
    
    // MARK: - Degradation, horizon, autoconsommation
    // Source : photovoltaique.info, « Duree de vie des modules » (derniere modification 09/12/2024) :
    // garanties constructeurs le plus souvent de -0,4 %/an a -0,7 %/an sur 25 a 30 ans.
    static let degradationAnnuelleModules = 0.005      // valeur retenue, dans la fourchette de la source
    static let horizonCalculAnnees = 25                // borne basse des durees de garantie

    // Taux d'autoconsommation proposes a l'utilisateur
    static let tauxAutoconsommationProposes = [0.30, 0.50, 0.70, 1.00]
    static let tauxAutoconsommationParDefaut = 0.30
    
    // Hypothese : evolution annuelle du prix de l'electricite (le sujet laisse la valeur libre).
    // Repere : le tarif Base 6 kVA de la CRE est passe de 0,1952 a 0,2001 EUR/kWh (environ +2,5 %).
    static let hausseAnnuellePrixParDefaut = 0.02
    
    // MARK: - FIRMS
    // Satellite : VIIRS NOAA-20, seul couple archive (SP) + quasi reel (NRT) continu de 2018 a
    // aujourd'hui d'apres data_availability (SNPP : NRT arrete au 02/11/2026).
    static let sourceFIRMSArchive = "VIIRS_NOAA20_SP"
    static let sourceFIRMSTempsReel = "VIIRS_NOAA20_NRT"
    // Requetes simultanees au plus (quota FIRMS : 5 000 transactions par tranche de 10 minutes)
    static let requetesFIRMSSimultanees = 4
}
