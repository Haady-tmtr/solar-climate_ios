import Foundation

// Repris du cours (chapitre 10.3) : les erreurs reseau et le client d'API
// getData et getTexte ont ete ajoutes pour lire le CSV de FIRMS

enum NetworkError: LocalizedError {
    case invalidURL
    case badStatus(Int)
    case decoding(Error)
    case transport(URLError)

    var errorDescription: String? {
        switch self {
        case .invalidURL:            "Adresse invalide."
        case .badStatus(404):        "Ressource introuvable."
        case .badStatus(let code):   "Le serveur a répondu avec le code \(code)."
        case .decoding:              "Réponse du serveur inattendue."
        case .transport(let error) where error.code == .notConnectedToInternet:
                                     "Pas de connexion Internet."
        case .transport:             "Le serveur est injoignable."
        }
    }

    // vrai si la requete a ete annulee (vue fermee, nouvelle recherche...)
    var isCancellation: Bool {
        if case .transport(let error) = self { error.code == .cancelled } else { false }
    }
}

struct APIClient {
    let baseURL: URL
    var session: URLSession = .shared
    var decoder = JSONDecoder()

    // telecharge la reponse brute (verifie le code HTTP)
    func getData(_ path: String,
                 query: [URLQueryItem] = []) async throws -> Data {
        // sur iOS 18, appending(path:) ajoute un "/" en trop quand le chemin finit par "/"
        // (ex : ".../data//" et le serveur repond 404). On enleve donc le "/" final
        // et on dit nous-memes si l'adresse finit par un dossier.
        var chemin = path
        var finitParUnDossier = URL.DirectoryHint.notDirectory
        if chemin.hasSuffix("/") {
            chemin.removeLast()
            finitParUnDossier = .isDirectory
        }
        var components = URLComponents(url: baseURL.appending(path: chemin, directoryHint: finitParUnDossier),
                                       resolvingAgainstBaseURL: false)
        if !query.isEmpty { components?.queryItems = query }
        guard let url = components?.url else { throw NetworkError.invalidURL }

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(from: url)
        } catch let error as URLError {
            throw NetworkError.transport(error)
        }

        guard let http = response as? HTTPURLResponse else { throw NetworkError.badStatus(0) }
        guard (200..<300).contains(http.statusCode) else {
            throw NetworkError.badStatus(http.statusCode)
        }
        return data
    }

    // envoie une requete GET et decode la reponse JSON dans le type attendu
    func get<T: Decodable>(_ path: String,
                           query: [URLQueryItem] = []) async throws -> T {
        let data = try await getData(path, query: query)
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw NetworkError.decoding(error)
        }
    }

    // pour les reponses qui ne sont pas du JSON (le CSV de FIRMS)
    func getTexte(_ path: String,
                  query: [URLQueryItem] = []) async throws -> String {
        String(decoding: try await getData(path, query: query), as: UTF8.self)
    }
}
