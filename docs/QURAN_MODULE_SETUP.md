# Guide d'installation et de lancement – Module Coran (Adhkar Elmuslima ✨)

## 1. Prérequis

- Flutter `3.38.6` / Dart `3.10.7` (ou compatible)
- Compte **Quran Foundation Developer Console** (pour `QF_CLIENT_ID` et `QF_CLIENT_SECRET`)
- Compte **Cloudflare** (gratuit pour le plan Workers standard) — ou alternative équivalente
- Node.js 18+ & npm pour déployer le backend serverless `backend/`
- Android SDK pour compiler Android (macOS + Xcode requis pour compiler iOS)

> **Sécurité absolue :** Ne placez **jamais** `QF_CLIENT_SECRET` dans le code Flutter, `pubspec.yaml`, `.env` embarqué ou Git.

---

## 2. Configurer et démarrer le backend proxy (`backend/`)

### 2.1 Développement local

```bash
cd backend
npm install
cp .env.example .dev.vars
```

Renseignez dans `backend/.dev.vars` (déjà ignoré par Git) :
- `QF_ENV=prelive` (pour les tests initiaux — sourates 1 à 2 selon QF) ou `production`
- `QF_CLIENT_ID=<votre client id>`
- `QF_CLIENT_SECRET=<votre client secret>`
- `QF_SCOPES=<scopes EXACTEMENT accordés dans Developer Console>`
- `APP_PROXY_KEY=<optionnel, clé légère applicative>`

Puis lancez :
```bash
npm run dev
```

Vérifiez le healthcheck :
```bash
curl http://127.0.0.1:8787/health
```

### 2.2 Déploiement Cloudflare Workers (production)

```bash
cd backend
npx wrangler secret put QF_CLIENT_ID
npx wrangler secret put QF_CLIENT_SECRET
# Optionnel :
# npx wrangler secret put APP_PROXY_KEY
npm run deploy
```

Mettez à jour `QF_ENV = "production"` dans `backend/wrangler.toml` uniquement lorsque votre application de production est approuvée dans la Developer Console Quran Foundation.

---

## 3. Variables d'environnement / flags Flutter

L'application Flutter ne reçoit **aucun secret Quran Foundation**, uniquement l'URL du backend proxy :

```bash
flutter run --dart-define=QURAN_PROXY_BASE_URL=https://votre-worker.workers.dev
```

Si vous avez activé `APP_PROXY_KEY` côté Worker :

```bash
flutter run \
  --dart-define=QURAN_PROXY_BASE_URL=https://votre-worker.workers.dev \
  --dart-define=QURAN_PROXY_APP_KEY=votre_cle_applicative
```

Pour un build Android release :

```bash
flutter build apk --release \
  --dart-define=QURAN_PROXY_BASE_URL=https://votre-worker.workers.dev
```

---

## 4. Base de données locale SQLite (Drift)

- Stockée **localement sur le téléphone** dans le répertoire privé de l'application (`quran.sqlite`).
- Aucune base de données serveur n'est requise.
- Les fichiers audio téléchargés sont stockés hors de SQLite, dans `<appSupportDir>/quran_audio/`.
- Génération du code Drift après modification du schéma :

```bash
dart run build_runner build --force-jit --delete-conflicting-outputs --build-filter="lib/core/database/*.g.dart"
```

*(Note : sur cet environnement Dart 3.10.7 / Flutter 3.38.6, le flag `--force-jit` est nécessaire car `dart compile` AOT ne supporte pas encore les build hooks des dépendances natives.)*

---

## 5. Coûts d'infrastructure estimés

| Composant | Plan gratuit | Remarque |
| --- | --- | --- |
| Cloudflare Workers | 100 000 requêtes / jour gratuit | Largement suffisant au démarrage (le mode offline-first réduit drastiquement les appels) |
| Base de données SQLite | 0 € | 100 % locale sur l'appareil |
| Stockage audio hors ligne | 0 € serveur | Téléchargé depuis le CDN officiel QF dans l'espace privé de l'utilisatrice |
| Quran Foundation Content API | Selon les conditions du compte développeur | Respecter les limites de débit et les crédits/attributions |
