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

    // MARK: - Hypotheses modifiables par l'utilisateur
    var coutDevis: Double?                      // nil = prix de reference (interpolation)
    var tauxAutoconsommation = Constantes.tauxAutoconsommationParDefaut
    var hausseAnnuellePrix = Constantes.hausseAnnuellePrixParDefaut                

    // MARK: - Donnees recues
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

    /// Appelee quand F2 a calcule une production.
    func definirProduction(_ entree: ProductionEntree?) {
        production = entree
    }

    /// Charge le tarif Base en vigueur (une seule fois tant que ça reussit).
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

    // MARK: - Valeurs derivees (recalculees automatiquement)

    var prixKWh: Double? {
        if case .loaded(let tarif) = tarifState { return tarif.partVariableTTC }
        return nil
    }

    var tarifRachatKWh: Double { Constantes.tarifRachatSurplusEuroParKWh }

    /// Prix de reference de l'installation pour la puissance de F2.
    var coutReferenceEuros: Double? {
        guard let production else { return nil }
        return PrixInstallation.estimer(puissanceKWc: production.puissanceKWc)
    }

    /// Le devis de l'utilisateur s'il en a saisi un, sinon le prix de reference.
    var coutRetenuEuros: Double? { coutDevis ?? coutReferenceEuros }

    /// nil tant qu'il manque la production, le tarif ou le cout.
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
    
    /// Vrai si le prix de reference est extrapole (hors plage) et que l'utilisateur n'a pas saisi de devis.
    var prixReferenceExtrapole: Bool {
        guard coutDevis == nil, let production else { return false }
        return PrixInstallation.estHorsPlage(puissanceKWc: production.puissanceKWc)
    }
}
