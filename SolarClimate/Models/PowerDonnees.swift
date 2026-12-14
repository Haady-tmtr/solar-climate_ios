import Foundation

// reponse de NASA POWER pour F1 (T2M = temperature a 2 m)
// cles "AAAAMM" : le mois 13 est la moyenne de l'annee, -999 = pas de donnee

// meme forme que le json
struct PowerReponse: Decodable {
    let properties: PowerProperties
}

struct PowerProperties: Decodable {
    let parameter: PowerMesures
}

struct PowerMesures: Decodable {
    let temperatures: [String: Double]

    // nom dans le json
    enum CodingKeys: String, CodingKey {
        case temperatures = "T2M"
    }
}

// une annee et sa temperature
struct ValeurAnnuelle: Identifiable {
    let id = UUID()
    let annee: Int
    let valeur: Double
}

// donnees renvoyees par PowerService
struct PowerDonnees {
    let mesures: PowerMesures
    var depuisCache = false

    // temperature moyenne de chaque annee
    func temperaturesAnnuelles() -> [ValeurAnnuelle] {
        var resultat: [ValeurAnnuelle] = []
        let anneeActuelle = Calendar.current.component(.year, from: Date())

        for annee in 1981...anneeActuelle {
            let cle = "\(annee)13"
            if let valeur = mesures.temperatures[cle] {
                if valeur != -999 {
                    resultat.append(ValeurAnnuelle(annee: annee, valeur: valeur))
                }
            }
        }
        return resultat
    }
}
