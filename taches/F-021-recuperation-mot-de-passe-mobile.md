# F-021 — Récupération du mot de passe sur mobile

- **Statut :** À relire
- **Outil :** Copilot
- **Dépendances :** F-017 (connexion API mobile)
- **Fichiers autorisés :**
  - En lecture/écriture : `apps/mobile/lib/features/auth/`.
  - En lecture/écriture : `apps/mobile/lib/app/router.dart`, uniquement pour ajouter la route de récupération.
  - En lecture seule : `apps/mobile/lib/core/network/`, y compris le client API généré ; ne pas modifier ni régénérer le client.
  - En lecture/écriture : `apps/mobile/test/features/auth/`, uniquement pour les tests du parcours de récupération.
  - En lecture/écriture : cette fiche, uniquement pour son statut et son compte rendu.
  - Tout autre fichier est hors périmètre. Si une correction exige un autre fichier, arrêter et demander.

## Objectif

Brancher depuis « Mot de passe oublié ? » le parcours mobile complet de récupération prévu par l’API existante : demander un code par e-mail, puis choisir un nouveau mot de passe avec ce code.

## Critères d’acceptation

1. Le lien de connexion ouvre un écran de récupération au lieu d’afficher un message « bientôt disponible ».
2. L’écran valide l’adresse e-mail, demande un code via l’endpoint existant, puis permet de soumettre adresse, code et nouveau mot de passe via l’endpoint de réinitialisation existant.
3. La réponse de demande reste neutre et ne révèle pas si l’adresse correspond à un compte ; ne jamais afficher ni journaliser le code reçu.
4. Les erreurs et états de chargement sont explicites ; aucun écran ne présente une réussite serveur en cas d’échec.
5. Après réinitialisation réussie, l’utilisateur peut revenir à la connexion avec un message de confirmation ; aucun jeton de session n’est créé.
6. Des tests sans API réelle couvrent les deux requêtes, les payloads, les erreurs et les actions essentielles de l’écran.
7. Ne modifier aucun fichier du fil/duels de F-019, de la déconnexion F-020, de l’API, des contrats ou de la configuration ; aucune dépendance nouvelle.

## Garde-fous

- Suivre les DTO et endpoints du client existant et le comportement serveur d’énumération neutre.
- Le code de réinitialisation est un secret à usage unique : ne pas le préremplir, le journaliser, ni le transmettre ailleurs que dans la requête prévue.
- Pas d’appel à une API réelle, de build Android, de `flutter run` ni de lancement d’émulateur.
- Toute commande Flutter test utilise `flutter test --concurrency=1`.

## Vérification

- Vérifier le contrat des routes existantes, les conventions des formulaires d’authentification et les erreurs réseau.
- Ajouter des tests de gateway via adaptateur HTTP simulé et des tests widget du parcours.
- Lancer les tests auth ciblés avec `--concurrency=1` et `flutter analyze` ciblée ; ne pas lancer de suite sans limite.

## Compte rendu

- Depuis la connexion, « Mot de passe oublié ? » ouvre maintenant un écran dédié. L’adresse est validée avant demande ; l’interface garde un message neutre qui ne révèle pas l’existence du compte. Après demande acceptée, l’utilisateur saisit le code reçu, choisit un mot de passe d’au moins 8 caractères et peut renvoyer le code ou corriger son adresse. Après réponse HTTP réussie, un message de confirmation permet de revenir à la connexion. Aucun jeton ni session n’est créé.
- Les deux opérations passent par les routes et DTO OpenAPI existants, sans modification ni régénération du client. Les erreurs Dio sont converties en `ApiFailure` et affichées ; les codes et mots de passe ne sont ni journalisés ni affichés dans les retours.
- Fichiers modifiés : `apps/mobile/lib/features/auth/data/password_recovery_gateway.dart` ; `apps/mobile/lib/features/auth/auth_session_provider.dart` ; `apps/mobile/lib/features/auth/presentation/login_screen.dart` ; ajout de `apps/mobile/lib/features/auth/presentation/password_recovery_screen.dart` ; `apps/mobile/lib/app/router.dart` ; ajout des tests `apps/mobile/test/features/auth/password_recovery_gateway_test.dart` et `apps/mobile/test/features/auth/password_recovery_screen_test.dart`, plus leur golden `apps/mobile/test/features/auth/goldens/password-recovery.png` ; cette fiche.
- Vérifications : `flutter test --concurrency=1 test/features/auth/ test/auth_test.dart` — 26 tests réussis ; `flutter analyze lib/features/auth lib/app/router.dart test/features/auth` — aucune anomalie ; golden généré et vérifié par le test ciblé.
- Flutter affiche l’avertissement préexistant : `flutter_facebook_auth` référence une implémentation macOS absente. Il ne bloque pas ces tests.
- Aucun appel à une API réelle, aucune construction Android, aucun émulateur ni dépendance ajoutée. Pas de maquette séparée fournie pour cet écran : comparaison à une référence visuelle non évaluée. La livraison attend la relecture de Claude et la validation du fondateur.
