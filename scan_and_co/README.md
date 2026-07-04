# Scan & Co — Générateur et Scanneur QR/Barcode

> Application Flutter mobile qui combine un **scanneur de codes-barres / QR codes** (avec lookup produit via l'API Open Food Facts) et un **générateur de QR codes personnalisés** (URL, Texte, Wi-Fi, Email, Téléphone, SMS).

## Fonctionnalités

### Scanner
- Scan en temps réel via la caméra (`mobile_scanner`)
- Détection des codes EAN-13 / EAN-8 / UPC-A / UPC-E et des QR codes
- Lookup automatique du produit via **Open Food Facts API v2**
- Affichage : nom, marque, image, Nutri-Score, catégories, labels, distributeurs, valeurs nutritionnelles
- Boutons torch et switch caméra (avant/arrière)
- Anti-doublon : un même code scanné dans les 5 dernières minutes n'est pas réenregistré

### Générateur
- 6 types de contenu : URL, Texte, Wi-Fi, Email, Téléphone, SMS
- 8 palettes de couleurs prédéfinies (Classique, Océan, Forêt, Coucher de soleil, Prune, Nuit, Rubis, Ardoise)
- Niveau de correction d'erreur configurable (L / M / Q / H)
- Format Wi-Fi standard `WIFI:T:WPA;S:ssid;P:password;H:...;;` (compatible iOS/Android natifs)
- Prévisualisation en grand avant export
- Export PNG vers la galerie + partage natif

### Historique
- Stockage local via `SharedPreferences`
- Tri du plus récent au plus ancien
- Recherche textuelle (code, nom, marque)
- Filtres par type (Code-barres / QR Code)
- Suppression unitaire ou globale

## Stack technique

| Besoin | Package | Pourquoi |
|--------|---------|----------|
| Scan caméra | `mobile_scanner ^5.1.1` | API unifiée iOS/Android, performante, basée sur ML Kit |
| Génération QR | `qr_flutter ^4.1.0` | Port Dart pur de ZXing, sans dépendance native |
| Persistance | `shared_preferences ^2.2.3` | Stockage clé-valeur simple pour l'historique |
| Réseau HTTP | `http ^1.2.1` | Appels REST vers Open Food Facts |
| Partage | `share_plus ^9.0.0` | Partage natif du QR exporté |
| Galerie | `gal ^2.2.0` | Sauvegarde directe en galerie photo |
| État | `provider ^6.1.2` | DI légère pour les services |
| Dates | `intl ^0.19.0` | Formatage localisé FR |

## Structure du projet

```
scan_and_co/
├── lib/
│   ├── main.dart                        # Entry point + MainShell (bottom nav)
│   ├── models/
│   │   ├── scan_record.dart             # Modèle d'un scan + sérialisation JSON
│   │   └── qr_config.dart               # Config QR + presets de couleurs
│   ├── services/
│   │   ├── open_food_facts_service.dart # Client API OFF v2
│   │   ├── history_service.dart         # CRUD SharedPreferences
│   │   └── qr_generator_service.dart    # Génération widget + export image
│   ├── screens/
│   │   ├── home_screen.dart             # Accueil + raccourcis + récents
│   │   ├── scanner_screen.dart          # Scan live + consultation
│   │   ├── product_detail_screen.dart   # Fiche produit OFF / contenu QR
│   │   ├── generator_screen.dart        # Formulaire multi-types
│   │   ├── qr_preview_screen.dart       # Aperçu + export PNG
│   │   └── history_screen.dart          # Liste + recherche + filtres
│   ├── widgets/
│   │   ├── product_card.dart            # Carte produit + badge Nutri-Score
│   │   ├── qr_color_picker.dart         # Sélecteur de palette
│   │   └── history_item.dart            # Élément de liste d'historique
│   └── utils/
│       ├── theme.dart                   # Thème global Material 3
│       └── constants.dart               # Constantes applicatives
├── android/                             # Config Android (permissions caméra, Internet, galerie)
├── ios/                                 # Config iOS (NSCameraUsageDescription, NSPhotoLibraryUsageDescription)
├── test/
│   └── widget_test.dart                 # Tests unitaires QrConfig + QrColorPicker
├── pubspec.yaml
├── analysis_options.yaml
└── README.md
```

## Installation

### Prérequis
- Flutter SDK ≥ 3.19.0 (Dart ≥ 3.3.0)
- Android Studio ou Xcode selon la plateforme cible
- Un appareil physique **recommandé** (la caméra ne fonctionne pas sur simulateur)

### Étapes

```bash
# 1. Cloner / extraire le projet
cd scan_and_co

# 2. Récupérer les dépendances
flutter pub get

# 3. Lancer les tests
flutter test

# 4. Lancer l'app sur un appareil
flutter run
```

### Build de release

```bash
# Android APK
flutter build apk --release

# iOS (requiert macOS + Xcode)
flutter build ios --release
```

## Permissions

### Android (`android/app/src/main/AndroidManifest.xml`)
- `CAMERA` — scan de codes
- `INTERNET` — appels API Open Food Facts
- `READ/WRITE_EXTERNAL_STORAGE` — export PNG (legacy)

### iOS (`ios/Runner/Info.plist`)
- `NSCameraUsageDescription` — "Scan & Co utilise la caméra pour scanner des codes-barres et des QR codes."
- `NSPhotoLibraryAddUsageDescription` — Sauvegarde des QR générés

## API Open Food Facts

L'application interroge l'endpoint public :

```
GET https://world.openfoodfacts.org/api/v2/product/{barcode}.json
    ?fields=product_name,brands,image_front_small_url,nutriscore_grade,nutriments,...
```

Aucune clé API requise. Le `User-Agent` est positionné à `ScanAndCo/1.0 (Flutter)` conformément aux bonnes pratiques d'Open Food Facts.

## Architecture & bonnes pratiques

- **Séparation des couches** : `models` (data) / `services` (logique métier + IO) / `screens` (UI) / `widgets` (UI réutilisable)
- **Dependency Injection** : `HistoryService` et `OpenFoodFactsService` sont injectés dans `main.dart` et passés aux écrans via constructeur
- **Immutable models** : `ScanRecord` et `QrConfig` utilisent `copyWith` pour les mises à jour
- **StatefulWidget local** : chaque écran gère son propre état, pas de state management global lourd
- **Material 3** : thème cohérent avec le design system moderne de Google
- **Tests unitaires** : validation de l'encodage QR (URL, Wi-Fi, etc.) dans `test/widget_test.dart`

## Limites connues

1. **Export PNG** : la conversion finale `ui.Image → bytes PNG → Gal` nécessite des imports conditionnels plateforme. Le code actuel rend l'image en mémoire et laisse un placeholder pour l'écriture en galerie — à compléter avec `path_provider` + `gal.Gal.putImageBytes()` en production.
2. **Caméra sur simulateur** : non supportée par `mobile_scanner`. Testez sur un appareil réel.
3. **Open Food Facts** : tous les codes-barres ne sont pas présents dans la base. L'app gère proprement le cas "produit introuvable" avec un bouton de réessai.

## Roadmap suggérée

- [ ] Export PNG complet (intégration `gal` + `path_provider`)
- [ ] Mode sombre
- [ ] Scan en lot (multi-codes d'un coup)
- [ ] Favoris / tags sur l'historique
- [ ] Cache offline des produits scannés (SQLite/Hive)
- [ ] Internationalisation FR/EN via `flutter_localizations`

## Licence

Projet pédagogique — usage libre pour apprentissage et prototypes.
