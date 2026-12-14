# solar-climate_ios

Projet M2 Développement Nomade Natif, Université d'Orléans.
Binôme : Massinissa CHABANE & Mohamed Haady Tiemtore.

Application SwiftUI qui, pour n'importe quel lieu, répond à quatre questions :

1. **Réchauffement** : de combien le lieu s'est-il réchauffé depuis 1981 ?
2. **Production** : combien produiraient des panneaux solaires sur un toit ?
3. **Rentabilité** : en combien d'années l'installation est-elle remboursée ?
4. **Feux** : combien de feux les satellites ont-ils détectés autour du lieu ?

## Installation

1. Cloner le dépôt puis ouvrir `SolarClimate.xcodeproj` (Xcode 27, iOS 18 minimum, iPhone et iPad).
2. Copier `Secrets.example.xcconfig` en `Secrets.xcconfig` (même dossier) et y mettre sa clé NASA FIRMS :
   `FIRMS_MAP_KEY = votre_cle`. Ce fichier est ignoré par Git : la clé n'est jamais dans le dépôt.
   Elle passe ensuite par `Config/Config.xcconfig`, puis `Config/Info.plist`, et elle est lue par `Services/Secrets.swift`.
3. Lancer l'app (Cmd + R) ou les tests (Cmd + U).

Dans le simulateur, la position GPS se règle avec Features > Location > Custom Location.

## Bibliothèques

Uniquement des frameworks d'Apple, aucune bibliothèque externe :

- SwiftUI : interface
- Swift Charts : graphiques (F1, F2, F3)
- MapKit : cartes et recherche de lieux
- Core Location : position de l'appareil
- SwiftData : favoris
- Swift Testing : tests unitaires

## Organisation du code (MVVM)

| Dossier | Contenu |
|---|---|
| `SolarClimate/Models` | Données : `LieuSelectionne` (lieu partagé), `Favori` (SwiftData), `Detection`, modèles décodés des API |
| `SolarClimate/Services` | Accès aux API : `APIClient`, `PowerService`, `CREService`, `FIRMSService`, `RechercheLieuService`, `LocationManager` |
| `SolarClimate/Calculs` | Fonctions pures, sans SwiftUI ni réseau, testées unitairement |
| `SolarClimate/ViewModels` | Classes `@Observable` qui chargent les données et exposent un `LoadState` |
| `SolarClimate/Views` | Écrans SwiftUI, sans appel réseau ni calcul |
| `SolarClimateTests` | Tests unitaires (Swift Testing), sans appel réseau réel |
| `Config` | `Config.xcconfig` et `Info.plist` (lecture de la clé FIRMS) |

Les services reçoivent leur `APIClient` par injection. Dans les tests, l'`APIClient` utilise une
`URLSession` branchée sur un faux réseau (`URLProtocol`) qui renvoie des réponses écrites à la main.

## Parties communes

- **Choix du lieu** : recherche d'une ville, d'une adresse ou d'un pays (MapKit, `MKLocalSearch`), appui long sur la
  carte (`MapReader`), ou position de l'appareil (Core Location, avec gestion du refus). S'il y a un seul résultat,
  il est choisi directement ; sinon l'utilisateur le choisit dans une liste ou sur la carte.
- **Lieu partagé** : un seul objet `LieuSelectionne` (`@Observable`) injecté avec `.environment` dans les quatre onglets.
  Chaque écran se recharge avec `.task(id: lieu.cle)` quand le lieu change.
- **Favoris** : enregistrés avec SwiftData, accessibles par le bouton menu en haut
  à gauche. On peut en ajouter, en choisir un et en supprimer.
- **Réglages simples** : le dernier lieu choisi et l'affichage préféré de F1 sont retenus avec `@AppStorage`.
- **États** : chaque écran affiche un indicateur de chargement, un message d'erreur avec un bouton « Réessayer »,
  et une invitation tant qu'aucun lieu n'est choisi.
- **iPad** : avec `horizontalSizeClass`, F1 affiche le graphique et les cartes côte à côte, et la carte de F4 est plus grande.
  La grille de cartes de F1 (`LazyVGrid` adaptative) met plus de cartes par ligne quand l'écran est large.
- **Sources** : écran « Sources des données » dans le menu.

## F1 : réchauffement depuis 1981

- API NASA POWER, temporalité **mensuelle** (`api/temporal/monthly/point`), paramètre `T2M`, de 1981 à la dernière année
  complète. La clé `AAAA13` donne directement la moyenne de l'année : une seule petite requête au lieu d'une requête
  journalière de 45 ans. Les valeurs `-999` (pas de donnée) sont ignorées.
- Les clés du JSON ne sont pas fixes : elles sont décodées dans un dictionnaire `[String: Double]`.
- **Mesure choisie** : la pente de la droite de tendance (moindres carrés), en °C par décennie.
  Elle utilise toutes les années et n'est pas faussée par une année exceptionnelle, contrairement à l'écart entre deux
  groupes de dix ans. Le réchauffement total vaut pente × (dernière année - première année).
  Exemple pour Orléans : +0,41 °C par décennie, soit environ +1,8 °C de 1981 à 2025.
- Affichage en graphique ou en cartes (une par année), avec un bouton pour passer de l'un à l'autre.
- Les réponses sont gardées en cache en mémoire : un lieu déjà chargé n'est pas redemandé.

## F2 : production solaire

- API NASA POWER, temporalité **climatology** (`api/temporal/climatology/point`), paramètre `ALLSKY_SFC_SW_DWN` :
  la NASA fournit directement les 12 moyennes mensuelles (2001-2025), il n'y a pas de moyenne à recalculer.
- Hypothèses : rendement des modules **20 %** (plage courante 19 à 23 %) et ratio de performance **PR = 0,80**
  (plage courante 0,75 à 0,85 pour une installation moderne en France).
- Formules (E en kWh/an, H irradiation annuelle en kWh/m²/an) :
  - si l'utilisateur donne la surface S (m²) : `E = H × S × 0,20 × 0,80`
  - si l'utilisateur donne la puissance crête Pc (kWc) : `E = H × Pc × 0,80`
- Pour vérifier, on peut comparer à PVGIS en réglant : inclinaison 0°, silicium cristallin, 3 kWc, pertes à 20 % (pour un PR de 0,80).

## F3 : rentabilité

- Prix de l'électricité : tarif réglementé de la CRE (jeu de données « Historique des tarifs réglementés de vente »),
  lu avec l'API tabulaire de data.gouv.fr. Contrat **6 kVA**, part variable TTC seule (l'abonnement est exclu).
  Le tarif en vigueur est la ligne sans date de fin.
- Prix de l'installation : pas d'API publique. Valeurs de référence datées dans le code (3, 6 et 9 kWc), relevées sur
  des comparateurs de devis et photovoltaique.info, avec interpolation entre ces points. L'utilisateur peut saisir son devis.
- Revente du surplus : **0,011 €/kWh**, gardé constant (l'indexation de 2 % de l'arrêté a un effet négligeable).
- Dégradation des panneaux : **0,5 % par an**. Horizon de calcul : **25 ans**.
- Autoconsommation : 30 %, 50 %, 70 % ou 100 % (cas théorique), **30 % par défaut** (hypothèse prudente).
- Hausse du prix de l'électricité : **2 % par an** par défaut, modifiable.
- Pas de prime à l'investissement (supprimée pour les contrats depuis le 5 juin 2026).
- Calcul année par année : la dégradation fait baisser le gain, la hausse du prix le fait monter.
- F3 utilise la production calculée par F2 : elle est chargée automatiquement pour le lieu choisi.

## F4 : feux détectés par satellite

- API NASA FIRMS « area » (CSV), clé `MAP_KEY` lue depuis `Secrets.xcconfig` (jamais dans le dépôt).
- Satellite **VIIRS NOAA-20** : seul satellite qui couvre toute la plage de 2018 à aujourd'hui.
  Archive **SP** puis quasi temps réel **NRT**, choisis jour par jour d'après l'API `data_availability`.
- Zone : un carré de demi-côté N km autour du lieu. Un degré de latitude fait environ 111 km ; pour la longitude,
  on divise par cos(latitude), car un degré de longitude est plus court loin de l'équateur.
- Une requête couvre au plus 5 jours : la période est découpée en fenêtres de 5 jours, envoyées en parallèle
  (`TaskGroup`), 4 au plus en même temps pour respecter le quota. Si une requête échoue, tout échoue et
  l'écran propose de réessayer.
- Le nombre affiché est un minimum (un seul satellite). Une détection est un pixel chaud, pas un incendie :
  c'est indiqué à l'utilisateur.
- Carte : un `MapCircle` par détection (plus léger qu'un marqueur), au plus les 1000 détections les plus fortes.
- Statistiques : nombre de détections, jour le plus actif (jours UTC) et feu le plus fort (puissance radiative `frp`, en MW).

## Sources

- NASA POWER : https://power.larc.nasa.gov
- NASA FIRMS : https://firms.modaps.eosdis.nasa.gov
- CRE / data.gouv.fr, historique des tarifs réglementés de vente d'électricité : https://www.data.gouv.fr
- photovoltaique.info (durée de vie des modules, autoconsommation) et quelleenergie.fr (prix des installations)
- Cartes et recherche de lieux : Apple Plans (MapKit)
