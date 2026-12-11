import Foundation

// Ce fichier sert a lire la reponse de l'api NASA POWER et a en sortir :
//   - la temperature moyenne de chaque annee (pour F1)
//   - l'ensoleillement moyen de chaque mois (pour F2)
//
// La nasa renvoie un json de cette forme (simplifie) :
// {
//   "properties": {
//     "parameter": {
//       "T2M": { "198101": 2.1, "198102": 3.4, ..., "198113": 10.02, ... },
//       "ALLSKY_SFC_SW_DWN": { "198101": 0.9, ..., "198113": 3.1, ... }
//     }
//   }
// }
//
// T2M = temperature a 2 m du sol (en degres)
// ALLSKY_SFC_SW_DWN = ensoleillement (en kWh/m2/jour)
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

// Les deux mesures qu'on demande a la nasa
// ex : temperatures["198101"] = 2.1 (temperature de janvier 1981)
struct PowerMesures: Decodable {
    let temperatures: [String: Double]
    //let ensoleillement: [String: Double]   commenté

    // nom dans notre code = nom dans le json (comme l'exemple meteo du cours)
    enum CodingKeys: String, CodingKey {
        case temperatures = "T2M"
        //case ensoleillement = "ALLSKY_SFC_SW_DWN"   commenté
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

    // Ensoleillement moyen de chaque mois sur toutes les annees (12 valeurs)
    // case 0 = janvier, case 1 = fevrier, ..., case 11 = decembre
    // ex : si janvier vaut 1.2 en 2024 et 1.0 en 2025, la case 0 vaut 1.1
    /*func ensoleillementMensuel() -> [Double] {
        // une somme et un compteur pour chaque mois
        var sommes = Array(repeating: 0.0, count: 12)
        var nombres = Array(repeating: 0, count: 12)

        for (cle, valeur) in mesures.ensoleillement {
            // les 2 derniers caracteres de la cle sont le mois ("198101" -> 1)
            let mois = Int(cle.suffix(2)) ?? 0

            // on ignore le mois 13 (moyenne de l'annee) et les -999
            if mois >= 1 && mois <= 12 && valeur != -999 {
                sommes[mois - 1] += valeur
                nombres[mois - 1] += 1
            }
        }

        // moyenne = somme / nombre de valeurs
        var moyennes: [Double] = []
        for i in 0..<12 {
            if nombres[i] > 0 {
                moyennes.append(sommes[i] / Double(nombres[i]))
            } else {
                moyennes.append(0)
            }
        }
        return moyennes
    }
     
     
     
     
     
     
     
     
     Avant, on récupérait les données mensuelles de 1981 à 2025, puis on calculait la moyenne de chaque mois.

     Maintenant, NASA POWER fournit directement les 12 moyennes climatologiques sur 2001–2025 avec climatology
     
     
     */
    
    
}
