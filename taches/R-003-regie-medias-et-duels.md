# R-003 — Régie : approuver les vidéos et photos, programmer les duels

- **Statut :** À faire
- **Outil :** Copilot
- **Dépendances :** R-002 validée (connexion à la régie). Constat 8 de `taches/R-001-relecture-complete.md`. Prépare B-029 (« Défier », D-039), qui ajoutera les duels proposés par les créateurs à la page des duels.
- **Fichiers autorisés :**
  - En lecture/écriture : `apps/api/src/media/` (contrôleur, service, dépôt et leurs tests), uniquement pour la file d'attente de modération.
  - En lecture/écriture : `apps/api/src/profiles/` (contrôleur, service, dépôt et leurs tests), uniquement pour la liste des créateurs vérifiés et de leurs médias approuvés.
  - En lecture/écriture : `apps/api/src/duels/` (contrôleur, service, dépôt et leurs tests), uniquement pour la liste des duels de la régie.
  - Générés par `pnpm --filter @arene/api openapi:generate` : `apps/api/openapi.json` et `apps/mobile/lib/core/network/generated/`. Ne les modifie jamais à la main.
  - En lecture/écriture : tout `apps/regie/src/`.
  - En lecture/écriture : cette fiche, pour son statut et son compte rendu.
  - Aucune migration, aucun changement de `packages/contracts`, aucune dépendance nouvelle. Tout autre fichier est hors périmètre : arrête-toi et demande.
- **À lire :** `AGENTS.md`, D-013, D-035, D-036 et D-039 dans `docs/decisions.md`, la page « La régie d'Arène » décrite dans `taches/R-001-relecture-complete.md` (constat 8).

## Objectif

Aujourd'hui, rien ne peut être publié : chaque vidéo et chaque photo attend une approbation humaine, mais la régie n'a ni la liste de ce qui attend, ni l'écran pour approuver, ni l'écran pour créer un duel. Le serveur sait déjà approuver un média (`POST /media/:id/moderation`) et créer un duel (`POST /duels`).

## Contenu attendu

### 1. Serveur : trois listes pour la régie (rôles `regie` ou `admin`, `@RegieAccess()`)

- **`GET /media/moderation-queue`** : les médias au statut `pending_moderation`, les plus anciens d'abord, paginés par curseur (20 par défaut, 50 au plus). Pour chacun : identifiant, type, durée, dimensions, date d'envoi, pseudo de l'auteur et s'il est créateur vérifié. L'aperçu reste lu à la demande par `GET /media/:id/moderation-preview`.
- **`GET /regie/createurs`** : les créateurs vérifiés (rôle `createur_verifie`, compte actif), recherche facultative par pseudo (`q`), paginés. Pour chacun : identifiant, pseudo, nom et couleur de camp.
- **`GET /regie/createurs/:id/medias`** : les médias approuvés (`ready`) de ce créateur, les plus récents d'abord, avec un aperçu signé (variante image, ou `360p` pour une vidéo), la durée et le type.
- **`GET /regie/duels`** : les duels du jour béninois et des 7 jours suivants, triés par heure d'ouverture. Pour chacun : question, catégorie, les deux créateurs avec leurs noms et couleurs de camp figés, ouverture, fermeture, heure du verdict, état (programmé, ouvert, fermé, terminé) et nombre de votants. **Jamais le nombre de voix par camp ni qui mène.**
- Décris chaque réponse dans OpenAPI avec un schéma précis, puis régénère le client.

### 2. Régie : deux pages

- **`/medias` — « Vidéos et photos à approuver » :**
  - la file d'attente, avec pour chaque élément l'auteur, le type, la durée, la date ;
  - un clic ouvre l'aperçu (lecteur vidéo ou image) ;
  - « Approuver » ; « Refuser » ouvre un champ de motif obligatoire (1 à 500 caractères) que le créateur recevra ;
  - après une décision, l'élément quitte la liste ; une erreur de l'API s'affiche en clair ;
  - liste vide : « Rien à approuver pour le moment. »
- **`/duels` — « Duels programmés » et « Nouveau duel » :**
  - en haut, les duels des 8 prochains jours (liste de `GET /regie/duels`) ;
  - le formulaire « Nouveau duel » : question (200 caractères au plus), catégorie (80 au plus), camp A puis camp B (recherche d'un créateur vérifié, puis choix d'une de ses vidéos ou photos approuvées, avec aperçu), jour, heure d'ouverture, heure de fermeture (20 h 55 au plus, proposée par défaut) ; l'heure du verdict s'affiche, 21 h, sans être modifiable ;
  - **toutes les heures sont celles du Bénin**, quel que soit le fuseau de l'ordinateur : la page l'écrit (« heure du Bénin ») et envoie des dates ISO avec `+01:00` ;
  - un même créateur ne peut pas être choisi deux fois ; le nom et la couleur de camp de chacun s'affichent, pour voir à l'avance si les deux couleurs se ressemblent ;
  - après « Publier le duel », le duel apparaît dans la liste ; un refus de l'API s'affiche en clair (créateur non vérifié, média non approuvé, horaire invalide).
- Ajoute « Médias » et « Duels » dans l'en-tête commun.
- Rappel de R-002 : aucune donnée de session dans le navigateur, toutes les requêtes passent par les routes `/api/*` de la régie avec `forwardAuthorized`.

### 3. Petites suites de R-002

- `.unref()` sur le minuteur des 30 secondes de `refreshOnce` (les tests de la régie attendent 30 s pour rien).
- Le test de la requête qui arrive 1 seconde après un renouvellement et reçoit le même résultat.
- La variable `result` inutile dans `api/auth/connexion/route.ts`.

## Critères d'acceptation

- Tests API PostgreSQL : chaque route refuse un compte sans rôle `regie` ou `admin` (403) et sans session (401) ; la file ne contient que des médias en attente, dans l'ordre, avec la pagination ; seuls les créateurs vérifiés et actifs sont listés ; seuls leurs médias approuvés ; la liste des duels ne contient aucun compte de voix par camp (vérifie les clés du JSON).
- Tests de la régie (`node --test`) : conversion de l'heure du Bénin en date ISO `+01:00`, refus d'une fermeture après 20 h 55, refus du même créateur dans les deux camps.
- `pnpm --filter @arene/regie typecheck`, `test` et `build` réussissent ; la suite API complète passe.
- Le compte rendu donne au fondateur les étapes pour essayer : approuver un média de test et publier un duel. Si le stockage des médias n'est pas configuré en local, dis-le clairement et explique ce qui ne s'affichera pas.

## Garde-fous et vérification

- Aucune commande Git en écriture, aucun service distant, aucun build Android, aucun code mobile écrit à la main.
- Une commande lourde à la fois : `docker compose up -d --wait db redis`, puis `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test`, puis `pnpm --filter @arene/api openapi:generate`, puis typecheck, test et build de la régie.
- N'écris jamais une adresse de base avec son mot de passe en clair dans un fichier : lis-la depuis la configuration existante.
- Colle les résultats réels dans le compte rendu. Si un point te bloque, écris précisément ce qui bloque.

## Compte rendu

À compléter à la fin de la tâche.
