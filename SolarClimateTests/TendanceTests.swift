import Testing
@testable import SolarClimate

struct TendanceTests {
    @Test func penteDUneDroiteParfaite() {
        #expect(Tendance.pente(x: [0, 1, 2, 3], y: [1, 3, 5, 7]) == 2)
    }

    @Test func penteImpossibleAvecUnSeulPoint() {
        #expect(Tendance.pente(x: [2020], y: [12]) == nil)
    }

    @Test func aucunLieuChoisiAuDemarrage() {
        #expect(LieuSelectionne().estChoisi == false)
    }
}
