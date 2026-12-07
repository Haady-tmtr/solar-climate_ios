import Foundation

struct PowerReponse: Codable {
    let properties: PowerProperties
}

struct PowerProperties: Codable {
    let parameter: [String: [String: Double]]
}

struct ValeurAnnuelle: Identifiable {
    let annee: Int
    let valeur: Double
    var id: Int { annee }
}

struct PowerDonnees {
    let parametres: [String: [String: Double]]
    var depuisCache = false

    // les cles qui finissent par 13 contiennent la moyenne de l'annee
    func annuelles(_ parametre: String) -> [ValeurAnnuelle] {
        var resultat: [ValeurAnnuelle] = []
        for (cle, valeur) in parametres[parametre] ?? [:] {
            if cle.suffix(2) == "13" && valeur != -999, let annee = Int(cle.prefix(4)) {
                resultat.append(ValeurAnnuelle(annee: annee, valeur: valeur))
            }
        }
        return resultat.sorted { $0.annee < $1.annee }
    }

    // moyenne de chaque mois sur toutes les annees (index 0 = janvier)
    func moyennesMensuelles(_ parametre: String) -> [Double] {
        var sommes = Array(repeating: 0.0, count: 12)
        var nombres = Array(repeating: 0, count: 12)
        for (cle, valeur) in parametres[parametre] ?? [:] {
            guard valeur != -999, let mois = Int(cle.suffix(2)), mois >= 1, mois <= 12 else { continue }
            sommes[mois - 1] += valeur
            nombres[mois - 1] += 1
        }
        var moyennes: [Double] = []
        for i in 0..<12 {
            moyennes.append(nombres[i] > 0 ? sommes[i] / Double(nombres[i]) : 0)
        }
        return moyennes
    }
}
