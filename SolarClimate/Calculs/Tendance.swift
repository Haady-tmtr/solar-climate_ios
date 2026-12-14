import Foundation

// pente de la droite de tendance (moindres carres), en degres par an
// pente = somme((x - xMoy) * (y - yMoy)) / somme((x - xMoy)^2)
// ex : 10, 12, 11, 13 de 2000 a 2003 -> pente 0.8
func calculerPente(_ valeurs: [ValeurAnnuelle]) -> Double {
    if valeurs.count < 2 {
        return 0
    }

    // 1. les moyennes
    var sommeAnnees = 0.0
    var sommeTemperatures = 0.0
    for v in valeurs {
        sommeAnnees += Double(v.annee)
        sommeTemperatures += v.valeur
    }
    let moyenneAnnees = sommeAnnees / Double(valeurs.count)
    let moyenneTemperatures = sommeTemperatures / Double(valeurs.count)

    // 2. la formule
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

// rechauffement total = pente x nombre d'annees
func calculerRechauffement(_ valeurs: [ValeurAnnuelle]) -> Double {
    if valeurs.count < 2 {
        return 0
    }
    let premiere = valeurs[0].annee
    let derniere = valeurs[valeurs.count - 1].annee
    return calculerPente(valeurs) * Double(derniere - premiere)
}

// moyenne des temperatures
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
