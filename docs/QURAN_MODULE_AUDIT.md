# Audit du Projet Existant – Module Coran (Adhkar Elmuslima ✨)

> Date de l'audit : 20 décembre 2026
> Dépôt : `f:\adkars` (`adhkars_app` v2.1.0+13)

---

## 1. Environnement et Technologies

| Élément | Version / État |
| --- | --- |
| Flutter | `3.38.6` (channel stable, revision `8b87286849`) |
| Dart SDK | `3.10.7` (constraint `pubspec.yaml` : `^3.10.7`) |
| OS de développement | Windows (`windows_x64`) — compilation Android possible, **compilation iOS indisponible localement (macOS/Xcode requis)** |
| Android | `compileSdk = 36`, `targetSdk = 36`, `minSdk = flutter.minSdkVersion`, Java 17, `isCoreLibraryDesugaringEnabled = true`, `applicationId = com.adhkars.app.adhkars_app`, `android/key.properties` présent (non lu) |
| iOS | `Info.plist` configuré, `CFBundleDisplayName = أذكار المسلمة`, orientations portrait + paysage, `ITSAppUsesNonExemptEncryption = false` |
| Backend existant | Aucun (`backend/` absent) |
| Documentation existante | `docs/` absent |

---

## 2. Packages existants (`pubspec.yaml`)

### Dépendances runtime
- `google_fonts: ^6.3.2` (Noto Naskh Arabic, Scheherazade New, Outfit)
- `flutter_svg: ^2.0.10+1`
- `intl: ^0.20.2`
- `flutter_localizations` (SDK)
- `hijri: ^3.0.0`
- `shared_preferences: ^2.5.4` (unique stockage local actuel)
- `adhan: ^2.0.0+1`
- `geolocator: ^13.0.4`
- `share_plus: ^10.1.4` (réutilisable pour le partage de versets)
- `image_picker: ^1.2.3`

### DevDependencies
- `flutter_test` (SDK)
- `flutter_lints: ^6.0.0`
- `flutter_launcher_icons: ^0.13.1`

### Packages absents à ajouter pour le module Coran
- Gestion d'état modulaire : `flutter_riverpod`
- Réseau : `dio`
- Base de données locale SQLite : `drift`, `drift_flutter` (ou `sqlite3_flutter_libs` + `path_provider` + `path`), `drift_dev`, `build_runner`
- Audio : `just_audio`, `audio_session` (recommandé pour gestion des interruptions audio)
- Connectivité : `connectivity_plus`
- Stockage sécurisé (si nécessaire) : `flutter_secure_storage` (note : aucun secret QF dans Flutter)
- Tâches arrière-plan Android : `workmanager` (vérifier compatibilité Flutter 3.38 / Android SDK 36)

---

## 3. Architecture existante (`lib/`)

```text
lib/
  main.dart
  core/
    app_image_helper.dart
    design_system.dart        # AppColors, AppTypography
    gratitude_service.dart    # Singleton ChangeNotifier + SharedPreferences
    intention_service.dart
    models.dart               # DhikrCategory, Dhikr
    platform_utils.dart
    prayer_service.dart
    progress_service.dart     # Singleton ChangeNotifier + SharedPreferences
    repository.dart           # Données adhkars locales statiques
    theme.dart                # AppTheme.lightTheme (Material 3)
    theme_service.dart        # Singleton ChangeNotifier jour/nuit (auto 18h-6h + toggle)
    transitions.dart          # BookPageRoute
    utils.dart                # StringExtension (preventOrphan, stripKasraFromShadda)
  features/
    dhikr_detail/
    dhikr_list/               # Contient déjà surat_al_mulk_screen.dart (ne pas supprimer)
    feelings/
    home/                     # HomeScreen, DailyAdhkarHubScreen, GratitudeScreen, etc.
      widgets/                # contact_sheet, gratitude_corner, prayer_indicator, share_sheet...
    onboarding/               # SplashScreen
    tasbih/
  shared/
    counter_widget.dart
    flower_progress.dart
    scaffold_with_background.dart
```

### Constats clés
1. **Navigation** : `Navigator.push(context, BookPageRoute(page: ...))` (pas de `go_router`).
2. **Gestion d'état** : Singletons `ChangeNotifier` + `ListenableBuilder` / `addListener`. L'ajout de `flutter_riverpod` via `ProviderScope` autour de `AdhkarsApp` permet de respecter l'existant sans réécrire les services actuels.
3. **Thème clair / sombre** :
   - `MaterialApp` ne définit **que** `theme: AppTheme.lightTheme` (pas de `darkTheme`).
   - Le mode nuit est géré dynamiquement par **`ThemeService().isNightMode`** (écoute via `ListenableBuilder`).
   - Palette principale :
     - Rose poudré : `#F4C6D7` (`AppColors.primary`), `#FAE8EE` (`AppColors.surface`)
     - Crème : `#FFF8F0` (`AppColors.background`), `#FFF6EC` (`AppColors.secondary`)
     - Doré : `#E6C98A` (`AppColors.accent`), `#C09D63`
     - Textes jour : `#5D4037`, `#8D6E63`, `#4A4A4A`
     - Textes nuit : `#F5F5DC`, `#E6C98A`, surface `#4E342E`
   - Fond graphique : `ScaffoldWithBackground` (`assets/images/background_v3.png` le jour, `assets/images/background_night.jpg` la nuit).
4. **Polices** :
   - Locale : `Thuluth` (`assets/fonts/Thuluth.ttf`) — utilisée pour les titres décoratifs.
   - Via `google_fonts` : `Noto Naskh Arabic`, `Scheherazade New`, `Outfit`.
   - **Attention mode hors ligne** : `google_fonts` télécharge les polices au premier accès si elles ne sont pas embarquées dans `assets/fonts/`. Pour un affichage coranique hors ligne garanti (diacritiques Uthmani intacts), il est recommandé de prévoir une police coranique locale embarquée (ou fallback propre) sans dépendre du réseau.
5. **Localisation & RTL** :
   - `main.dart` force `locale: const Locale('ar', '')` et `supportedLocales: const [Locale('ar', '')]`.
   - Toute l'interface est donc **RTL** par défaut.
   - Pour les traductions françaises, tafsirs en français et textes LTR dans le module Coran, il faudra explicitement appliquer `Directionality(textDirection: TextDirection.ltr, ...)` sans modifier la locale globale de l'existant.
6. **Point critique texte sacré (`lib/core/utils.dart`)** :
   - `stripKasraFromShadda()` modifie les caractères Unicode (`\u0651\u0650` → `\u0651`).
   - **Règle absolue** : ne **jamais** appeler `stripKasraFromShadda()` ni `preventOrphan()` sur un texte coranique (versets ou mots).
7. **Permissions Android manquantes** :
   - `AndroidManifest.xml` ne déclare actuellement que `ACCESS_FINE_LOCATION` et `ACCESS_COARSE_LOCATION`.
   - Il manque `INTERNET` et `ACCESS_NETWORK_STATE` (et `WAKE_LOCK` / `FOREGROUND_SERVICE` / `FOREGROUND_SERVICE_MEDIA_PLAYBACK` si lecture audio en arrière-plan).
8. **iOS `Info.plist`** :
   - Ajouter `UIBackgroundModes` (`audio`) si la lecture audio en arrière-plan est activée.
   - Aucune permission supplémentaire bloquante pour HTTPS / stockage privé.
9. **Tests existants** :
   - `test/widget_test.dart` est obsolète (recherche `'Adhkars'` et `'Adhkār du Matin'` alors que l'app est en arabe). Il ne sera pas supprimé ni altéré inutilement.
10. **Fonctionnalités existantes à préserver** :
    - `lib/features/dhikr_list/surat_al_mulk_screen.dart` reste intact.
    - Tous les écrans `HomeScreen` existants restent fonctionnels ; seule une carte d'entrée vers **القرآن الكريم** sera ajoutée sur `HomeScreen` en réutilisant `_FeatureSection`.

---

## 4. Composants réutilisables

| Composant | Chemin | Usage dans le module Coran |
| --- | --- | --- |
| `ScaffoldWithBackground` | `lib/shared/scaffold_with_background.dart` | Fond jour/nuit homogène |
| `AppColors`, `AppTypography` | `lib/core/design_system.dart` | Palette et styles typographiques |
| `ThemeService` | `lib/core/theme_service.dart` | Réactivité mode jour / mode nuit |
| `BookPageRoute` | `lib/core/transitions.dart` | Transitions de navigation |
| `share_plus` | `pubspec.yaml` | Partage de versets + référence |
| `assets/images/header_frame_a.png` / `doua_frame-night.png` | `assets/images/` | Carte d'entrée sur `HomeScreen` |
| `assets/images/divider.png` | `assets/images/` | Séparateur décoratif |

---

## 5. Risques techniques identifiés

1. **Absence d'identifiants Quran Foundation (`QF_CLIENT_ID` / `QF_CLIENT_SECRET`)** : le backend proxy sera complet et prêt au déploiement, mais les tests réseau réels contre `apis-prelive.quran.foundation` / `apis.quran.foundation` dépendront des clés fournies dans Developer Console.
2. **Compilation iOS sous Windows** : impossible localement sans macOS/Xcode. La configuration `Info.plist` et les fichiers Dart/Flutter seront vérifiés, le build iOS devra être lancé sur macOS/CI.
3. **Polices hors ligne** : `google_fonts` peut ne pas avoir encore téléchargé `Scheherazade New` / `Noto Naskh Arabic` si l'utilisatrice ouvre l'app directement hors ligne.
4. **Permissions Android** : absence de `INTERNET` et `ACCESS_NETWORK_STATE` dans `AndroidManifest.xml` (empêcherait tout appel API/audio/sync en release).
5. **Taille des données Content Sync** : `word_by_word_translations` et `tafsirs` peuvent représenter plusieurs dizaines de Mo — pagination, transactions SQLite par lot et progression UI non bloquante indispensables.
6. **Règle d'intégrité coranique** : ne jamais altérer les diacritiques, l'ordre des mots ni associer une traduction/tafsir au mauvais `verse_key`.
7. **Incompatibilités potentielles de build avec Dart 3.10 / Flutter 3.38 / AGP / SDK 36** : à vérifier dès `flutter pub get`, `flutter analyze` et `flutter build apk --debug`.

---

## 6. Modifications minimales sur l'existant

1. `pubspec.yaml` : ajout des dépendances nécessaires au module Coran (et `flutter_riverpod`).
2. `lib/main.dart` : envelopper `AdhkarsApp` dans `ProviderScope` (sans changer le thème ni la locale ni la navigation existante).
3. `lib/features/home/home_screen.dart` : ajout d'une seule carte `_FeatureSection` **القرآن الكريم** ouvrant le module Coran.
4. `android/app/src/main/AndroidManifest.xml` : ajout des permissions `INTERNET`, `ACCESS_NETWORK_STATE` (et `WAKE_LOCK` si nécessaire).
5. `ios/Runner/Info.plist` : ajout `UIBackgroundModes` (`audio`) pour le lecteur audio (optionnel et non destructif).

---

## 7. Plan d'intégration

1. Vérifier la documentation officielle Quran Foundation v4, OAuth2 (`client_credentials`) et Content Sync.
2. Rédiger `docs/QURAN_MODULE_ARCHITECTURE.md`.
3. Construire le backend serverless Cloudflare Workers (TypeScript) dans `backend/`.
4. Implémenter la base SQLite/Drift dans `lib/core/database/` avec migrations et index.
5. Implémenter les couches `domain` / `data` / `services` / `presentation` pour `quran`, `quran_sync`, `quran_audio`, `quran_tafsir`, `quran_bookmarks`, `quran_search`.
6. Intégrer l'entrée **القرآن الكريم** sur `HomeScreen`.
7. Écrire et exécuter les tests unitaires, d'intégrité coranique, SQLite, Content Sync, audio et widget.
8. Exécuter `flutter pub get`, `flutter analyze`, `flutter test`, et build Android debug.
9. Compléter toute la documentation et livrer le bilan final honnête (y compris ce qui nécessite encore des identifiants externes ou macOS).
