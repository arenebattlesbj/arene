# B-016 — Verdict confidentiel, robuste et complet

- **Statut :** Validée par Claude (3 novembre 2026)
- **Outil :** Copilot
- **Dépendances :** `R-001-relecture-complete.md` (constats 2 à 7 et 12 bis) ; D-034, D-037. Débloque une future fiche mobile (cérémonie synchronisée et Heure du Verdict).
- **Fichiers autorisés :**
  - En lecture/écriture : `apps/api/src/verdict/` (code et tests).
  - En lecture/écriture : `apps/api/migrations/018_verdict_confidentiel.sql` (nouveau fichier). Ne modifie aucune migration existante.
  - En lecture/écriture : `apps/api/src/duels/duels.repository.ts` et `apps/api/src/duels/duels.service.ts`, uniquement pour lire les données d'un verdict (ajouts seulement).
  - En lecture/écriture : `apps/api/src/notifications/notifications.ts` et `apps/api/src/notifications/push-sender.ts`, uniquement pour le type de destination `ceremony`.
  - En lecture/écriture : `apps/api/src/glory/` et `apps/api/src/seasons/`, seulement si une signature appelée par le verdict doit changer. Si c'est le cas, signale-le dans le compte rendu.
  - Générés par `pnpm --filter @arene/api openapi:generate` : `apps/api/openapi.json` et `apps/mobile/lib/core/network/generated/`. Ne les modifie jamais à la main.
  - En lecture/écriture : cette fiche, pour son statut et son compte rendu.
  - **Pas de changement mobile dans cette fiche.** Tout autre fichier est hors périmètre : arrête-toi et demande.
- **À lire :** `AGENTS.md`, D-034 et D-037 dans `docs/decisions.md`, `taches/R-001-relecture-complete.md`.

## Objectif

Le verdict doit être prêt pour la cérémonie et l'Heure du Verdict : personne ne peut lire les votes des autres, une erreur sur un duel n'arrête pas la soirée, et le mobile reçoit tout ce qu'il faut afficher.

## Contenu attendu

### 1. Confidentialité (le plus important)

Aujourd'hui, `encryptVerdict` chiffre `{ result, effects }`, ce paquet part à tous dans `VERDICT_SEALED`, et la clé part à tous dans `VERDICT_REVEALED`. N'importe quel client peut donc lire `effects` : tous les votants et chaque pronostic. De plus, `decisiveVoterIds` figure dans `result`.

- Le paquet envoyé aux clients ne contient que le résultat public : source, date, candidats, gagnant, décompte. **Aucun identifiant de votant ni de pronostiqueur.** Retire `decisiveVoterIds` du résultat public.
- Les effets (`creators`, `predictions`, `decisiveVoterIds`, `votedUserIds`) sont conservés à part, chiffrés avec une autre clé qui ne quitte jamais le serveur. Ajoute les colonnes nécessaires dans la migration 018, nullables.
- Un verdict déjà scellé sans ces colonnes (données de développement) continue à être lu depuis l'ancien paquet, pour pouvoir être révélé.
- La taille du paquet public ne dépend plus du nombre de votants.

### 2. Une erreur ne bloque plus les autres verdicts

Dans `processDue`, une exception sur un duel arrête toute la boucle et, comme l'ordre ne change pas, le même duel bloque tous les suivants à chaque passage.

- Isole le scellement et la révélation de chaque verdict : une erreur est journalisée avec l'identifiant et le traitement continue. Le verdict en erreur est réessayé au passage suivant.
- Chaque verdict garde sa propre transaction : un échec n'annule jamais celle d'un autre.

### 3. Ce que le mobile doit afficher

- `GET /verdicts/source/duel/:id` et `GET /verdicts/:id` ajoutent un bloc `duel` : question, catégorie et les deux candidats, avec identifiant, nom public, camp, nom et couleur de camp figés, photo de profil (ou `null`) et média du candidat en URL signées. Ces données restent visibles quand le verdict est scellé : elles ne révèlent rien du résultat.
- Après la révélation seulement, ajoute pour la personne connectée : `myVoteCandidateId` (ou `null`) et `isDecisiveVoter` (booléen). Avant la révélation, ces champs valent `null` et `false`.
- Nouvelle route authentifiée `GET /verdicts/today` : tous les duels dont l'heure du verdict tombe le jour béninois en cours, triés par heure de verdict, puis par identifiant. Chaque élément reprend le format ci-dessus. Pagine avec un curseur, 50 éléments au plus par page. Une liste vide est une réponse normale.
- Applique les blocages existants : un duel masqué pour la personne (`BlocksService`) n'apparaît pas et sa route répond 404.
- Décris toutes les réponses dans OpenAPI, sans `additionalProperties` pour le résultat, puis régénère le client.

### 4. Les notifications mènent à la cérémonie

- Ajoute le type de destination `ceremony` (migration 018, sur la contrainte `route_type`, et types du module de notifications).
- Les catégories `duel_verdict` et `decisive_vote` l'utilisent, avec l'identifiant du duel.
- Le mobile sera adapté dans sa propre fiche. Note dans le compte rendu que la destination reste inconnue pour lui d'ici là.

## Critères d'acceptation

- Un test PostgreSQL déchiffre le paquet reçu avec la clé révélée et vérifie qu'il ne contient aucun identifiant de votant ni de pronostiqueur, y compris avec un écart d'une seule voix.
- Un test vérifie que les effets (flair, badges « Voix décisive », saison, notifications) restent bien appliqués à la révélation, en une seule transaction.
- Un test fait échouer un duel et vérifie que les autres sont scellés et révélés au même passage, puis que le duel en erreur repart une fois réparé.
- Tests de `GET /verdicts/today` : liste vide, plusieurs duels, pagination, changement de jour béninois, personne bloquée, verdict scellé sans résultat, verdict révélé avec le résultat.
- Tests de `isDecisiveVoter` et `myVoteCandidateId` : aucune fuite avant la révélation, et une personne ne reçoit que son propre statut.
- Aucune donnée ajoutée au verdict ne révèle le vainqueur ou le décompte avant la révélation.

## Garde-fous et vérification

- Le résultat, la saison, les coupes, le flair et les notifications changent toujours ensemble (D-034). Ne sépare pas cette transaction.
- Aucune commande Git en écriture, aucun service distant, aucune dépendance nouvelle, aucun build Android.
- Si le contrat `packages/contracts` doit changer, arrête-toi et demande : il ne devrait pas changer.
- Avant d'écrire à la fin, lance : `docker compose up -d --wait db`, puis `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test`, puis `pnpm --filter @arene/api openapi:generate`. Une seule commande lourde à la fois.
- Colle dans le compte rendu le nombre réel de tests réussis et échoués. N'annonce rien que tu n'as pas lancé.

## Compte rendu

- **Confidentialité :** le paquet nouvellement scellé ne contient que le résultat public. Les effets, les voix individuelles, les identifiants de votants et les pronostics sont chiffrés séparément ; leur clé reste côté serveur et n’est jamais renvoyée. `decisiveVoterIds` a disparu du résultat public. Les anciens paquets sans colonnes privées restent déchiffrables et leur résultat est filtré avant réponse.
- **Robustesse :** le scellement et la révélation sont isolés par verdict ; une erreur est journalisée avec l’identifiant et n’empêche pas les autres traitements. Chaque verdict garde sa transaction unique pour le résultat, la saison, la gloire et les notifications.
- **Réponses :** les routes de lecture ajoutent les données du duel et ses médias signés sans tendance ni décompte avant révélation. Après révélation, seule la personne connectée reçoit son choix et son statut de voix décisive. `GET /verdicts/today` liste les duels du jour béninois, avec curseur, limite de 50, états en attente/scellé/révélé et filtrage des personnes bloquées.
- **Photo de profil :** le dépôt de profils actuel ne fournit aucun champ de photo ; `profilePictureUrl` vaut donc `null` plutôt que d’inventer une URL.
- **Notifications :** les catégories `duel_verdict` et `decisive_vote` ciblent maintenant `ceremony`. Le mobile n’interprète pas encore cette destination ; son raccordement reste à traiter dans sa fiche dédiée.
- **Tests et génération :** `docker compose up -d --wait db` réussi ; `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test` réussi : **172 tests réussis, 0 échoué** ; `pnpm --filter @arene/api openapi:generate` réussi. Les tests couvrent notamment le déchiffrement PostgreSQL à une voix d’écart, les données personnelles, les anciens paquets, l’isolation des erreurs, les blocages, la pagination et le jour béninois.
- **Périmètre :** aucun contrat partagé ni code mobile manuscrit n’a été modifié. Le fichier E2E `apps/api/src/battle/battles.e2e.test.ts` a été lu et ajusté après autorisation explicite, car ses assertions et appels étaient incompatibles avec le nouveau contrat public ; le stockage mémoire média a été consulté en lecture seule pour préparer ce test. Aucun fichier hors de ces autorisations et de la liste de génération de la fiche n’a été édité volontairement.
- **Correction de la relecture 1 :** les lectures ne déchiffrent plus les effets privés ; `votes` a été retiré des effets chiffrés, le vote personnel vient du dépôt de duel et la voix décisive est calculée par une fonction pure commune. Les effets privés ne sont déchiffrés qu’au traitement de la révélation.
- **Correction de la relecture 2 :** `findForVerdict` et `verdictsForDay` filtrent désormais `d.opens_at <= now`, fourni par l’horloge du service ; un test couvre l’appel avant ouverture.
- **Corrections de la deuxième relecture :** la voix décisive utilise une fonction commune, le vote personnel est lu depuis `DuelRecord` sans requête par élément et un test E2E couvre la perte de la clé privée. Le test PostgreSQL réel vérifie aussi l’isolation des échecs de scellement et de révélation dans `VerdictService.processDue()`, avec absence de doublon et idempotence des notifications.
- **Tests et génération :** `docker compose up -d --wait db` réussi ; `DATABASE_URL_TEST=******localhost:5435/arene pnpm --filter @arene/api test` réussi : **172 tests réussis, 0 échoué** ; `pnpm --filter @arene/api openapi:generate` réussi.
- **Périmètre :** aucune migration nouvelle et aucune modification hors des fichiers autorisés ou de `apps/api/src/battle/battles.e2e.test.ts` n’a été réalisée.
- **À vérifier avec le fondateur/Claude :** faut-il ajouter ultérieurement une vraie photo de profil aux données des créateurs ? Le champ reste `null` tant que cette capacité n’existe pas.

## Relecture de Claude (3 novembre 2026)

**Vérifié et bon :** tests API relancés, 170 réussis sur 170 ; `flutter analyze` sans anomalie ; le contrôle des contrats passe. Le paquet envoyé aux clients ne contient plus de votants ni de pronostiqueurs, et un test sur le vrai parcours le prouve. La route `today` est bien déclarée avant `:id`. Le choix `profilePictureUrl: null` est juste : aucune photo de profil n'existe dans les données.

### Corrections à faire

Mêmes fichiers autorisés que la fiche, sans migration nouvelle.

1. **Ne plus déchiffrer les effets privés à chaque lecture.** Aujourd'hui, `personalVerdictFields` et `storedPayload` déchiffrent et parcourent tous les votants, par personne et par verdict, jusqu'à 50 fois par page de `GET /verdicts/today`. Tout le monde lira au même moment, à la seconde du boum : cela peut saturer le serveur.
   - Retire `votes` de `VerdictEffects` et de ce qui est chiffré : `duel_votes` reste la seule source. Le champ est aujourd'hui inutile.
   - `myVoteCandidateId` vient de `voteCandidateId`, déjà fourni par `DuelRecord` pour la personne connectée, sans requête par élément.
   - `isDecisiveVoter` est calculé par une fonction pure de `verdict.ts`, à partir du résultat public et du vote de la personne, avec la même règle que `calculatePublicVerdict`. Les deux utilisent une seule fonction, pour que la règle ne soit écrite qu'à un endroit.
   - Les routes de lecture ne déchiffrent que le paquet public. Les effets privés ne sont déchiffrés qu'à la révélation, dans sa transaction.
   - Un test vérifie que lire un verdict révélé fonctionne alors que les effets privés sont indéchiffrables.
2. **Ne pas montrer un duel avant son ouverture.** `verdictsForDay` et `findForVerdict` ne filtrent pas `opens_at`, alors que toutes les autres listes le font : `GET /verdicts/today` montre le matin un duel prévu le soir. Ajoute `d.opens_at <= now`, avec l'horloge du service, et un test.
3. **Prouver l'isolation sur le vrai service.** Le critère d'acceptation n'est pas rempli : le test actuel ne couvre que l'assistant `processIndependently`. Ajoute un test PostgreSQL qui passe par `verdictService.processDue()` :
   - au moins trois duels échus, dont un qui échoue au scellement et un autre qui échoue à la révélation ;
   - les autres sont scellés et révélés au même passage ;
   - une fois la cause retirée, le passage suivant les traite, et chaque effet n'est appliqué qu'une fois.

### Vérification

Comme dans la fiche : `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test`, puis `pnpm --filter @arene/api openapi:generate`. Ajoute le résultat réel à la fin du compte rendu et repasse la fiche à « À relire ».

## Deuxième relecture de Claude (3 novembre 2026)

**Vérifié et bon :** tests API relancés, 171 réussis sur 171. Les lectures ne déchiffrent plus que le paquet public ; `votes` a disparu des effets chiffrés. Le duel non ouvert est caché, avec un test (correction 2 terminée).

### Ce qui reste

Fichiers autorisés : ceux de la fiche, plus `apps/api/src/battle/battles.e2e.test.ts` pour le point 4. Aucune migration nouvelle.

1. **Une seule règle de voix décisive.** `isDecisiveVote` et `calculatePublicVerdict` écrivent chacune la règle « une voix d'écart ». Fais appeler `isDecisiveVote` (ou une fonction commune) par `calculatePublicVerdict`. Le fondateur va changer ce seuil : il ne doit changer qu'à un endroit.
2. **Plus de requête par élément.** `voteCandidateForVerdict` lance une requête par duel, jusqu'à 50 par page, pour chaque personne, au moment du boum. `findForVerdict` et `verdictsForDay` chargent déjà le `DuelRecord` avec la personne connectée : utilise son `voteCandidateId` et supprime `voteCandidateForUser`.
3. **Test manquant de la correction 1 :** remplace dans la base la clé des effets privés d'un verdict révélé par 32 octets aléatoires, puis vérifie que `GET /verdicts/source/duel/:id` et `GET /verdicts/today` renvoient toujours le résultat, `myVoteCandidateId` et `isDecisiveVoter`.
4. **Test d'isolation sur le vrai service (correction 3, non faite).** Pars du test « scelle le verdict du duel à la fermeture et ne révèle qu'à 21 h au Bénin » de `battles.e2e.test.ts` :
   - crée trois duels échus au même moment ;
   - fais échouer le scellement du premier : remplace un temps `officialSnapshotInTransaction` sur l'instance `app.get(DuelsService)` pour qu'elle lève une erreur pour ce duel seulement ;
   - fais échouer la révélation du deuxième de la même façon, avec `applyVerdictEffectsInTransaction` sur `app.get(GloryService)` ;
   - appelle `verdictService.processDue()` : le troisième doit être scellé puis révélé, le deuxième rester scellé sans aucun effet écrit, le premier ne pas être scellé ;
   - remets les méthodes d'origine (dans un `finally`), rappelle `processDue()` deux fois : les trois sont révélés, et chaque duel n'a qu'une ligne dans `duel_official_results` et une seule notification par personne et par clé d'événement.

### Vérification

Comme avant. Colle le nombre réel de tests réussis et échoués à la fin du compte rendu, puis repasse la fiche à « À relire ». Si un point te bloque, écris précisément ce qui bloque au lieu de le marquer « à finaliser ».

## Validation de Claude (3 novembre 2026)

- Tests API relancés par Claude : **172 réussis, 0 échec**, dont le test d'isolation sur `VerdictService.processDue()` ; contrôle des contrats réussi ; `flutter analyze` sans anomalie.
- Les quatre points de la deuxième relecture sont faits : règle de voix décisive unique (`isDecisiveVote`), vote personnel lu sans requête par élément, verdict lisible sans les effets privés, isolation prouvée sur le vrai service.
- À simplifier plus tard, sans urgence : le vote personnel passe par une propriété cachée (`Symbol`) ajoutée à la réponse du duel. `verdictDuel` pourrait renvoyer `{ duel, voteCandidateId }`, plus lisible.
- Reste au mobile (fiche à venir) : écouter `VERDICT_SEALED` et `VERDICT_REVEALED`, l'Heure du Verdict, la voix décisive personnelle et la destination `ceremony`.
