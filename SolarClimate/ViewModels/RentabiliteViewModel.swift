//
//  RentabiliteViewModel.swift
//  SolarClimate
//
//  Created by tplocal on 12/12/2026.
//

import Foundation
import Observation

@Observable
final class RentabiliteViewModel {

    // hypotheses modifiables
    var coutDevis: Double? // nil = prix de reference
    var tauxAutoconsommation = Constantes.tauxAutoconsommationParDefaut
    var hausseAnnuellePrix = Constantes.hausseAnnuellePrixParDefaut                

    // donnees recues
    struct ProductionEntree: Equatable {
        let annuelleKWh: Double
        let puissanceKWc: Double
    }

    private(set) var production: ProductionEntree?
    private(set) var tarifState: LoadState<TarifCRE> = .idle

    private let service: CREService

    init(service: CREService = CREService()) {
        self.service = service
    }

    func definirProduction(_ entree: ProductionEntree?) {
        production = entree
    }

    // charge le tarif CRE une seule fois
    func chargerTarif() async {
        switch tarifState {
        case .loading, .loaded: return
        case .idle, .failed: break
        }
        tarifState = .loading
        do {
            tarifState = .loaded(try await service.tarifEnVigueur())
        } catch let erreur as NetworkError where erreur.isCancellation {
            tarifState = .idle
        } catch {
            tarifState = .failed(error.localizedDescription)
        }
    }

    // valeurs calculees

    var prixKWh: Double? {
        if case .loaded(let tarif) = tarifState { return tarif.partVariableTTC }
        return nil
    }

    var tarifRachatKWh: Double { Constantes.tarifRachatSurplusEuroParKWh }

    var coutReferenceEuros: Double? {
        guard let production else { return nil }
        return PrixInstallation.estimer(puissanceKWc: production.puissanceKWc)
    }

    var coutRetenuEuros: Double? { coutDevis ?? coutReferenceEuros }

    var resultat: ResultatRentabilite? {
        guard let production, let prixKWh, let cout = coutRetenuEuros else { return nil }
        return Rentabilite.projeter(
            productionAnnee1KWh: production.annuelleKWh,
            tauxAutoconsommation: tauxAutoconsommation,
            prixKWh: prixKWh,
            tarifRachatKWh: tarifRachatKWh,
            coutEuros: cout,
            degradationAnnuelle: Constantes.degradationAnnuelleModules,
            hausseAnnuellePrix: hausseAnnuellePrix,
            horizonAnnees: Constantes.horizonCalculAnnees)
    }
    
    // vrai si la puissance sort de 3-9 kWc
    var prixReferenceExtrapole: Bool {
        guard coutDevis == nil, let production else { return false }
        return PrixInstallation.estHorsPlage(puissanceKWc: production.puissanceKWc)
    }
}
