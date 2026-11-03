# F-020 — Déconnexion réelle dans l’application mobile

- **Statut :** À relire
- **Outil :** Copilot
- **Dépendances :** F-017 (connexion API mobile)
- **Fichiers autorisés :**
  - En lecture/écriture : `apps/mobile/lib/features/settings/presentation/settings_pages.dart`, `apps/mobile/lib/features/auth/auth_session_provider.dart`.
  - En lecture seule : `apps/mobile/lib/core/network/arene_network_client.dart`, `apps/mobile/lib/app/`, `apps/mobile/lib/features/auth/`, `apps/mobile/test/`, `CLAUDE.md`, `docs/decisions.md` (D-028).
  - En lecture/écriture : `apps/mobile/test/`, uniquement pour ajouter ou ajuster les tests ciblant la déconnexion.
  - En lecture/écriture : cette fiche, uniquement pour son statut et son compte rendu.
  - Tout autre fichier est hors périmètre. Si une correction exige un autre fichier, arrêter et demander.

## Objectif

Faire en sorte que l’action « Se déconnecter » révoque la session par le client réseau déjà en place, efface l’état d’authentification local même si la révocation serveur échoue, puis conduit à l’écran de connexion sans laisser l’utilisateur dans un état incohérent.

## Critères d’acceptation

1. Le bouton de déconnexion appelle le contrôleur de session existant ; il ne se contente pas de naviguer vers `/connexion`.
2. Les jetons et l’état utilisateur conservés localement sont effacés conformément au mécanisme de session existant.
3. En cas d’échec réseau de révocation, l’erreur suit les conventions du projet, la session locale est néanmoins invalidée et l’interface ne prétend pas que la révocation serveur a réussi.
4. Les tests couvrent la déconnexion réussie et l’échec de révocation, sans requête vers une API réelle.
5. Aucun changement de règle métier, d’authentification OAuth, de configuration ni de dépendance.
6. Ne pas modifier les fichiers du fil/duels de F-019 ni les autres changements déjà présents dans le dépôt.

## Garde-fous

- Le serveur reste source de vérité pour la révocation de session ; ne pas présenter une déconnexion locale comme confirmation de révocation serveur.
- Ne pas afficher ni journaliser de jeton ou de secret.
- Pas de commande Git en écriture, pas d’appel réseau réel, pas de build Android ni de lancement d’émulateur.
- Exécuter uniquement les tests Flutter pertinents, toujours avec `flutter test --concurrency=1`.

## Vérification

- Examiner le contrôleur de session, le client réseau et le parcours de déconnexion avant modification.
- Ajouter ou mettre à jour des tests ciblés avec des dépendances simulées.
- Lancer le test Flutter ciblé avec `--concurrency=1` et l’analyse Dart/Flutter ciblée si elle est disponible sans build Android.

## Compte rendu

- Le bouton confirmé appelle maintenant `AuthSessionController.logout()`, puis revient à `/connexion`. Si la révocation serveur échoue, l’application indique explicitement que la session locale est effacée mais que le serveur n’a pas confirmé la déconnexion.
- Le contrôleur existant efface déjà les jetons lorsqu’une révocation configurée échoue ; son test confirme ce comportement. Aucun changement de contrat API ou de règle d’authentification.
- Fichiers modifiés : `apps/mobile/lib/features/settings/presentation/settings_pages.dart` ; ajout de `apps/mobile/test/features/settings/settings_logout_test.dart` ; cette fiche.
- Vérification exécutée depuis `apps/mobile` : `flutter test --concurrency=1 test/features/settings/settings_logout_test.dart test/features/auth/auth_session_provider_test.dart test/community_settings_test.dart` — 16 tests réussis. `flutter analyze lib/features/settings/presentation/settings_pages.dart test/features/settings/settings_logout_test.dart` — aucune anomalie.
- Flutter signale un avertissement préexistant sur l’implémentation macOS absente de `flutter_facebook_auth`; cela n’empêche pas les tests ni l’analyse.
- Aucun appel à une API réelle, build, émulateur ou paiement. Les changements préexistants du fil F-019 et les autres modifications du dépôt n’ont pas été touchés.
