# Référence API – Module Coran (Adhkar Elmuslima ✨)

## 1. Endpoints officiels Quran Foundation utilisés par le backend proxy

Base URLs officielles :
- **Préproduction** : `https://apis-prelive.quran.foundation/content/api/v4` (OAuth2 : `https://prelive-oauth2.quran.foundation/oauth2/token`)
- **Production** : `https://apis.quran.foundation/content/api/v4` (OAuth2 : `https://oauth2.quran.foundation/oauth2/token`)

Authentification **côté serveur uniquement** :
- `POST /oauth2/token` (`application/x-www-form-urlencoded`, `grant_type=client_credentials`, `client_id`, `client_secret`, `scope`)
- Token mis en cache mémoire avec renouvellement anticipé (60 s avant expiration) et retry unique sur `401`.
- Headers transmis sur chaque appel Content API v4 :
  - `x-auth-token: <access_token>`
  - `x-client-id: <QF_CLIENT_ID>`

---

## 2. Routes exposées par le Worker (`backend/src/routes/content.ts`)

Liste blanche stricte (GET uniquement, aucun proxy ouvert) :

| Route proxy | Upstream QF Content API v4 | Paramètres autorisés | Cache HTTP |
| --- | --- | --- | --- |
| `/health` | *(local)* | — | — |
| `/chapters` | `/chapters` | `language` | 24 h |
| `/chapters/:id` | `/chapters/:id` | `language` | 24 h |
| `/chapters/:id/info` | `/chapters/:id/info` | `language` | 24 h |
| `/verses/by_chapter/:id` | `/verses/by_chapter/:id` | `language`, `words`, `translations`, `audio`, `tafsirs`, `word_fields`, `translation_fields`, `fields`, `page`, `per_page` | 1 h |
| `/verses/by_key/:key` | `/verses/by_key/:key` | `language`, `words`, `translations`, `audio`, `tafsirs`, `word_fields`, `translation_fields`, `fields` | 1 h |
| `/verses/by_page/:page` | `/verses/by_page/:page` | `language`, `words`, `translations`, `audio`, `tafsirs`, `word_fields`, `translation_fields`, `fields` | 1 h |
| `/resources/translations` | `/resources/translations` | `language` | 24 h |
| `/resources/tafsirs` | `/resources/tafsirs` | `language` | 24 h |
| `/resources/recitations` | `/resources/recitations` | `language` | 24 h |
| `/resources/chapter_reciters` | `/resources/chapter_reciters` | `language` | 24 h |
| `/resources/sync` | `/resources/sync` | `resources`, `bootstrap`, `sync_token`, `limit`, `page` | `no-store` |
| `/tafsirs/:id/by_ayah/:key` | `/tafsirs/:id/by_ayah/:key` | `locale` | 24 h |
| `/tafsirs/:id/by_chapter/:id` | `/tafsirs/:id/by_chapter/:id` | `locale`, `page`, `per_page` | 24 h |
| `/recitations/:id/by_chapter/:ch` | `/recitations/:id/by_chapter/:ch` | `page`, `per_page` | 24 h |
| `/chapter_recitations/:id` | `/chapter_recitations/:id` | `language` | 24 h |
| `/chapter_recitations/:id/:ch` | `/chapter_recitations/:id/:ch` | `segments` | 24 h |

---

## 3. Ressources Quran Foundation confirmées vs dynamiques

| Ressource | ID | Statut |
| --- | --- | --- |
| `quran_core` | `1` | Confirmé dans la documentation Content Sync |
| `word_by_word_translations` (français) | `806` | Confirmé dans la documentation officielle Quran Foundation |
| `translations` (français complet) | *Dynamique* | Récupéré via `GET /resources/translations?language=fr` et sélectionné dans les paramètres (aucun ID codé en dur non vérifié) |
| `tafsirs` | *Dynamique* | Récupéré via `GET /resources/tafsirs` et sélectionné dans les paramètres |
| `chapter_recitations` | *Dynamique* | Récupéré via `GET /resources/chapter_reciters` (distinct de `recitations`) |
| `recitations` (par verset) | *Dynamique* | Récupéré via `GET /resources/recitations` (non interchangeable avec `chapter_reciters`) |

---

## 4. Gestion des erreurs côté proxy

- `401` : purge du cache token, rafraîchissement OAuth2, une seconde tentative avant renvoi `upstream_unauthorized`.
- `403` : renvoi `upstream_forbidden` (vérifier `QF_ENV` vs clés API et scopes accordés).
- `429` : renvoi `rate_limited` + header `Retry-After`.
- `5xx` : renvoi `502 upstream_server_error`.
- Aucune journalisation de `QF_CLIENT_SECRET`, `access_token` ou `x-auth-token`.
