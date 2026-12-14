//
//  ProductionViewModel.swift
//  SolarClimate
//
//  Created by tplocal on 11/12/2026.
//

import Foundation
import Observation

// Configuration choisie par l'utilisateur.
enum ConfigurationInstallation: Equatable {
    case surface(Double)       // m²
    case puissanceCrete(Double) // kWc
}

// Production estimée pour un mois.
struct ProductionMensuelle: Identifiable {
    let mois: String
    let energie: Double // kWh

    var id: String { mois }
}

// Résultat affiché dans F2.
struct ResultatProduction {
    let mensuelles: [ProductionMensuelle]
    let annuelle: Double
    let irradiationAnnuelle: Double
    let puissanceCrete: Double // kWc, utile pour F3
}

// ViewModel de F2.
@MainActor
@Observable
final class ProductionViewModel {

    private(set) var state: LoadState<ResultatProduction> = .idle

    private let service: PowerService
    private var ensoleillement: EnsoleillementClimatologique?

    private var configuration: ConfigurationInstallation = .puissanceCrete(3)

    private let rendement = 0.20
    private let performanceRatio = 0.80

    private let mois = [
        "Janvier", "Février", "Mars", "Avril",
        "Mai", "Juin", "Juillet", "Août",
        "Septembre", "Octobre", "Novembre", "Décembre"
    ]

    private let joursParMois = [
        31.0, 28.0, 31.0, 30.0, 31.0, 30.0,
        31.0, 31.0, 30.0, 31.0, 30.0, 31.0
    ]

    init(service: PowerService = PowerService()) {
        self.service = service
    }

    func load(latitude: Double, longitude: Double) async {
        state = .loading

        do {
            ensoleillement = try await service.ensoleillement(
                latitude: latitude,
                longitude: longitude
            )

            calculerProduction()

        } catch let error as NetworkError where error.isCancellation {
            // requete annulee (changement de lieu)

        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    func configurer(_ configuration: ConfigurationInstallation) {
        self.configuration = configuration

        if ensoleillement != nil {
            calculerProduction()
        }
    }

    private func calculerProduction() {
        guard let ensoleillement else { return }

        let coefficient: Double
        let puissanceCrete: Double

        switch configuration {
        case .surface(let surface): // coeff = surface * 0,20 * 0,80
            guard surface > 0, surface.isFinite else {
                state = .failed("La surface doit être supérieure à zéro.")
                return
            }
            coefficient = surface * rendement * performanceRatio
            puissanceCrete = surface * rendement

        case .puissanceCrete(let puissance): // coeff = puissance * 0,80
            guard puissance > 0, puissance.isFinite else {
                state = .failed("La puissance doit être supérieure à zéro.")
                return
            }
            coefficient = puissance * performanceRatio
            puissanceCrete = puissance
        }

        let productions = zip(
            zip(mois, ensoleillement.parMois),
            joursParMois
        ).map { element, jours in
            let (nomMois, irradiationJournaliere) = element

            return ProductionMensuelle(
                mois: nomMois,
                energie: irradiationJournaliere * jours * coefficient // E = H * jours * coeff
            )
        }

        let annuelle = productions.reduce(0) {
            $0 + $1.energie
        }

        state = .loaded(
            ResultatProduction(
                mensuelles: productions,
                annuelle: annuelle,
                irradiationAnnuelle: ensoleillement.moyenneAnnuelle * 365,
                puissanceCrete: puissanceCrete
            )
        )
    }
}
