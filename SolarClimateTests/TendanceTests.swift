import Testing
@testable import SolarClimate

struct TendanceTests {
    @Test func droiteParfaite() {
        let valeurs = [
            ValeurAnnuelle(annee: 2000, valeur: 1),
            ValeurAnnuelle(annee: 2001, valeur: 3),
            ValeurAnnuelle(annee: 2002, valeur: 5),
            ValeurAnnuelle(annee: 2003, valeur: 7)
        ]
        #expect(calculerPente(valeurs) == 2)
        #expect(calculerRechauffement(valeurs) == 6)
    }

    @Test func temperaturesQuiZigzaguent() {
        let valeurs = [
            ValeurAnnuelle(annee: 2000, valeur: 10),
            ValeurAnnuelle(annee: 2001, valeur: 12),
            ValeurAnnuelle(annee: 2002, valeur: 11),
            ValeurAnnuelle(annee: 2003, valeur: 13)
        ]
        let pente = calculerPente(valeurs)
        #expect(pente > 0.79 && pente < 0.81)
    }

    @Test func unSeulPoint() {
        let valeurs = [ValeurAnnuelle(annee: 2020, valeur: 12)]
        #expect(calculerPente(valeurs) == 0)
        #expect(calculerRechauffement(valeurs) == 0)
    }

    @Test func aucunLieuChoisiAuDemarrage() {
        #expect(LieuSelectionne().estChoisi == false)
    }
}
