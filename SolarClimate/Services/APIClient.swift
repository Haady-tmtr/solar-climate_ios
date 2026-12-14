import Foundation

// client d'API commun a tous les services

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

    // requete annulee
    var isCancellation: Bool {
        if case .transport(let error) = self { error.code == .cancelled } else { false }
    }
}

struct APIClient {
    let baseURL: URL
    var session: URLSession = .shared
    var decoder = JSONDecoder()

    func getData(_ path: String,
                 query: [URLQueryItem] = []) async throws -> Data {
        // sur iOS 18, un "/" final donnait "//" dans l'adresse (erreur 404)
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

    func get<T: Decodable>(_ path: String,
                           query: [URLQueryItem] = []) async throws -> T {
        let data = try await getData(path, query: query)
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw NetworkError.decoding(error)
        }
    }

    // pour le CSV de FIRMS
    func getTexte(_ path: String,
                  query: [URLQueryItem] = []) async throws -> String {
        String(decoding: try await getData(path, query: query), as: UTF8.self)
    }
}
