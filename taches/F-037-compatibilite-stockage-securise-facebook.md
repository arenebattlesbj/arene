# F-037 — Vérifier la compatibilité du stockage sécurisé avec Facebook Auth

- **Statut :** À faire
- **Fichiers autorisés :**
  - En lecture/écriture : `apps/mobile/pubspec.yaml`, uniquement les contraintes de `flutter_secure_storage` et `flutter_facebook_auth`.
  - En lecture/écriture : `apps/mobile/pubspec.lock`, uniquement par `flutter pub get`.
  - En lecture/écriture : `apps/mobile/lib/core/network/token_store.dart` et `device_key_store.dart`, uniquement si l’API de `flutter_secure_storage` a changé.
  - En lecture/écriture : tests existants sous `apps/mobile/test/core/network/` et `apps/mobile/test/features/auth/`, seulement pour couvrir la compatibilité, la persistance des jetons et de la clé d’appareil.
  - En lecture seule : les autres fichiers d’authentification et les instructions de `flutter_secure_storage` 10.x nécessaires à l’évaluation.
  - En lecture/écriture : cette fiche, uniquement pour son statut et son compte rendu.
  - Tout autre fichier est hors périmètre ; si le besoin dépasse ces fichiers, arrêter et demander.

## Contexte

F-036 demande `flutter_facebook_auth: ^7.3.2`, mais la résolution Pub échoue : cette version dépend de `facebook_auth_desktop ^2.3.0`, qui requiert `flutter_secure_storage ^10.3.1`. Arène utilise actuellement `flutter_secure_storage ^11.2.0`. Le fondateur autorise la préparation de cette fiche pour étudier une rétrogradation vers `^10.3.4` et en vérifier l’impact.

## Objectif

Évaluer et, si la compatibilité est confirmée, utiliser une version 10.x de `flutter_secure_storage` afin de résoudre les dépendances avec Facebook Auth 7.3.2 sans altérer la sécurité ni la persistance des jetons et de la clé d’appareil.

## Travail attendu

1. Vérifier les contraintes et les éventuels changements d’API ou de comportement entre la version 11.x actuelle et `^10.3.4`, notamment la lecture, l’écriture et la suppression des valeurs sécurisées sur Android.
2. Conserver `flutter_facebook_auth: ^7.3.2` et, si l’évaluation ne révèle pas de blocage, passer uniquement `flutter_secure_storage` à `^10.3.4`.
3. Régénérer le verrouillage avec `flutter pub get` ; ne pas éditer manuellement les dépendances transitives.
4. Adapter uniquement les abstractions de stockage et les tests autorisés si la compatibilité l’exige. Vérifier que les jetons et la clé d’appareil sont lus, persistés, restaurés et effacés sans changement de comportement.
5. Si la rétrogradation nécessite des modifications natives, une migration de données, ou une baisse de sécurité, arrêter et documenter le blocage dans le compte rendu au lieu d’élargir le périmètre.
6. Après résolution, vérifier si l’avertissement Flutter concernant `facebook_auth_desktop` a disparu avec l’analyse ciblée.

## Critères d’acceptation

- Pub résout conjointement `flutter_facebook_auth ^7.3.2` et `flutter_secure_storage ^10.3.4`.
- Les tests prouvent la persistance/restauration de la clé d’appareil et la lecture, sauvegarde et suppression des jetons.
- Le code d’authentification ne journalise pas et n’expose aucun jeton.
- L’analyse et les tests ciblés réussissent ; l’avertissement d’implémentation desktop est soit absent, soit précisément rapporté.
- Aucune configuration native, dépendance directe supplémentaire, clé ou donnée secrète n’est ajoutée.

## Garde-fous et vérification

- Pas de commande Git en écriture, d’API réelle, de build Android/Gradle, d’émulateur ni de `flutter run`.
- Vérifier avec `cd apps/mobile && flutter pub get`, puis analyser les sources de stockage et d’authentification modifiées.
- Lancer les tests concernés avec `cd apps/mobile && flutter test --concurrency=1 test/core/network test/features/auth`.
- Ne pas toucher aux autres modifications présentes dans l’arbre de travail.

## Compte rendu

À compléter lors de l’implémentation.
