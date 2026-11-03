# B-018 — Découvrir le grand direct en cours

- **Statut :** À faire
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

À compléter à la fin de la tâche.
