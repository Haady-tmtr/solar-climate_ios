import Foundation

// Recupere les donnees de NASA POWER pour un lieu (comme PostsService dans le cours)
struct PowerService {
    var client = APIClient(baseURL: URL(string: "https://power.larc.nasa.gov")!)

    // cache : un lieu deja charge n'est pas redemande a la nasa
    static var cache: [String: PowerDonnees] = [:]

    func donnees(latitude: Double, longitude: Double) async throws -> PowerDonnees {
        let lat = String(format: "%.2f", latitude)
        let lon = String(format: "%.2f", longitude)

        // deja en cache ?
        if var enCache = PowerService.cache["\(lat);\(lon)"] {
            enCache.depuisCache = true
            return enCache
        }

        // l'annee en cours n'est pas finie donc on s'arrete a l'annee d'avant
        let anneeFin = Calendar.current.component(.year, from: Date()) - 1

        let reponse: PowerReponse = try await client.get("api/temporal/monthly/point", query: [
            URLQueryItem(name: "parameters", value: "T2M"),
            URLQueryItem(name: "community", value: "RE"),
            URLQueryItem(name: "latitude", value: lat),
            URLQueryItem(name: "longitude", value: lon),
            URLQueryItem(name: "start", value: "1981"),
            URLQueryItem(name: "end", value: String(anneeFin)),
            URLQueryItem(name: "format", value: "JSON")
        ])

        let resultat = PowerDonnees(mesures: reponse.properties.parameter)
        PowerService.cache["\(lat);\(lon)"] = resultat
        return resultat
    }
    
    func ensoleillement(latitude: Double, longitude: Double) async throws -> EnsoleillementClimatologique {

        let lat = String(format: "%.2f", latitude)
        let lon = String(format: "%.2f", longitude)

        let reponse: PowerClimatologieReponse = try await client.get(
            "api/temporal/climatology/point",
            query: [
                URLQueryItem(name: "parameters", value: "ALLSKY_SFC_SW_DWN"),
                URLQueryItem(name: "community", value: "RE"),
                URLQueryItem(name: "latitude", value: lat),
                URLQueryItem(name: "longitude", value: lon),
                URLQueryItem(name: "format", value: "JSON")
            ]
        )

        return try EnsoleillementClimatologique(reponse: reponse)
    }
}
