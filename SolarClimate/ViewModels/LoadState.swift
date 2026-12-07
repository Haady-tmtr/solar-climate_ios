import Foundation

/// État d'un chargement réseau (cours, chapitre 10).
enum LoadState<Valeur> {
    case idle
    case loading
    case loaded(Valeur)
    case failed(String)
}
