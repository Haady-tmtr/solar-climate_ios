# solar-climate_ios
Application SwiftUI : réchauffement, production solaire, rentabilité et feux détectés par satellite, pour n'importe quel lieu.

## Installation

1. Cloner le dépôt puis ouvrir `SolarClimate.xcodeproj` (Xcode 16 ou plus, iOS 18 minimum).
2. Copier `Secrets.example.xcconfig` en `Secrets.xcconfig` (même dossier) et y coller sa clé NASA FIRMS :
   `FIRMS_MAP_KEY = votre_cle`. Ce fichier est ignoré par Git : la clé ne doit jamais être poussée.
3. Lancer l'app (⌘R) ou les tests (⌘U).

## Organisation du code

| Dossier | Contenu |
|---|---|
| `SolarClimate/Models` | Données partagées (`LieuSelectionne`, `Detection`, modèles Codable) |
| `SolarClimate/Services` | Appels réseau (NASA POWER, FIRMS, CRE, Nominatim) |
| `SolarClimate/Calculs` | Calculs purs, testés unitairement |
| `SolarClimate/ViewModels` | Classes `@Observable`, `LoadState` |
| `SolarClimate/Views` | Écrans SwiftUI |
| `SolarClimateTests` | Tests unitaires (Swift Testing), sans réseau |
| `Config` | `Config.xcconfig` et `Info.plist` (lecture de la clé FIRMS) |
