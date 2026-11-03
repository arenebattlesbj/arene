# R-002 — Connexion sécurisée à la régie

- **Statut :** À faire
- **Outil :** Copilot
- **Dépendances :** constat 8 de `taches/R-001-relecture-complete.md`. Prépare R-003 (médias et duels) et R-004 (signalements, créateurs, campagnes).
- **Fichiers autorisés :**
  - En lecture/écriture : tout `apps/regie/src/`, et `apps/regie/package.json` pour ajouter un script `test` seulement.
  - Nouveau fichier : `apps/api/scripts/grant-role.ts`, et sa ligne de script dans `apps/api/package.json`.
  - En lecture/écriture : `.env.example` (racine), seulement pour documenter une variable de la régie, sans valeur secrète.
  - En lecture seule : `apps/api/src/auth/` (routes `/auth/connexion`, `/auth/connexion/verification`, `/auth/renouveler`, `/auth/deconnexion`, `/moi`) et la documentation de Next.js 16 installée dans `apps/regie/node_modules/next/dist/docs/` (lis `01-app/02-guides/data-security.md` et `backend-for-frontend.md` avant d'écrire).
  - En lecture/écriture : cette fiche, pour son statut et son compte rendu.
  - Aucune migration, aucun changement de l'API ni de dépendance. Tout autre fichier est hors périmètre : arrête-toi et demande.

## Objectif

Aujourd'hui, chaque page de la régie demande de coller un jeton à la main, et seul le jeton de développement marche. En production, personne ne pourrait se connecter. La régie doit se connecter avec un vrai compte qui a le rôle `regie` ou `admin`, avec la double vérification que l'API impose déjà à ces rôles.

## Contenu attendu

### 1. Se connecter

- Page `/connexion` : identifiant et mot de passe. Le navigateur parle seulement à la régie ; c'est le serveur Next.js qui appelle `POST /auth/connexion` avec `platform: "web"`.
- La clé d'appareil (`deviceKey`) est créée une fois par navigateur côté serveur et gardée dans un cookie `httpOnly`.
- Si l'API répond qu'une double vérification est nécessaire, la page demande le code reçu par e-mail, puis appelle `POST /auth/connexion/verification`.
- Une fois connecté, le serveur appelle `GET /moi`. Si les rôles ne contiennent ni `regie` ni `admin`, il appelle `POST /auth/deconnexion`, efface les cookies et affiche « Ce compte n'a pas accès à la régie. »
- Les erreurs de l'API sont affichées en clair, sans jamais révéler si un compte existe.

### 2. Garder la session en sécurité

- Le jeton d'accès et le jeton de renouvellement restent **uniquement** dans des cookies `httpOnly`, `SameSite=Strict`, `Secure` hors développement, `Path=/`. Jamais dans `localStorage`, jamais dans le JavaScript du navigateur, jamais dans les journaux.
- Toutes les pages, sauf `/connexion`, et toutes les routes `/api/*` exigent une session : sans session, une page redirige vers `/connexion` et une route `/api/*` répond 401. Utilise le mécanisme de Next.js 16 décrit dans sa documentation installée (fichier `proxy`), en plus d'un contrôle dans chaque route.
- Les routes `/api/*` existantes (batailles, campagnes, moment de vérité) lisent le jeton dans le cookie et n'acceptent plus d'en-tête `Authorization` venu du navigateur.
- Sur une réponse 401 de l'API, la régie renouvelle la session une seule fois (`POST /auth/renouveler`), puis rejoue la requête. Un seul renouvellement à la fois par session : deux renouvellements simultanés avec le même jeton font révoquer toute la session par l'API. Si le renouvellement échoue, efface les cookies et renvoie vers `/connexion`.
- Les requêtes `POST`, `PATCH` et `DELETE` vers `/api/*` vérifient que l'en-tête `Origin` est celui de la régie.

### 3. Se déconnecter et naviguer

- Un en-tête commun à toutes les pages : le pseudo de la personne connectée, des liens vers l'accueil, les batailles et les campagnes, et « Se déconnecter » (appelle `POST /auth/deconnexion`, efface les cookies).
- Retire les champs « jeton » des pages `batailles` et `campagnes`.

### 4. Donner le rôle à un compte

- `apps/api/scripts/grant-role.ts`, lancé par `pnpm --filter @arene/api role:grant -- <email> <regie|admin>` : donne le rôle à un compte existant dont l'e-mail est vérifié, en lisant `DATABASE_URL`. Affiche ce qui a été fait, refuse tout autre rôle, ne fait rien si le rôle est déjà présent. Il ne crée jamais de compte et n'affiche aucune donnée secrète.

## Critères d'acceptation

- Tests sans dépendance nouvelle (`node --test`, script `test` de la régie) des fonctions de session : options des cookies, contrôle du rôle, contrôle de l'origine, renouvellement unique quand deux requêtes reçoivent un 401 en même temps, nettoyage après un renouvellement refusé.
- `pnpm --filter @arene/regie typecheck`, `pnpm --filter @arene/regie test` et `pnpm --filter @arene/regie build` réussissent.
- `grep -rn "localStorage\|sessionStorage" apps/regie/src` ne renvoie rien, et aucun jeton n'apparaît dans un `console`.
- Le compte rendu donne au fondateur les étapes exactes pour essayer : démarrer la base et l'API, donner le rôle à son compte, ouvrir la régie, se connecter avec le code reçu par e-mail.

## Garde-fous et vérification

- Aucune commande Git en écriture, aucun service distant, aucune dépendance nouvelle, aucun build Android.
- Ne lance pas le serveur de la régie en tâche de fond ; le fondateur fera l'essai dans son navigateur.
- Colle les résultats réels des commandes dans le compte rendu. Si un point te bloque, écris précisément ce qui bloque.

## Compte rendu

À compléter à la fin de la tâche.
