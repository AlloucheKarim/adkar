# Rapport de Tests – Module Coran (Adhkar Elmuslima ✨)

> Exécuté le 22 décembre 2026 sur Windows (`windows_x64`), Flutter `3.38.6`, Dart `3.10.7`.

---

## 1. Analyse statique (`flutter analyze`)

Périmètre : `lib/core/database`, `lib/core/storage`, `lib/features/quran`, `lib/features/quran_audio`, `lib/features/quran_bookmarks`, `lib/features/quran_radio`, `lib/features/quran_search`, `lib/features/quran_sync`, `lib/features/quran_tafsir`, `test/unit`, `test/widget`.

- **Résultat** : `No issues found! (ran in 36.6s)` — **0 erreur, 0 warning, 0 info**.

---

## 2. Tests unitaires et widget (`flutter test test/unit test/widget`)

- **Résultat** : **`18/18 All tests passed!`**

| Fichier de test | Couverture | Résultat |
| --- | --- | --- |
| `test/unit/arabic_search_normalizer_test.dart` | Normalisation arabe (recherche uniquement), accents FR, références `2:255` | 3/3 ✅ |
| `test/unit/content_sync_test.dart` | Filtre canonique, bootstrap multi-pages, mutations CREATE/UPDATE/DELETE, rollback réseau, snapshot atomique | 4/4 ✅ |
| `test/unit/quran_database_test.dart` | SQLite Drift v2 : CRUD, recherche hors ligne AR/FR/réf, favoris/notes/progression, intégrité | 3/3 ✅ |
| `test/unit/quran_dtos_test.dart` | Préservation Uthmani, nom FR sourate, URLs audio, `RecitationScope` | 4/4 ✅ |
| `test/unit/tajweed_parser_test.dart` | Parsing `<tajweed class="...">` sans altérer les caractères ni diacritiques, couleurs adaptées au mode nuit | 2/2 ✅ |
| `test/widget/quran_ui_test.dart` | `QuranHomeScreen` hors ligne, `QuranReaderScreen` Mushaf + barre inférieure 6 icônes (`القائمة`, `الورد اليومي`, `التركيز`, `التلاوة`, `العرض`, `المزيد`) | 2/2 ✅ |

---

## 3. Ce qui reste à valider manuellement / hors poste

1. **Rotation du `QF_CLIENT_SECRET`** et déploiement Cloudflare Workers (`backend/`) en `production`.
2. **Test en direct** sur appareil Android/iOS ou Chrome (Mushaf Tajwid avec vraies balises `text_uthmani_tajweed` retournées par Quran Foundation, radios MP3Quran, audio répétition + pause, mode avion).
3. **Build iOS** sur macOS/Xcode.
4. **Fonctionnalité R&D hors périmètre initial** : correction vocale de mémorisation hors ligne (`سمّع`).
