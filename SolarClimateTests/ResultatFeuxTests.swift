import Testing
import Foundation
@testable import SolarClimate

struct ResultatFeuxTests {

    // fabrique n detections, la puissance (frp) va de 1 a n
    func fausseListe(_ n: Int) -> [Detection] {
        var liste: [Detection] = []
        for i in 1...n {
            liste.append(Detection(latitude: 43, longitude: 5, date: Date(), frp: Double(i), confiance: "n"))
        }
        return liste
    }

    @Test func peuDeDetectionsToutesAffichees() {
        let detections = fausseListe(20)
        let resultat = ResultatFeux(detections: detections, resume: resumerFeux(detections))
        #expect(resultat.detectionsAffichees.count == 20)
    }

    @Test func tropDeDetectionsOnGardeLesPlusFortes() {
        let detections = fausseListe(1500)
        let resultat = ResultatFeux(detections: detections, resume: resumerFeux(detections))
        #expect(resultat.detectionsAffichees.count == 1000)
        // la plus faible gardee est la 501e (les 500 plus faibles sont enlevees)
        let plusFaible = resultat.detectionsAffichees.map { $0.frp }.min()
        #expect(plusFaible == 501)
    }
}
