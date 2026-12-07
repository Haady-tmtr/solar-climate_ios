import Foundation

enum PowerErreur: Error {
    case urlInvalide
    case reponseInvalide
}

class PowerService {
    static let shared = PowerService()

    // on garde les reponses pour ne pas rappeler l'api pour le meme lieu
    private var cache: [String: PowerDonnees] = [:]

    func charger(latitude: Double, longitude: Double) async throws -> PowerDonnees {
        let cle = String(format: "%.2f;%.2f", latitude, longitude)
        if var donnees = cache[cle] {
            donnees.depuisCache = true
            return donnees
        }

        // l'annee en cours n'est pas finie donc on s'arrete a l'annee d'avant
        let anneeFin = Calendar.current.component(.year, from: Date()) - 1

        var composants = URLComponents(string: "https://power.larc.nasa.gov/api/temporal/monthly/point")
        composants?.queryItems = [
            URLQueryItem(name: "parameters", value: "T2M,ALLSKY_SFC_SW_DWN"),
            URLQueryItem(name: "community", value: "RE"),
            URLQueryItem(name: "latitude", value: String(format: "%.2f", latitude)),
            URLQueryItem(name: "longitude", value: String(format: "%.2f", longitude)),
            URLQueryItem(name: "start", value: "1981"),
            URLQueryItem(name: "end", value: String(anneeFin)),
            URLQueryItem(name: "format", value: "JSON")
        ]
        guard let url = composants?.url else {
            throw PowerErreur.urlInvalide
        }

        let (data, reponse) = try await URLSession.shared.data(from: url)
        guard let http = reponse as? HTTPURLResponse, http.statusCode == 200 else {
            throw PowerErreur.reponseInvalide
        }

        let resultat = try JSONDecoder().decode(PowerReponse.self, from: data)
        let donnees = PowerDonnees(parametres: resultat.properties.parameter)
        cache[cle] = donnees
        return donnees
    }
}
