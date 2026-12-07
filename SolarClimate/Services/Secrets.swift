import Foundation

// la cle est dans Secrets.xcconfig (pas sur git)
enum Secrets {
    static var firmsMapKey: String? {
        guard let cle = Bundle.main.object(forInfoDictionaryKey: "FIRMS_MAP_KEY") as? String,
              !cle.isEmpty, cle != "COLLEZ_VOTRE_CLE_ICI"
        else { return nil }
        return cle
    }
}
