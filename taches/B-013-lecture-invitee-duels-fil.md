# B-013 — Lecture invitée du fil et des duels

- **Statut :** À relire
- **Outil prévu :** Copilot
- **Dépendances :** B-006 ; décision D-028.
- **Fichiers autorisés :**
  - `apps/api/src/auth/auth.guards.ts` et `apps/api/src/auth/auth.test.ts` : garde optionnelle pour les routes de lecture uniquement, avec tests d’authentification.
  - `apps/api/src/duels/duels.controller.ts`, `apps/api/src/duels/duels.service.ts`, `apps/api/src/duels/duels.repository.ts`, `apps/api/src/duels/duels.test.ts` : lecture invitée des pages et d’un duel, sans rendre les actions de vote ou de pronostic publiques.
  - `apps/api/src/feed/feed.controller.ts`, `apps/api/src/feed/feed.service.ts`, `apps/api/src/feed/feed.test.ts` : composition d’un fil public pour les invités.
  - `apps/api/src/posts/posts.service.ts`, `apps/api/src/posts/posts.repository.ts` : uniquement le support de lecture publique nécessaire au fil invité ; aucun changement aux publications, à leurs interactions ou à leur modération.
  - `apps/api/src/duels/duels.e2e.test.ts` et `apps/api/src/feed/feed.e2e.test.ts` : nouveaux tests HTTP/PostgreSQL invités et authentifiés.
  - `apps/api/src/app.module.test.ts` et `apps/api/openapi.json` : assertions/artefact OpenAPI si le statut d’authentification des routes de lecture change ; générer l’artefact avec la commande prévue, jamais l’éditer à la main.
  - N’ajouter ni migration ni dépendance. Aucun fichier mobile, régie, secret, configuration ou infrastructure.
- **À lire avant exécution :** `AGENTS.md` ; D-005, D-007, D-010, D-023, D-028 et D-034 dans `docs/decisions.md` ; `B-006-duels-et-fil.md` ; contrôleurs, services, repositories et tests cités ci-dessus ; garde `AuthGuard` et tests d’authentification.

## Contexte et décision du fondateur

D-028 dit explicitement que l’on peut regarder sans compte, mais les GET `/feed`, `/duels` et `/duels/:id` sont actuellement protégés par `AuthGuard`. Le fondateur a choisi de créer ce prérequis backend avant le branchement mobile F-019. La lecture invitée est publique et en lecture seule ; aucun vote, pronostic ou interaction ne devient anonyme.

## Objectif

Permettre à un visiteur non connecté de consulter les duels publics et le fil public sans compte, sans créer d’identité fictive et sans exposer de données personnalisées ou réservées aux abonnés. Le parcours authentifié doit conserver son comportement actuel.

## Contenu attendu

1. **Accès aux routes**
   - Autoriser sans jeton valide les seuls `GET /feed`, `GET /duels` et `GET /duels/:id`.
   - Garder `POST /duels/:id/votes`, `POST /duels/:id/pronostics`, les routes de régie et toutes les mutations protégés comme aujourd’hui.
   - Un jeton fourni mais invalide/expiré ne doit pas être silencieusement traité comme une visite anonyme : renvoyer l’erreur d’authentification normale.
   - Documenter dans OpenAPI l’absence d’authentification obligatoire pour les GET publics, sans exposer les mutations.

2. **Données publiques seulement**
   - En mode invité, exposer uniquement les duels et publications publiés et visibles publiquement, avec les médias approuvés et les filtres de modération existants.
   - Ne pas exposer les contenus à visibilité abonnés, les informations de vote personnel, les pronostics personnels, les reçus, ni les données de compte.
   - Une visite invitée ne révèle jamais la tendance ou le résultat d’un duel avant l’Heure du Verdict. Les champs personnalisés absents pour l’invité restent explicitement nuls ou sont omis conformément au contrat existant.
   - Les utilisateurs authentifiés gardent les filtres personnels déjà en place (abonnements, blocages, vote enregistré), sans régression.

3. **Séparation lecture / action**
   - Le vote reste réservé aux comptes vérifiés répondant aux règles D-007 et B-006 ; les pronostics ne deviennent pas anonymes.
   - Aucun nouvel identifiant visiteur persistant, cookie, table, migration, collecte de données ou dépendance.
   - Le fil invité reste paginé avec le curseur existant ; aucun changement de format du curseur n’est requis.

## Vérification

- `pnpm --filter @arene/api typecheck`
- Tests unitaires ciblés des gardes, services et composition du fil.
- Tests HTTP/PostgreSQL avec et sans jeton : pages et détail accessibles en invité ; contenu followers-only exclu ; contenu modéré non visible ; jeton invalide refusé ; vote et pronostic sans authentification refusés ; tendances et données personnelles non divulguées.
- Vérifier les scénarios authentifiés existants, notamment les filtres de blocage/abonnement et la tendance visible uniquement après le vote personnel.
- Si la base de test est nécessaire, utiliser uniquement l’instance de développement explicitement configurée pour les tests ; aucun appel à un service externe.
- Ne pas lancer plusieurs constructions/tests lourds simultanément. Ne pas modifier le client généré dans cette tâche sauf autorisation séparée.

## Compte rendu

- Les GET `/feed`, `/duels` et `/duels/:id` acceptent désormais une requête sans jeton. L’absence de jeton est anonyme uniquement sur ces lectures ; un jeton fourni invalide ou expiré reste refusé.
- Les routes de vote et de pronostic restent protégées par `AuthGuard`. La documentation OpenAPI retire l’authentification obligatoire des GET, conserve leurs réponses 401 pour jetons invalides, et décrit leur curseur.
- Les lectures anonymes n’utilisent aucune identité fictive : les filtres par abonnements et blocages sont désactivés pour les invités, le fil public n’expose que les publications publiques, publiées et non masquées. Les visites authentifiées gardent leurs filtres d’abonnements et blocages.
- Le passage d’un identifiant visiteur nul aux requêtes duels a révélé un paramètre SQL non typé dans le SELECT partagé ; les paramètres ont été réalignés, sans modifier la logique métier.
- Tests réussis : `pnpm --filter @arene/api typecheck` ; tests ciblés API (25 réussis) ; tests HTTP/PostgreSQL invités et authentifiés (3 réussis) ; tests HTTP/PostgreSQL publications/stories existants (3 réussis) ; `git diff --check`.
- OpenAPI régénéré dans `apps/api/openapi.json`. L’export a terminé avec code 0, mais a signalé Redis indisponible sur `127.0.0.1:6379` ; aucun Redis local n’était lancé. L’export statique et les tests OpenAPI ont néanmoins réussi.
- Aucune migration, dépendance, modification du client Dart généré ou modification mobile. Aucun vote réel, `flutter run` ni construction Android.
- F-019 reste en attente de relecture/validation de B-013 ; le choix autorisant Dio pour le curseur y est consigné.
