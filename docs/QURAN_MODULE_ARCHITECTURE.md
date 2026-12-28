# Architecture du Module Coran – Adhkar Elmuslima ✨

## 1. Principe directeur (Offline-First)

```mermaid
flowchart TB
    UI["Presentation (Screens / Widgets / Riverpod)"] --> Domain["Domain (Entities / Repository Interfaces / Use Cases)"]
    Domain --> Repo["Data (Repository Implementations)"]
    Repo --> Local["SQLite / Drift (Source de vérité UI)"]
    Repo --> AudioFS["Stockage privé audio (path_provider)"]
    Sync["Content Sync Service (bootstrap + delta + snapshots)"] --> Local
    Sync --> API["QuranApiClient (Dio)"]
    API --> Proxy["Backend Serverless (Cloudflare Worker)"]
    Proxy --> OAuth["OAuth2 client_credentials (cache token)"]
    Proxy --> QF["Quran Foundation Content API v4"]
```

**Règle d'or :**
- L'interface lit exclusivement via les repositories / providers Riverpod.
- Les repositories privilégient **toujours** SQLite (source de vérité locale).
- L'application Flutter **ne contient jamais** `QF_CLIENT_SECRET` ni de token OAuth2 Quran Foundation.
- Aucune donnée coranique fictive n'est embarquée en production.
- Le texte arabe Uthmani (`text_uthmani` et mots) n'est **jamais** normalisé ni modifié à l'affichage (`stripKasraFromShadda()` interdit).

---

## 2. Intégration avec l'existant

- **Existant préservé** : `ThemeService`, `ProgressService`, `GratitudeService`, `PrayerService`, `ScaffoldWithBackground`, `AppColors`, `AppTypography`, `BookPageRoute`, `SuratAlMulkScreen`.
- **Riverpod** : ajouté via `ProviderScope` dans `lib/main.dart`, coexistant proprement avec les singletons `ChangeNotifier` existants.
- **Thème clair / sombre** : tous les écrans du module Coran écoutent `ThemeService()` via `ListenableBuilder` et réutilisent la palette rose poudré / crème / doré / brun chaud (jour) et nuit (`#F5F5DC`, `#E6C98A`, `#4E342E`).
- **Directionnalité (RTL / LTR)** : l'application reste en locale `ar` (RTL). Les blocs en français (traduction, tafsir FR, libellés FR) sont encapsulés dans `Directionality(textDirection: TextDirection.ltr, ...)`.

---

## 3. Organisation des dossiers

```text
lib/
  core/
    database/
      quran_database.dart           # Base Drift SQLite (10 tables + index + migrations)
      quran_database.g.dart         # Code généré par build_runner
      quran_database_connection.dart
    errors/
      quran_exceptions.dart         # Hiérarchie d'erreurs typées (réseau, auth, sync, audio, storage)
    network/
      quran_api_client.dart         # Client Dio vers le backend proxy (jamais de secret QF)
      connectivity_service.dart     # Surveillance réseau via connectivity_plus
    storage/
      quran_preferences_store.dart  # Préférences légères de lecture (police, espacement, modes)
      quran_audio_file_store.dart   # Gestion fichiers audio privés (path_provider)
  features/
    quran/
      domain/
        entities/                   # Chapter, Verse, Translation, WordItem, TafsirEntry, Reciter, etc.
        repositories/               # Interfaces abstraites (QuranRepository, SyncRepository, AudioRepository...)
        usecases/                   # GetChapters, GetVersesByChapter, SearchQuran, ToggleBookmark, etc.
      data/
        models/                     # DTOs JSON Quran Foundation v4 & Content Sync
        datasources/                # RemoteDataSource (proxy API) & LocalDataSource (Drift)
        repositories/               # Implémentations offline-first
      presentation/
        providers/                  # Riverpod providers & controllers
        screens/
          quran_home_screen.dart    # Accueil Coran (القرآن الكريم, reprendre, sourates, recherche, favoris)
          quran_reader_screen.dart  # Lecteur (arabe Uthmani, FR, mot-à-mot, tafsir, audio mini-bar)
          quran_settings_sheet.dart # Taille police, espacement, mode immersif, ressource FR/tafsir
        widgets/                    # Cartes sourates, tuiles verset, barre audio, bannière sync/offline
    quran_audio/
      services/quran_audio_service.dart      # Lecteur just_audio singleton + cycle de vie + download manager
      presentation/reciters_sheet.dart       # Sélecteur officiel de récitateurs + téléchargements
      presentation/downloads_screen.dart     # Gestion des téléchargements hors ligne & espace disque
    quran_tafsir/
      presentation/tafsir_sheet.dart         # Bottom sheet Tafsir (commentateur, texte, source, langue)
    quran_bookmarks/
      presentation/bookmarks_screen.dart     # Favoris locaux avec note personnelle & suppression
    quran_search/
      domain/arabic_search_normalizer.dart   # Normalisation dédiée UNIQUEMENT aux requêtes de recherche
      presentation/quran_search_screen.dart  # Recherche hors ligne (sourate, arabe, FR, référence)
    quran_sync/
      services/content_sync_service.dart     # Bootstrap, snapshots, pagination, mutations, tokens canoniques
      services/background_sync_scheduler.dart# Tâche périodique Android (workmanager) + iOS hooks
      presentation/sync_status_screen.dart   # État détaillé de synchronisation & ressources disponibles

backend/
  src/
    index.ts                        # Routeur Cloudflare Worker
    config/env.ts                   # Validation variables d'env & URLs prelive/prod
    services/oauth.ts               # OAuth2 client_credentials, cache mémoire, renouvellement anticipé
    services/qf_client.ts           # Proxy HTTP vers Quran Foundation v4 avec retry 401/429/5xx
    middleware/rate_limit.ts        # Limitation de débit IP/route en mémoire (sans logs sensibles)
    routes/content.ts               # Routes exposées à Flutter (whitelist stricte)
  wrangler.toml
  package.json
  tsconfig.json
  .env.example
```

---

## 4. Schéma de base de données locale (SQLite / Drift)

10 tables principales, avec conservation des identifiants Quran Foundation :

1. **`chapters`** : `id`, `name_arabic`, `name_simple`, `name_complex`, `name_french`, `revelation_place`, `revelation_order`, `verses_count`, `chapter_order`, `bismillah_pre`
2. **`verses`** : `id`, `verse_key` (unique), `chapter_id` (index), `verse_number`, `text_uthmani`, `juz_number`, `hizb_number`, `rub_el_hizb_number`, `page_number` (index), `search_text_ar` (colonne normalisée **exclusivement** pour la recherche, jamais affichée)
3. **`translations`** : `id`, `verse_key` (index), `resource_id` (index), `language`, `text`, `resource_name`, `search_text`
4. **`word_translations`** : `id`, `verse_key` (index), `word_id`, `resource_id` (index), `position`, `text_uthmani`, `translation_text`, `transliteration`, `char_type_name`, `audio_url`
5. **`tafsirs`** : `id`, `verse_key` (index), `resource_id` (index), `text`, `author_name`, `resource_name`, `language`
6. **`recitations`** : `id`, `reciter_id` (index), `chapter_id` (index), `verse_key` (index), `audio_url`, `duration_ms`, `is_chapter_level`, `segments_json`
7. **`reciters`** : `id`, `name`, `arabic_name`, `style`, `recitation_type` (`ayah` | `chapter`), `language_name`
8. **`bookmarks`** : `id` (auto), `verse_key` (unique), `created_at`, `note`
9. **`reading_progress`** : `id` (singleton `1`), `last_verse_key`, `last_chapter_id`, `scroll_position`, `updated_at`
10. **`downloads`** : `id` (auto), `reciter_id`, `chapter_id`, `recitation_type`, `file_path`, `file_size`, `bytes_downloaded`, `download_status` (`pending` | `downloading` | `completed` | `failed` | `paused`), `updated_at`
11. **`sync_state`** : `id` (auto), `resource_filter` (unique canonique), `sync_token`, `last_successful_sync`, `status`, `last_error`
12. **`quran_resources_catalog`** : `resource_type`, `resource_id`, `name`, `author_name`, `language_name`, `slug` (cache du catalogue officiel récupéré dynamiquement)

> **Migration non destructive** : `schemaVersion = 1` avec stratégie `onUpgrade` additive uniquement (aucun `DROP TABLE` sur `bookmarks` ou `reading_progress`).

---

## 5. Stratégie Content Sync

- **Endpoint officiel** : `GET /content/api/v4/resources/sync`
- **Filtre canonique** : trié alphabétiquement et normalisé (`group:id1,id2;...`). Un `sync_token` n'est **jamais** réutilisé pour un filtre différent.
- **Cycle** :
  1. Bootstrap (`bootstrap=true&resources=...`).
  2. Boucle de pagination tant que `has_more == true`.
  3. Pour chaque mutation contenant `snapshot_url` non null : téléchargement du snapshot puis remplacement transactionnel de la ressource ciblée.
  4. Application transactionnelle des mutations `RESOURCE_CREATE`, `RESOURCE_UPDATE`, `RESOURCE_DELETE`, `RESOURCE_INVALIDATE`.
  5. Enregistrement de `next_sync_token` et `last_successful_sync` uniquement après validation complète de la transaction.
  6. En cas d'échec réseau / parsing : rollback transactionnel, les données locales existantes restent intactes.
- **Fréquence** : premier lancement du module, ouverture si `last_successful_sync > 7 jours`, reconnexion réseau, tâche périodique Android (`workmanager` avec contrainte réseau + batterie, sans promesse d'heure exacte).

---

## 6. Stratégie Audio

- **Instance unique** `just_audio` encapsulée dans `QuranAudioService`.
- **Double résolution de source** :
  1. Vérifie d'abord si le fichier téléchargé existe localement dans `downloads` (`download_status == 'completed'`).
  2. Sinon, streaming HTTPS depuis l'URL fournie par l'API Quran Foundation (en gérant l'erreur si hors ligne).
- **Séparation stricte des IDs QF** :
  - Récitateurs par verset (`ayah`) : `/resources/recitations` & `/recitations/{id}/by_chapter/{chapter}`.
  - Récitateurs par sourate (`chapter`) : `/resources/chapter_reciters` & `/chapter_recitations/{id}/{chapter}`.
- **Gestion des interruptions** : `audio_session` configuré pour la lecture média (`AudioSessionConfiguration.music()`).

---

## 7. Dépendances à ajouter (`pubspec.yaml`)

| Package | Rôle | Justification |
| --- | --- | --- |
| `flutter_riverpod` | Gestion d'état modulaire | Recommandé, non intrusif avec l'existant |
| `dio` | Client HTTP | Intercepteurs, timeouts, annulation de téléchargements |
| `drift` + `sqlite3_flutter_libs` | SQLite typé + migrations | Recommandé dans le cahier des charges |
| `path_provider` + `path` | Stockage privé SQLite & audio | Indispensable Android/iOS |
| `just_audio` + `audio_session` | Lecture audio + interruptions | Recommandé |
| `connectivity_plus` | Détection connectivité | Déclenchement sync / UX hors ligne |
| `workmanager` | Sync périodique Android | Tâche différable OS-friendly |
| `drift_dev` + `build_runner` *(dev)* | Génération code Drift | Requis par Drift |
| `mocktail` *(dev)* | Tests unitaires/mocks propres | Tests isolés API/Sync/Audio |

> Note : `flutter_secure_storage` est omis ou optionnel car aucun secret QF ni token OAuth2 n'est stocké sur le client Flutter. (Les préférences de lecture non sensibles restent dans `shared_preferences` déjà installé.)

---

## 8. Sécurité

- `QF_CLIENT_ID` et `QF_CLIENT_SECRET` vivent **uniquement** dans les secrets du backend Cloudflare Workers (`wrangler secret put`).
- Le client Flutter ne connaît que `QURAN_PROXY_BASE_URL` (injecté via `--dart-define=QURAN_PROXY_BASE_URL=...`).
- Aucun token OAuth2, secret ou header d'autorisation n'est journalisé.
- Whitelist stricte des routes proxy côté Worker (pas de proxy HTTP ouvert).
