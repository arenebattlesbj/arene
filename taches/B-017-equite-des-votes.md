# B-017 — Équité des votes et des pronostics

- **Statut :** Validée par Claude (3 novembre 2026)
- **Outil :** Copilot
- **Dépendances :** D-037 dans `docs/decisions.md` ; constats 13, 14 et 18 de `taches/R-001-relecture-complete.md`.
- **Fichiers autorisés :**
  - En lecture/écriture : `apps/api/src/duels/duels.service.ts`, `apps/api/src/duels/duels.repository.ts`, `apps/api/src/duels/duels.controller.ts` (documentation OpenAPI des refus seulement) et `apps/api/src/duels/duels.service.test.ts`.
  - Nouveau fichier : `apps/api/src/duels/duels.e2e.test.ts`, sur le modèle de `apps/api/src/feed/feed.e2e.test.ts`.
  - En lecture/écriture : `apps/api/src/battle/battles.controller.ts`, uniquement pour la route `GET /battles/:id/events`, et `apps/api/src/battle/battles.e2e.test.ts`.
  - Générés par `pnpm --filter @arene/api openapi:generate` : `apps/api/openapi.json` et `apps/mobile/lib/core/network/generated/`. Ne les modifie jamais à la main.
  - En lecture/écriture : cette fiche, pour son statut et son compte rendu.
  - Aucune migration. Tout autre fichier est hors périmètre : arrête-toi et demande.
- **À lire :** `AGENTS.md`, D-037 dans `docs/decisions.md`, `docs/regles-bataille.md` (les créateurs ne votent pas dans leur propre bataille).

## Objectif

Personne ne peut fausser un duel ni le flair : un créateur ne vote pas pour lui-même, et on ne peut pas pronostiquer après avoir vu la tendance.

## Contenu attendu

### 1. Un créateur ne vote ni ne pronostique sur son propre duel

- Dans `vote` et `pronostic` de `duels.service.ts`, refuse avec une erreur 403 et un message clair (« Tu ne peux pas voter sur ton propre duel. », « Tu ne peux pas pronostiquer sur ton propre duel. ») si la personne connectée est l'un des deux créateurs du duel.
- Le contrôle se fait avant toute écriture, et ne dépend d'aucune donnée envoyée par le client.

### 2. Le pronostic se ferme dès qu'on a voté

- Aujourd'hui, on peut voter, voir la tendance, puis pronostiquer le camp en tête jusqu'à la fermeture du vote.
- Dans `recordPronosticInTransaction`, verrouille d'abord la ligne du duel exactement comme `recordVoteInTransaction` (`for update`), puis refuse avec une erreur 409 (« Le pronostic se ferme dès que tu as voté sur ce duel. ») si une voix de cette personne existe déjà pour ce duel. Le verrou commun empêche qu'un vote et un pronostic envoyés en même temps passent tous les deux dans le mauvais ordre.
- Un pronostic déjà enregistré avant le vote reste valable. Voter après avoir pronostiqué reste permis.
- Renvoyer à nouveau le même pronostic après un vote : la réponse reste celle du pronostic déjà enregistré (idempotence actuelle conservée).

### 3. L'historique d'un direct respecte les blocages

- `GET /battles/:id/events` n'a aujourd'hui aucun contrôle, alors que `battle:join` refuse une personne bloquée par un créateur.
- Ajoute `@UseGuards(AuthGuard)` avec `@OptionalAuth()` : la lecture invitée reste possible. Si une personne connectée est bloquée (`isBlockedFromBattle`), réponds la même erreur 404 qu'une bataille inconnue.

## Critères d'acceptation

- Tests unitaires et PostgreSQL (`duels.e2e.test.ts`) :
  - le créateur A puis le créateur B ne peuvent ni voter ni pronostiquer sur leur duel, et rien n'est écrit en base ;
  - voter puis pronostiquer : refusé, aucun pronostic en base ;
  - pronostiquer puis voter : les deux sont acceptés ;
  - un spectateur ordinaire vote et pronostique comme avant.
- Test PostgreSQL de `GET /battles/:id/events` : invité accepté, personne connectée non bloquée acceptée, personne bloquée refusée en 404, bataille inconnue en 404.
- Les refus sont documentés dans OpenAPI (403 et 409 pour les duels), puis le client est régénéré.
- Tous les tests existants passent toujours.

## Garde-fous et vérification

- Aucune commande Git en écriture, aucun service distant, aucune dépendance nouvelle, aucun build Android, aucun code mobile écrit à la main.
- Lance, une commande lourde à la fois : `docker compose up -d --wait db`, puis `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test`, puis `pnpm --filter @arene/api openapi:generate`.
- Colle le nombre réel de tests réussis et échoués dans le compte rendu. Si un point te bloque, écris précisément ce qui bloque.

## Compte rendu

- Statut final : À relire.
- Relecture corrigée : les quatre refus des créateurs sont maintenant testés via `DuelsService`, ainsi que pronostic-puis-vote et le parcours d’un spectateur.
- Historique HTTP corrigé : les tests vérifient les réponses invité 200, compte non bloqué 200 et bataille inconnue 404 ; le blocage existant reste vérifié.
- OpenAPI corrigée : les 403 et 409 de vote et pronostic conservent désormais un corps `HttpError` avec `$ref` vers `#/components/schemas/HttpError`.
- Vérification : `docker compose up -d --wait db` réussi.
- Tests API PostgreSQL : 174 tests réussis, 0 échec, 0 ignoré.
- Vérification OpenAPI et client généré : `pnpm --filter @arene/api openapi:generate` réussie.

## Relecture de Claude (3 novembre 2026)

**Le code est bon :** refus du créateur avant toute écriture, verrou commun du vote et du pronostic, pronostic rejoué à l'identique accepté, lecture invitée de l'historique conservée et personne bloquée refusée en 404.

**Mais les critères d'acceptation ne sont pas remplis :** les tests ne couvrent qu'un cas sur huit. Tu l'as signalé, merci : ces tests font partie de la fiche, ils ne sont pas complémentaires.

### Ce qui reste

Mêmes fichiers autorisés.

1. **Tests manquants dans `duels.e2e.test.ts`,** en passant par `DuelsService` (`app.get(DuelsService)`), comme le test existant :
   - le créateur A, puis le créateur B, essaient de voter puis de pronostiquer : 4 refus `ForbiddenException` avec le bon message, et aucune ligne dans `duel_votes` ni `duel_pronostics` ;
   - pronostiquer puis voter : les deux sont acceptés et présents en base ;
   - un spectateur ordinaire vote et pronostique sur un autre duel sans rien de nouveau.
2. **Tests manquants pour `GET /battles/:id/events`** dans `battles.e2e.test.ts`, par HTTP : sans jeton, réponse 200 ; avec le jeton d'une personne non bloquée, réponse 200 ; identifiant de bataille inconnu, réponse 404. Le cas bloqué existe déjà.
3. **Ne pas perdre le format d'erreur dans OpenAPI.** Les réponses 403 de `POST /duels/{id}/votes` et `POST /duels/{id}/pronostics` avaient un corps `HttpError` ; elles n'ont plus qu'une description, et les nouvelles 409 n'en ont pas. Ajoute `schema: { $ref: "#/components/schemas/HttpError" }` à ces quatre décorateurs (comme `httpErrorResponse` dans `wallet.controller.ts`), puis régénère : le diff d'`openapi.json` ne doit plus montrer de suppression de `content`.

### Vérification

Comme dans la fiche. Colle le nombre réel de tests réussis et échoués à la fin du compte rendu et repasse la fiche à « À relire ».

## Validation de Claude (3 novembre 2026)

- Tests API relancés par Claude : **174 réussis, 0 échec**.
- Les refus des deux créateurs (vote et pronostic) sont testés sans aucune écriture en base ; pronostiquer puis voter reste permis ; l'historique d'un direct est testé pour l'invité, la personne non bloquée, la personne bloquée et la bataille inconnue.
- OpenAPI : les 403 et 409 des votes et pronostics gardent le corps `HttpError`.
- Reste au mobile : masquer le vote et le pronostic d'un créateur sur son propre duel, fermer le pronostic après le vote, afficher ces refus.
