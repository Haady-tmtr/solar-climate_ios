import Foundation

// pente de la droite de tendance (methode des moindres carres)
// resultat en degres par an
//
// formule :
//   pente = somme((xi - xMoy) * (yi - yMoy)) / somme((xi - xMoy)^2)
//
//   xi   = une annee (ex : 1981)
//   yi   = la temperature moyenne de cette annee
//   xMoy = moyenne de toutes les annees
//   yMoy = moyenne de toutes les temperatures
//
// exemple avec 4 annees :
//   annees       : 2000, 2001, 2002, 2003  -> xMoy = 2001.5
//   temperatures : 10,   12,   11,   13    -> yMoy = 11.5
//
//   xi - xMoy : -1.5, -0.5,  0.5, 1.5
//   yi - yMoy : -1.5,  0.5, -0.5, 1.5
//
//   haut = (-1.5 * -1.5) + (-0.5 * 0.5) + (0.5 * -0.5) + (1.5 * 1.5) = 4
//   bas  = 2.25 + 0.25 + 0.25 + 2.25 = 5
//   pente = 4 / 5 = 0.8 degre par an
func calculerPente(_ valeurs: [ValeurAnnuelle]) -> Double {
    if valeurs.count < 2 {
        return 0
    }

    // 1. moyenne des annees et des temperatures
    var sommeAnnees = 0.0
    var sommeTemperatures = 0.0
    for v in valeurs {
        sommeAnnees += Double(v.annee)
        sommeTemperatures += v.valeur
    }
    let moyenneAnnees = sommeAnnees / Double(valeurs.count)
    let moyenneTemperatures = sommeTemperatures / Double(valeurs.count)

    // 2. formule : pente = somme(ecartAnnee * ecartTemperature) / somme(ecartAnnee * ecartAnnee)
    var haut = 0.0
    var bas = 0.0
    for v in valeurs {
        let ecartAnnee = Double(v.annee) - moyenneAnnees
        let ecartTemperature = v.valeur - moyenneTemperatures
        haut += ecartAnnee * ecartTemperature
        bas += ecartAnnee * ecartAnnee
    }
    return haut / bas
}

// rechauffement total = pente * nombre d'annees entre la premiere et la derniere
// exemple : pente 0.8, de 2000 a 2003 -> 0.8 * 3 = 2.4 degres
func calculerRechauffement(_ valeurs: [ValeurAnnuelle]) -> Double {
    if valeurs.count < 2 {
        return 0
    }
    let premiere = valeurs[0].annee
    let derniere = valeurs[valeurs.count - 1].annee
    return calculerPente(valeurs) * Double(derniere - premiere)
}

// moyenne des valeurs d'une liste d'annees
// exemple : 10 et 12 -> 11
func moyenne(_ valeurs: [ValeurAnnuelle]) -> Double {
    if valeurs.isEmpty {
        return 0
    }
    var somme = 0.0
    for v in valeurs {
        somme += v.valeur
    }
    return somme / Double(valeurs.count)
}
