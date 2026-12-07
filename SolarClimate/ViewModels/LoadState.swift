import Foundation

enum LoadState<Valeur> {
    case idle
    case loading
    case loaded(Valeur)
    case failed(String)
}
