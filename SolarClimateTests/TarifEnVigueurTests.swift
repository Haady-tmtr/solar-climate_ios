//
//  TarifEnVigueurTests.swift
//  SolarClimate
//
//  Created by tplocal on 12/12/2026.
//

import Testing
@testable import SolarClimate

struct TarifEnVigueurTests {

    private func tarif(debut: String, fin: String?, puissance: Int = 6,
                       variable: Double) -> TarifCRE {
        TarifCRE(dateDebut: debut, dateFin: fin, puissanceSouscrite: puissance,
                 partFixeTTC: 190.0, partVariableTTC: variable)
    }

    @Test func prendLaLigneSansDateDeFin() {
        let tarifs = [
            tarif(debut: "2025-01-08", fin: "2026-01-31", variable: 0.1952),
            tarif(debut: "2026-01-02", fin: "2026-07-31", variable: 0.194),
            tarif(debut: "2026-01-08", fin: nil, variable: 0.2001)
        ]
        let resultat = TarifElectricite.enVigueur(parmi: tarifs, puissance: 6)
        #expect(resultat?.partVariableTTC == 0.2001)
    }

    @Test func ignoreLesAutresPuissances() {
        let tarifs = [
            tarif(debut: "2026-01-08", fin: nil, puissance: 3, variable: 0.25),
            tarif(debut: "2026-01-08", fin: nil, puissance: 6, variable: 0.2001)
        ]
        let resultat = TarifElectricite.enVigueur(parmi: tarifs, puissance: 6)
        #expect(resultat?.partVariableTTC == 0.2001)
    }

    @Test func puissanceAbsenteRenvoieNil() {
        let tarifs = [tarif(debut: "2026-01-08", fin: nil, puissance: 3, variable: 0.25)]
        #expect(TarifElectricite.enVigueur(parmi: tarifs, puissance: 6) == nil)
    }

    @Test func aucuneLigneOuverteRenvoieNil() {
        let tarifs = [tarif(debut: "2025-01-08", fin: "2026-01-31", variable: 0.1952)]
        #expect(TarifElectricite.enVigueur(parmi: tarifs, puissance: 6) == nil)
    }

    @Test func plusieursLignesOuvertesPrendLaPlusRecente() {
        let tarifs = [
            tarif(debut: "2026-01-02", fin: nil, variable: 0.194),
            tarif(debut: "2026-01-08", fin: nil, variable: 0.2001)
        ]
        let resultat = TarifElectricite.enVigueur(parmi: tarifs, puissance: 6)
        #expect(resultat?.partVariableTTC == 0.2001)
    }
}
