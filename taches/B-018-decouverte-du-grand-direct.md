# B-018 — Découvrir le grand direct en cours

- **Statut :** Validée par Claude (3 novembre 2026)
- **Outil :** Copilot
- **Dépendances :** constat 9 de `taches/R-001-relecture-complete.md` ; diagnostic `taches/V-003-parcours-direct-accueil.md` (remplacé par cette fiche pour la partie serveur). Débloque la future fiche mobile de l'accueil.
- **Fichiers autorisés :**
  - En lecture/écriture : `apps/api/src/battle/battles.controller.ts`, `apps/api/src/battle/battles.service.ts`, `apps/api/src/battle/battle.repository.ts`, uniquement pour la nouvelle route.
  - En lecture/écriture : `apps/api/src/battle/battles.e2e.test.ts`.
  - Générés par `pnpm --filter @arene/api openapi:generate` : `apps/api/openapi.json` et `apps/mobile/lib/core/network/generated/`. Ne les modifie jamais à la main.
  - En lecture/écriture : cette fiche, pour son statut et son compte rendu.
  - Aucune migration, aucun changement de `packages/contracts`. Tout autre fichier est hors périmètre : arrête-toi et demande.
- **À lire :** `AGENTS.md`, la section « Contexte et décision validée » de `taches/V-003-parcours-direct-accueil.md`.

## Objectif

L'accueil doit savoir, par le serveur seul, si un grand direct est en cours, et lequel ouvrir. Aujourd'hui, aucune route publique ne le dit : `GET /battles` est réservée à la régie.

## Contenu attendu

### Nouvelle route `GET /battles/live`

- Lecture invitée possible : `@UseGuards(AuthGuard)` avec `@OptionalAuth()`, comme `GET /battles/:id/events`.
- Renvoie les batailles au statut `LIVE`, les plus récentes d'abord, 10 au plus. Une liste vide est une réponse normale (« Aucun grand direct en cours »).
- Pour chaque bataille :
  - `id`, `status` (`LIVE`) et la date de début si elle est disponible ;
  - l'identité figée des deux camps, lue dans l'événement officiel `BATTLE_CONFIGURED` déjà enregistré dans `battle_events` : nom public, nom de camp, couleur de camp pour A et pour B ;
  - `specialEvent`.
- **Rien d'autre :** ni voix, ni points, ni énergie, ni camp en tête, ni jurés.
- Une bataille sans événement `BATTLE_CONFIGURED` n'est pas renvoyée (configuration incomplète), sans faire échouer la réponse.
- Si la personne est connectée, écarte les batailles dont un créateur l'a bloquée ou qu'elle a bloqué (`isBlockedFromBattle` ou une seule requête équivalente, pas une requête par bataille si tu peux l'éviter).
- Déclare la route **avant** `:id` dans le contrôleur, pour que `live` ne soit pas pris pour un identifiant.
- Décris la réponse dans OpenAPI avec un schéma précis (pas de `additionalProperties`), puis régénère le client.

## Critères d'acceptation

Tests PostgreSQL dans `battles.e2e.test.ts`, par HTTP :

- aucune bataille en cours : liste vide, réponse 200 ;
- une bataille `LIVE` : présente, avec les noms et couleurs figés, sans aucun champ de voix, de points ni d'énergie dans le JSON ;
- une bataille en `PREPARATION`, `ENDED` ou `INTERRUPTED` : absente ;
- invité : voit la bataille ; personne bloquée par un créateur : ne la voit pas ; personne non bloquée : la voit ;
- après un changement de nom de camp dans le profil d'un créateur, la route renvoie toujours l'identité figée au début du direct ;
- `GET /battles` reste réservée à la régie.

## Garde-fous et vérification

- Aucune commande Git en écriture, aucun service distant, aucune dépendance nouvelle, aucun build Android, aucun code mobile écrit à la main.
- Lance, une commande lourde à la fois : `docker compose up -d --wait db`, puis `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test`, puis `pnpm --filter @arene/api openapi:generate`.
- Colle le nombre réel de tests réussis et échoués dans le compte rendu. Tous les tests de la liste ci-dessus font partie de la fiche. Si un point te bloque, écris précisément ce qui bloque.

## Compte rendu

- **Statut final :** À relire.
- **Réalisé :** ajout de `GET /battles/live` avec lecture invité ou optionnellement authentifiée, identité publique minimale, identité figée depuis `BATTLE_CONFIGURED`, filtre `LIVE`, limite de 10, et exclusion des directs pour les relations de blocage dans les deux sens.
- **Configuration incomplète :** les batailles `LIVE` sans événement `BATTLE_CONFIGURED` sont exclues, sans faire échouer la réponse.
- **Contrats générés :** OpenAPI et le client Dart ont été régénérés avec les modèles publics de découverte.
- **Tests ajoutés :** HTTP invité, direct actif, états inactifs, configuration absente, absence de données sensibles, identité figée après modification du profil, utilisateur autorisé, blocage par un créateur et blocage par le spectateur.
- **Vérifications :**
  - `docker compose up -d --wait db` : base locale saine.
  - `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test` : 175 tests réussis, 0 échec.
  - `pnpm --filter @arene/api openapi:generate` : terminé avec succès.
- **Preuve manuelle du filtre de statut :** la condition `b.status = 'LIVE'` a été retirée temporairement puis la suite API relancée. Le test HTTP « publie uniquement les grands directs actifs configurés et applique les blocages » a échoué en l’absence du filtre, car une bataille préparée/configurée était retournée. La condition a ensuite été remise, puis la suite a validé les 175 tests.
- **Schéma OpenAPI :** `startedAt` est déclaré obligatoire avec une valeur nullable grâce à `@ApiProperty({ type: String, format: "date-time", nullable: true })` ; les contrats ont été régénérés.
- **Blocage restant :** aucun.
- **Étape MVP proposée :** déclencher la prochaine tâche mobile sur l’accueil avec l’implémentation de la découverte via cette route ; aucun élément de `docs/mvp-v1-etapes.txt` n’est coché par cette tâche.

## Relecture de Claude (3 novembre 2026)

**Le code est bon :** une seule requête, identité lue dans `BATTLE_CONFIGURED`, blocages dans les deux sens, aucun champ de voix, de points ni d'énergie, `GET /battles` toujours réservée à la régie, identité figée testée après un changement de profil.

### Ce qui reste

Mêmes fichiers autorisés.

1. **Le filtre sur le statut n'est pas prouvé.** `BATTLE_CONFIGURED` n'est écrit qu'à `openPreparation`. Les batailles « ENDED » et « INTERRUPTED » du test n'ont jamais été préparées : elles sont écartées parce qu'elles n'ont pas de configuration, pas à cause de leur statut. Si l'on retirait `where b.status = 'LIVE'`, le test passerait encore. Corrige le test :
   - une bataille préparée mais pas lancée (`openPreparation` seulement) : statut `PREPARATION`, absente ;
   - une bataille préparée, lancée puis terminée par le service (`end`) : absente ;
   - une bataille préparée et lancée, puis passée à `INTERRUPTED` en base : absente ;
   - garde la bataille `LIVE` sans configuration, absente elle aussi.
   Vérifie à la main, une fois, que le test échoue si tu retires la condition sur le statut, puis remets-la. Note-le dans le compte rendu.
2. **`startedAt` est toujours présent** (une date ou `null`) : déclare-le avec `@ApiProperty({ type: String, format: "date-time", nullable: true })` au lieu de `@ApiPropertyOptional`, puis régénère.

### Vérification

Comme dans la fiche. Colle le nombre réel de tests réussis et échoués à la fin du compte rendu et repasse la fiche à « À relire ».

## Validation de Claude (3 novembre 2026)

- Tests API relancés par Claude : **175 réussis, 0 échec** ; `flutter analyze` sans anomalie.
- Le filtre sur le statut est prouvé par de vraies batailles préparées puis en préparation, terminées ou interrompues ; Copilot a vérifié que le test échoue sans la condition `LIVE`.
- `startedAt` est requis et peut valoir `null` dans OpenAPI.
- Reste au mobile (F-045) : afficher « Rejoindre le direct » à partir de cette route, « Aucun grand direct en cours » pour une liste vide, une erreur distincte, et l'écran « direct terminé ».
