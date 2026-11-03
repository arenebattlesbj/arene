# B-015 — Réactions et audience du grand direct

- **Statut :** À relire
- **Outil prévu :** Copilot
- **Dépendances :** `B-011-grands-directs.md` ; débloque la reprise de `F-032-direct-mobile-serveur.md`.
- **Fichiers autorisés :**
  - En lecture/écriture : `packages/contracts/src/schema.ts` et les artefacts générés par `pnpm --filter @arene/contracts generate`.
  - En lecture/écriture : `apps/api/src/battle/battles.gateway.ts` et `apps/api/src/battle/battles.service.ts`, uniquement pour les réactions prédéfinies et les événements d’audience.
  - En lecture/écriture : `apps/api/src/battle/battle.test.ts` et `apps/api/src/battle/battles.e2e.test.ts`, pour les tests directement concernés.
  - En lecture/écriture : tests ciblés de `packages/contracts/`.
  - En lecture seule : `docs/decisions.md` (D-010, D-012 et D-021), `packages/contracts/src/`, `apps/api/src/battle/` et `taches/F-032-direct-mobile-serveur.md`.
  - En lecture/écriture : cette fiche, uniquement pour son statut et son compte rendu.
  - Tout autre fichier est hors périmètre ; si une correction exige un autre fichier, arrêter et demander.

## Objectif

Fournir au direct mobile les contrats serveur manquants pour les réactions prédéfinies et l’événement éphémère d’audience déjà décrit dans le schéma partagé.

## Décision confirmée avant l’implémentation

Le fondateur confirme que `supportersA` et `supportersB` comptent les personnes distinctes ayant contribué à l’énergie par des actions hors vote, telles que le tambour ou un cadeau. Les votes et la seule présence ne sont jamais inclus. Les nombres doivent être calculés à partir des contributions confirmées par le serveur.

## Contenu attendu

1. Ajouter une commande Socket.IO de réaction prédéfinie, limitée aux valeurs déjà affichées par l’écran mobile. Le serveur dérive l’identité du jeton, vérifie que le spectateur a rejoint la bataille et valide la valeur reçue.
2. Diffuser une réaction éphémère sans identité personnelle ni `seq`. Une réaction n’est ni un vote, ni un message libre, ni un soutien d’énergie. En particulier, l’emoji tambour envoyé comme réaction ne déclenche pas l’action distincte `battle:drum`.
3. Implémenter l’émission de `AUDIENCE_COUNT` selon le contrat existant, ou modifier ce contrat seulement si la décision du fondateur le demande. Les nombres sont calculés par le serveur ; aucun nombre reçu du client n’est accepté.
4. Recalculer l’audience lors des changements de présence pertinents, y compris les déconnexions. Ne pas enregistrer ces événements éphémères dans le journal officiel.
5. Appliquer une limitation de débit côté serveur en réutilisant le mécanisme de protection déjà présent pour les actions spectateur. Les refus ne doivent pas devenir des réactions visibles.

## Critères d’acceptation

- Les réactions restent prédéfinies, sans chat libre ni identité du spectateur.
- Les événements de réaction et d’audience sont éphémères et ne consomment aucune séquence officielle.
- Les informations d’audience ne révèlent jamais le décompte des votes, le camp en tête ou un résultat.
- Une réaction ne modifie ni vote, score, énergie, cadeau ni résultat.
- Les tests couvrent les entrées invalides, l’absence d’authentification, la non-jointure à la bataille, la limitation de débit, les émissions d’audience, les déconnexions et les erreurs de transport.
- Aucun fournisseur vidéo, migration, dépendance ou changement aux règles de bataille n’est introduit.

## Garde-fous et vérification

- Respecter D-010, D-012 et D-021 ; D-021 reste proposée et ne doit pas être présentée comme une décision validée.
- Aucun appel à une API réelle, aucune construction Android, aucun test de production et aucune commande Git en écriture.
- Générer les contrats avec `pnpm --filter @arene/contracts generate`, puis lancer leurs tests et vérifications ciblés ainsi que les tests API concernés.
- Ne pas commencer l’implémentation avant réponse aux questions ci-dessus.

## Compte rendu

La gateway accepte `battle:reaction` uniquement pour un spectateur authentifié ayant rejoint la bataille, valide une réaction prédéfinie, applique la limite de 10 actions par seconde et diffuse un événement éphémère sans identité ni `seq`. La réaction tambour reste distincte de `battle:drum`.

`AUDIENCE_COUNT` est émis par le serveur avec le nombre de connexions dans la salle et le nombre de personnes distinctes ayant contribué à l’énergie hors vote. Le comptage de supporters vient des ensembles serveur de contributions tambour/cadeau. Les décomptes de vote ne sont ni lus ni diffusés. Les mises à jour suivent les jointures, départs, déconnexions, tambours, cadeaux et changements de statut LIVE ; les notifications concurrentes périmées sont écartées.

Fichiers modifiés : `packages/contracts/src/schema.ts`, ses fichiers TypeScript/Dart/C# générés, `packages/contracts/test/contracts.test.ts`, `apps/api/src/battle/battles.gateway.ts`, `apps/api/src/battle/battles.service.ts` et `apps/api/src/battle/battles.e2e.test.ts`.

Vérifications :
- `pnpm --filter @arene/contracts test` et `pnpm --filter @arene/contracts check` : 14 tests réussis, contrats générés à jour et TypeScript vérifié.
- `pnpm --filter @arene/api build` : réussi.
- `pnpm --filter @arene/api exec node --test dist/battle/battle.test.js` : 16 tests réussis.
- La tentative `pnpm --filter @arene/api test -- src/battle/battle.test.ts src/battle/battles.e2e.test.ts` a échoué avant l’exécution du test E2E : le runner Node charge `apps/api/src/app.module.ts` et ne parse pas ses décorateurs TypeScript. `DATABASE_URL_TEST` est aussi absent ; les scénarios PostgreSQL n’ont donc pas été exécutés.

La fiche F-032 peut reprendre avec les contrats désormais disponibles. Aucune API réelle, construction Android, modification des règles ou commande Git n’a été utilisée.
