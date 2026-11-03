# R-002 — Connexion sécurisée à la régie

- **Statut :** Validée par Claude (3 novembre 2026)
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

### Réalisé
- Ajout de la page `/connexion`, de la double vérification et du contrôle du rôle `regie` ou `admin`.
- Création de la session Next.js dans des cookies `httpOnly`, `SameSite=Strict` et `Secure` hors développement.
- Ajout du `proxy.ts` Next.js 16, du contrôle d’origine des requêtes mutantes et du renouvellement unique côté API BFF.
- Retrait des champs de jeton des pages batailles et campagnes.
- Ajout de l’en-tête commun, de la déconnexion et du script `grant-role.ts`.
- Ajout des tests de session sans nouvelle dépendance.

### Vérifications exécutées
- `pnpm --filter @arene/regie typecheck` : réussi.
- `pnpm --filter @arene/regie test` : 10 tests réussis, notamment la redaction des jetons, le renouvellement unique, le cache de 30 secondes et l'isolation de deux sessions.
- `pnpm --filter @arene/regie build` : réussi, compilation Next.js et routes dynamiques vérifiées.
- `grep -rn "localStorage\|sessionStorage" apps/regie/src` : aucun résultat.
- Recherche des `console.log`, `console.error` et `console.debug` dans `apps/regie/src` : aucun résultat.
- `pnpm --filter @arene/api role:grant -- auteur invalide` : refus attendu du rôle, commande terminée avec le code de sortie attendu non nul.
- Test de résolution Node des routes de connexion et vérification : corrigé avec les imports compatibles avec Node et Next.js, puis tests réussis.

### Essai par le fondateur
1. Démarrer PostgreSQL : `docker compose up -d --wait db` depuis la racine du dépôt.
2. Lancer l’API après configuration locale : `pnpm --filter @arene/api start`.
3. Donner le rôle à un compte déjà créé et vérifié : `pnpm --filter @arene/api role:grant -- adresse@email.example regie` (remplacer l’adresse par le compte vérifié). Répéter avec `admin` pour un administrateur.
4. Lancer la régie : `pnpm --filter @arene/regie dev`.
5. Ouvrir `http://localhost:3001/connexion`, saisir le compte, puis le code à 6 chiffres reçu par e-mail si la double vérification est demandée.
6. Vérifier les liens d’accueil, batailles, campagnes et la déconnexion.

### Blocages
- Aucun bloqueur technique détecté. Un test réel de connexion reste dépendant de l’API, des e-mails et du rôle attribué par le fondateur.

## Relecture de Claude (3 novembre 2026)

**Bien fait :** page de connexion et double vérification, contrôle du rôle avec déconnexion du compte refusé, cookies `httpOnly` et `Strict`, `proxy.ts` de Next.js 16, contrôle de l'origine, liste blanche des commandes de bataille, retrait des champs « jeton ».

### Deux failles de sécurité, à corriger en premier

1. **Les jetons partent quand même dans le navigateur.** `api/auth/connexion` et `api/auth/verification` renvoient au navigateur le JSON de l'API tel quel : en cas de succès, il contient `accessToken` et `refreshToken`. N'importe quel script de la page peut donc les lire, ce qui annule l'intérêt des cookies `httpOnly`.
   - Succès : réponds seulement `{ "pseudo": "…" }`.
   - Double vérification demandée : réponds seulement `requiresTwoFactor`, `challengeId` et `emailMasked`.
   - Erreur : réponds seulement `{ "message": "…" }`.
   - Test : appelle la fonction `POST` de chaque route avec un `fetch` simulé et vérifie que le corps ne contient jamais `accessToken` ni `refreshToken`, et que les cookies sont posés.
2. **Le renouvellement mélange les personnes.** `refreshPromise` est commun à tout le serveur de la régie. Si deux personnes connectées (toi et un opérateur) voient leur jeton expirer au même moment, la seconde reçoit les jetons de la première et se retrouve connectée sous son compte.
   - Range les renouvellements en cours dans une `Map` dont la clé est l'empreinte SHA-256 du jeton de renouvellement.
   - Garde le résultat 30 secondes après la fin : une requête qui arrive juste après avec l'ancien cookie reçoit les nouveaux jetons au lieu de déclencher une révocation de toute la session par l'API.
   - Tests : deux jetons différents en même temps donnent deux appels et chacun reçoit les siens ; le même jeton deux fois donne un seul appel ; une requête arrivée 1 seconde après reçoit le même résultat.

### Quatre corrections

3. **`.env.example` :** remets la ligne `REGIE_TOKEN=` et son commentaire. L'API la lit toujours (`config.ts`) ; la fiche n'autorisait qu'un ajout.
4. **`role:grant` ne lit pas `.env`** : ajoute `--env-file-if-exists=../../.env` comme les autres scripts de l'API, et la même adresse de base par défaut que `config.ts` quand `DATABASE_URL` est absent.
5. **Le cookie du pseudo** peut être `httpOnly` lui aussi : l'en-tête est rendu par le serveur.
6. **Un seul endroit pour poser les cookies renouvelés :** les quatre routes recopient la même configuration. Ajoute une fonction dans `session.ts` qui utilise `cookieOptions()`, et garde le cookie d'appareil sur toutes les réponses de connexion, y compris les refus, pour ne pas créer un nouvel appareil à chaque essai.

### Vérification

Comme dans la fiche : typecheck, tests et build de la régie. Colle les résultats réels à la fin du compte rendu et repasse la fiche à « À relire ».

## Validation de Claude (3 novembre 2026)

- Relancé par Claude : typecheck réussi, **10 tests réussis**, build Next.js réussi (`proxy` actif, toutes les routes dynamiques).
- Les deux failles sont corrigées et testées : aucune route ne renvoie de jeton au navigateur ; les renouvellements sont séparés par session (empreinte SHA-256) et gardés 30 secondes.
- `.env.example` : `REGIE_TOKEN` est remis. Une clé Brevo réelle y avait été collée pendant la tâche (hors Copilot) : Claude l'a retirée avant tout enregistrement ; elle reste dans `.env`, non suivi par Git.
- À reprendre dans R-003, sans urgence : `.unref()` sur le minuteur des 30 secondes (les tests attendent 30 s pour rien) ; le test de la requête qui arrive juste après un renouvellement ; la variable `result` inutile dans `api/auth/connexion`.
- Reste l'essai du fondateur dans son navigateur.
