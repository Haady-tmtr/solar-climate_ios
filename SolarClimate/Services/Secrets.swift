import Foundation

/// Lecture de la clé FIRMS, injectée depuis Secrets.xcconfig via Info.plist.
/// La clé n'est jamais écrite dans le code ni dans Git.
enum Secrets {
    static var firmsMapKey: String? {
        guard let cle = Bundle.main.object(forInfoDictionaryKey: "FIRMS_MAP_KEY") as? String,
              !cle.isEmpty, cle != "COLLEZ_VOTRE_CLE_ICI"
        else { return nil }
        return cle
    }
}
