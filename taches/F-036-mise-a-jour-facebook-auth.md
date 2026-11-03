# F-036 — Mettre à jour le plugin Facebook Flutter

- **Statut :** Bloquée — incompatibilité de dépendances
- **Fichiers autorisés :**
  - En lecture/écriture : `apps/mobile/pubspec.yaml`, uniquement la version de `flutter_facebook_auth`.
  - En lecture/écriture : `apps/mobile/pubspec.lock`, uniquement par `flutter pub get`.
  - En lecture/écriture : `apps/mobile/lib/features/auth/data/identity_sign_in_gateway.dart`, seulement si l’API du plugin 7.3.2 l’exige.
  - En lecture/écriture : `apps/mobile/test/features/auth/identity_sign_in_gateway_test.dart`, pour couvrir toute adaptation de l’intégration.
  - En lecture seule : les instructions du plugin 7.3.2 fournies avec la demande et les fichiers cités ci-dessus.
  - En lecture/écriture : cette fiche, uniquement pour son statut et son compte rendu.
  - Tout autre fichier est hors périmètre ; si le besoin dépasse cette liste, arrêter et demander.

## Contexte

L’analyse Flutter a signalé que `flutter_facebook_auth` référence une implémentation macOS par défaut (`facebook_auth_desktop`) absente ou non reconnue comme plugin. Le fondateur propose `flutter_facebook_auth: ^7.3.2`, dont la documentation annonce le support macOS et Windows et déclare cette dépendance desktop.

## Objectif

Mettre à jour le plugin Facebook mobile à `^7.3.2` et vérifier que sa résolution corrige l’avertissement Flutter, sans changer le parcours de connexion ni ajouter de configuration ou de secret.

## Travail attendu

1. Remplacer la contrainte existante par `flutter_facebook_auth: ^7.3.2`.
2. Mettre à jour le verrouillage avec `flutter pub get` ; ne pas ajouter manuellement la dépendance transitive desktop.
3. Adapter `identity_sign_in_gateway.dart` uniquement si la migration d’API l’exige, en conservant la gestion actuelle des annulations, erreurs et jetons.
4. Ajouter ou adapter des tests ciblés seulement si le comportement ou l’API du gateway change.
5. Si l’avertissement persiste après résolution et analyse, ne pas modifier le cache Pub, ajouter d’override ni toucher aux configurations natives : rapporter le résultat et demander une fiche complémentaire.

## Critères d’acceptation

- Le verrou résout `flutter_facebook_auth` en version 7.3.2 ou compatible avec la contrainte approuvée.
- `flutter pub get` et l’analyse ciblée n’émettent plus l’avertissement indiquant que `facebook_auth_desktop` est absent ou n’est pas un plugin.
- L’intégration Facebook conserve ses erreurs de configuration explicites et ne journalise aucun jeton.
- Aucun identifiant OAuth, jeton client, secret, configuration native ou autre dépendance directe n’est ajouté.
- Si la nouvelle version rend une configuration native nécessaire ou ne corrige pas l’avertissement, la fiche reste bloquée et le constat est documenté.

## Garde-fous et vérification

- Pas de commande Git en écriture, d’API réelle, de build Android/Gradle, d’émulateur ni de `flutter run`.
- Vérifier avec `cd apps/mobile && flutter pub get`, puis `cd apps/mobile && flutter analyze lib/features/auth/data/identity_sign_in_gateway.dart test/features/auth/identity_sign_in_gateway_test.dart`.
- Lancer les tests concernés avec `cd apps/mobile && flutter test --concurrency=1 test/features/auth/identity_sign_in_gateway_test.dart`.
- Ne pas toucher aux autres modifications présentes dans l’arbre de travail.

## Compte rendu

- `apps/mobile/pubspec.yaml` a été passé à `flutter_facebook_auth: ^7.3.2`, comme demandé. Aucun changement de l’API du gateway n’a été nécessaire à ce stade.
- `cd apps/mobile && flutter pub get` échoue : `flutter_facebook_auth >=7.3.1` requiert `facebook_auth_desktop ^2.3.0`, qui requiert `flutter_secure_storage ^10.3.1`. Le projet dépend de `flutter_secure_storage ^11.2.0` ; ces contraintes ne peuvent pas être résolues ensemble.
- `pubspec.lock` n’a pas pu être régénéré. L’analyse et le test ciblés n’ont donc pas été lancés sur la nouvelle version.
- La fiche complémentaire [F-037](F-037-compatibilite-stockage-securise-facebook.md) a été préparée avec l’accord du fondateur pour évaluer la compatibilité avec `flutter_secure_storage ^10.3.4`. F-036 reste bloquée en attendant ce travail.
