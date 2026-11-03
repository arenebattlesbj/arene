# B-019 — Voter dès que son compte est vérifié

- **Statut :** À faire
- **Outil :** Copilot
- **Dépendances :** D-038 dans `docs/decisions.md`.
- **Fichiers autorisés :**
  - En lecture/écriture : `apps/api/src/duels/duels.ts`, `apps/api/src/duels/duels.service.ts`, `apps/api/src/duels/duels.test.ts`, `apps/api/src/duels/duels.e2e.test.ts`.
  - En lecture/écriture : `apps/api/src/battle/rules.ts`, `apps/api/src/battle/battle.ts`, `apps/api/src/battle/battle.test.ts`, `apps/api/src/battle/battles.e2e.test.ts`.
  - En lecture/écriture : `apps/api/src/duels/duels.controller.ts`, seulement si une description OpenAPI parle encore d'ancienneté ; puis régénération par `pnpm --filter @arene/api openapi:generate` (`apps/api/openapi.json` et `apps/mobile/lib/core/network/generated/`, jamais à la main).
  - En lecture/écriture : cette fiche, pour son statut et son compte rendu.
  - Aucune migration, aucun changement de `packages/contracts`. Tout autre fichier est hors périmètre : arrête-toi et demande.
- **À lire :** `AGENTS.md`, D-038 dans `docs/decisions.md`.

## Objectif

Aujourd'hui, un compte doit avoir 3 jours pour voter. Un ami qui arrive par un lien WhatsApp ne peut donc pas voter le jour même. Le fondateur a décidé (D-038) qu'on vote dès que le compte est vérifié.

## Contenu attendu

1. **Duels :** `isEligibleToVote` ne vérifie plus que `accountVerified`. Supprime `MIN_ACCOUNT_AGE_MS` de `duels.ts`. Le message de refus devient « Un compte vérifié est nécessaire pour voter. »
2. **Grands directs :** supprime le refus `ACCOUNT_TOO_RECENT` de `battle.ts` et la constante `MIN_ACCOUNT_AGE_MS` de `rules.ts`. Les autres refus restent : compte non vérifié, participant, fenêtre fermée, déjà voté, même téléphone, passages non regardés (`MISSED_PERFORMANCE`).
3. **Ne change pas :** le tirage du Jury du Peuple (il peut garder ses propres critères), le plafond de comptes par téléphone, les e-mails jetables refusés, l'unicité des votes en base. `accountCreatedAt` peut rester dans le jeton.

## Critères d'acceptation

- Tests unitaires et PostgreSQL :
  - un compte vérifié créé il y a une minute vote sur un duel, et dans une manche de grand direct après avoir regardé les deux passages ;
  - un compte non vérifié est toujours refusé, sur un duel comme dans un direct ;
  - les tests qui attendaient `ACCOUNT_TOO_RECENT` ou l'ancien message sont mis à jour, pas supprimés : ils vérifient désormais que le vote est accepté.
- `grep -rn "ACCOUNT_TOO_RECENT\|MIN_ACCOUNT_AGE" apps/api/src` ne renvoie plus rien.
- Tous les autres tests passent.

## Garde-fous et vérification

- Aucune commande Git en écriture, aucun service distant, aucune dépendance nouvelle, aucun build Android, aucun code mobile écrit à la main.
- Lance, une commande lourde à la fois : `docker compose up -d --wait db`, puis `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test`, puis `pnpm --filter @arene/api openapi:generate`.
- Colle le nombre réel de tests réussis et échoués dans le compte rendu. Tous les tests listés font partie de la fiche.

## Compte rendu

À compléter à la fin de la tâche.
