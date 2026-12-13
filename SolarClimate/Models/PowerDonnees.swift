import Foundation

// Ce fichier sert a lire la reponse de l'api NASA POWER (temporalite mensuelle)
// et a en sortir la temperature moyenne de chaque annee (pour F1).
// L'ensoleillement de F2 vient d'une autre requete (climatology) : voir EnsoleillementClimatologique.
//
// La nasa renvoie un json de cette forme (simplifie) :
// {
//   "properties": {
//     "parameter": {
//       "T2M": { "198101": 2.1, "198102": 3.4, ..., "198113": 10.02, ... }
//     }
//   }
// }
//
// T2M = temperature a 2 m du sol (en degres)
// Les cles sont de la forme AAAAMM : "198101" = janvier 1981.
// Le mois 13 ("198113") est la moyenne de toute l'annee.
// La valeur -999 veut dire qu'il n'y a pas de donnee.


// Les 3 struct suivantes ont la meme forme que le json.
// Decodable permet a Swift de les remplir tout seul a partir du json.

struct PowerReponse: Decodable {
    let properties: PowerProperties
}

struct PowerProperties: Decodable {
    let parameter: PowerMesures
}

// La mesure qu'on demande a la nasa
// ex : temperatures["198101"] = 2.1 (temperature de janvier 1981)
struct PowerMesures: Decodable {
    let temperatures: [String: Double]

    // nom dans notre code = nom dans le json (comme l'exemple meteo du cours)
    enum CodingKeys: String, CodingKey {
        case temperatures = "T2M"
    }
}


// Une annee et sa valeur (ex : 1981 et 10.02 degres)
// id sert pour les graphiques, chaque point doit avoir un identifiant
struct ValeurAnnuelle: Identifiable {
    let id = UUID()
    let annee: Int
    let valeur: Double
}


// Les donnees renvoyees par le PowerService
//   mesures     : les valeurs de la nasa
//   depuisCache : true si les donnees viennent du cache et pas de l'api
struct PowerDonnees {
    let mesures: PowerMesures
    var depuisCache = false

    // Temperature moyenne de chaque annee, de 1981 a aujourd'hui
    // ex : [(1981, 10.02), (1982, 10.4), ..., (2025, 12.46)]
    func temperaturesAnnuelles() -> [ValeurAnnuelle] {
        var resultat: [ValeurAnnuelle] = []
        let anneeActuelle = Calendar.current.component(.year, from: Date())

        for annee in 1981...anneeActuelle {
            // la moyenne de l'annee est dans la cle "AAAA13" (ex : "198113")
            let cle = "\(annee)13"
            if let valeur = mesures.temperatures[cle] {
                // -999 = pas de donnee
                if valeur != -999 {
                    resultat.append(ValeurAnnuelle(annee: annee, valeur: valeur))
                }
            }
        }
        return resultat
    }
}
