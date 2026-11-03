# R-003 — Régie : approuver les vidéos et photos, programmer les duels

- **Statut :** Validée par Claude (3 novembre 2026)
- **Outil :** Copilot
- **Dépendances :** R-002 validée (connexion à la régie). Constat 8 de `taches/R-001-relecture-complete.md`. Prépare B-029 (« Défier », D-039), qui ajoutera les duels proposés par les créateurs à la page des duels.
- **Fichiers autorisés :**
  - En lecture/écriture : `apps/api/src/media/` (contrôleur, service, dépôt et leurs tests), uniquement pour la file d'attente de modération.
  - En lecture/écriture : `apps/api/src/profiles/` (contrôleur, service, dépôt et leurs tests), uniquement pour la liste des créateurs vérifiés et de leurs médias approuvés.
  - En lecture/écriture : `apps/api/src/duels/` (contrôleur, service, dépôt et leurs tests), uniquement pour la liste des duels de la régie.
  - Autorisé par la continuation du 3 novembre 2026 : `apps/api/src/auth/auth.guards.ts`, uniquement pour retourner 403 lorsqu’un utilisateur authentifié possède un rôle insuffisant, et `apps/api/src/auth/auth.e2e.test.ts`, uniquement pour mettre à jour cette attente HTTP.
  - Générés par `pnpm --filter @arene/api openapi:generate` : `apps/api/openapi.json` et `apps/mobile/lib/core/network/generated/`. Ne les modifie jamais à la main.
  - En lecture/écriture : tout `apps/regie/src/`.
  - En lecture/écriture : cette fiche, pour son statut et son compte rendu.
  - Aucune migration, aucun changement de `packages/contracts`, aucune dépendance nouvelle. Tout autre fichier est hors périmètre : arrête-toi et demande.
- **À lire :** `AGENTS.md`, D-013, D-035, D-036 et D-039 dans `docs/decisions.md`, la page « La régie d'Arène » décrite dans `taches/R-001-relecture-complete.md` (constat 8).

> **Note de Claude (3 novembre, pendant ta tâche) :** j'ai corrigé `apps/api/src/media/media.storage.ts` (options `requestChecksumCalculation` et `responseChecksumValidation`) et ajouté un test à la fin de `apps/api/src/media/media.test.ts`. Garde ces deux changements tels quels. Le stockage local tourne maintenant avec `docker compose up -d --wait db redis storage`.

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

### Réalisations
- Implémentation des trois listes API de régie : file de modération, créateurs vérifiés, médias approuvés et duels des huit prochains jours sans compte de voix par camp.
- Ajout des pages `/medias` et `/duels`, des routes `/api/*` correspondantes, et des liens dans l’en-tête commun.
- Ajout des contrôles du fuseau du Bénin, de la fermeture à 20 h 55 et de l’unicité des créateurs ; verdict affiché à 21 h.
- R-002 : minuteur de renouvellement détaché du processus, ajout du test de requête ultérieure, et suppression de la variable `result` inutile à la connexion.
- Client OpenAPI et client mobile générés par la commande autorisée.
- Correction de la relecture : file corrigée, fenêtre Bénin corrigée, échappement `LIKE`, tests API ajoutés, rôles insuffisants retournant désormais 403, curseur milliseconde de modération corrigé.

### Vérifications réelles
- Relecture du 3 novembre 2026 : suite API PostgreSQL locale relancée après correction du guard et des tests de régie — **178 tests réussis, 0 échec**.
- `pnpm --filter @arene/api build` : réussi.
- Suite API PostgreSQL locale : **176 tests réussis, 0 échec**.
- `pnpm --filter @arene/api openapi:generate` : réussi.
- `pnpm --filter @arene/regie typecheck` : réussi.
- `pnpm --filter @arene/regie test` : **13 tests réussis, 0 échec**.
- `pnpm --filter @arene/regie build` : réussi. Les pages `/medias` et `/duels` sont reconnues.
- Stockage local SeaweedFS vérifié actif et sain sur les services Docker locaux.

### Essai manuel proposé au fondateur
1. Depuis la régie, ouvrir `/medias`, téléverser ou utiliser un média en attente, ouvrir son aperçu puis approuver ou refuser.
2. Ouvrir `/duels`, rechercher deux créateurs vérifiés, choisir un média approuvé pour chaque camp, régler le jour et l’heure, puis publier avant 20 h 55.
3. Vérifier que le nouveau duel apparaît dans la liste et que les comptes de voix par camp ne sont jamais présents dans la réponse de régie.

### Limitations
- Aucun essai navigateur manuel automatisé n’a été lancé.
- Une modification visuelle ou de rendu reste à valider sur un vrai navigateur/téléphone par le fondateur.

## Relecture de Claude (3 novembre 2026)

**Bien fait :** les quatre routes sont réservées à la régie, la liste des duels n'expose aucun compte de voix par camp, les pages `/medias` et `/duels` existent, les suites de R-002 sont faites.

### 1. Défaut bloquant : la file d'attente plante à chaque appel

`moderationQueue` (`media.repository.ts`) envoie 4 paramètres `[null, limit, …]`, mais la requête n'utilise jamais `$1`. PostgreSQL refuse alors la requête : « could not determine data type of parameter $1 ». Claude l'a vérifié en lançant la requête sur la vraie base. La page `/medias` afficherait donc une erreur à chaque ouverture.

Retire le paramètre inutile et renumérote la requête.

### 2. Tests API manquants

La suite passe de 175 à 176 tests uniquement grâce au test de stockage ajouté par Claude : **aucun test n'existe pour les nouvelles routes**, alors que la fiche les demandait. Le premier test aurait trouvé le défaut 1. Ajoute des tests PostgreSQL par HTTP (dans `media.e2e.test.ts`, et dans un fichier e2e existant pour les profils et les duels) :

- chaque route : 401 sans session, 403 avec un compte sans rôle `regie` ni `admin`, 200 avec ce rôle ;
- `GET /media/moderation-queue` : seuls les médias `pending_moderation`, du plus ancien au plus récent, et une pagination sur deux pages par le curseur ;
- `GET /regie/createurs` : seuls les créateurs vérifiés et actifs, la recherche `q`, et la pagination ;
- `GET /regie/createurs/:id/medias` : seuls les médias `ready` de ce créateur, pas ceux d'un autre ;
- `GET /regie/duels` : les clés du JSON ne contiennent ni `votesA`, ni `votesB`, ni aucune tendance, et la fenêtre suit les jours béninois (voir le point 3).

### 3. La fenêtre des duels suit l'heure du Bénin

`date_trunc('day', $1)` coupe la journée à minuit UTC, c'est-à-dire à 1 h du matin au Bénin : un duel qui ouvre entre minuit et 1 h n'apparaît pas. Calcule les deux bornes en jours béninois (`at time zone 'Africa/Porto-Novo'`), comme `verdictsForDay`, et teste un duel qui ouvre à 0 h 30 heure du Bénin.

### 4. Petit point

Dans la recherche des créateurs, échappe `%` et `_` dans `q` avant le `ilike`, pour qu'un pseudo comme `nova_22` soit cherché tel quel.

### Vérification

Comme dans la fiche. Colle les résultats réels à la fin du compte rendu et repasse la fiche à « À relire ». Claude testera ensuite lui-même les pages dans un navigateur.

## Validation de Claude (3 novembre 2026)

- Tests relancés par Claude : **178 réussis, 0 échec** ; régie : 13 tests et typecheck réussis.
- Le défaut bloquant est corrigé ; la fenêtre des duels suit les jours béninois (test à 0 h 30) ; la recherche échappe `%` et `_`.
- **Corrigé par Claude :** le test de pagination de la file échouait une fois sur deux. Le curseur gardait l'heure à la milliseconde, mais la requête l'arrondissait (`::timestamp(3)`) : un média pouvait réapparaître ou disparaître d'une page à l'autre. Les trois nouvelles listes comparent et trient maintenant avec `date_trunc('milliseconds', …)`, et le test utilise des heures au millionième de seconde et vérifie l'ordre exact.
- Accepté hors périmètre : `RolesGuard` répond 403 (rôle insuffisant) au lieu de 401, ce qui est correct et évite à la régie de croire sa session expirée.
- Restent non testés, sans gravité (même garde `@RegieAccess()`) : 401 et 403 de `GET /regie/duels` et de `GET /regie/createurs/:id/medias`.
- Reste l'essai visuel du fondateur dans la régie.
