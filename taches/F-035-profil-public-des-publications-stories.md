# F-035 — Afficher le profil public des publications et stories

- **Statut :** À relire
- **Fichiers autorisés :**
  - En lecture/écriture : les fichiers existants sous `apps/api/src/posts/`.
  - En lecture seule : `apps/api/src/profiles/profiles.repository.ts` pour repérer les champs publics déjà disponibles.
  - En lecture/écriture : `apps/api/openapi.json`, uniquement par la procédure de génération existante.
  - En lecture/écriture : les modèles, dépôts et écrans existants sous `apps/mobile/lib/features/posts/`.
  - En lecture/écriture : les fichiers générés du client API Dart sous `apps/mobile/lib/core/network/generated/`, uniquement par la procédure de génération existante.
  - En lecture seule : les configurations de génération `apps/api/package.json`, `apps/mobile/lib/core/network/generated/build.yaml`, `apps/mobile/lib/core/network/generated/pubspec.yaml` et le `package.json` racine.
  - En lecture/écriture : tests existants et nouveaux sous `apps/api/src/posts/`, `apps/mobile/test/features/posts/`, `apps/mobile/test/posts_test.dart` et `apps/mobile/test/feed_test.dart`.
  - En lecture/écriture : cette fiche, uniquement pour son statut et son compte rendu.
  - Tout autre fichier est hors périmètre ; si le besoin dépasse ces fichiers, arrêter et demander.

## Objectif

Afficher, sur les publications et stories, le nom public et l’avatar disponibles du propriétaire, ainsi qu’un indicateur `isMine` calculé par le serveur pour l’utilisateur authentifié.

## Travail attendu

1. Réutiliser les informations de profil public déjà disponibles côté serveur ; ne jamais exposer de champ privé.
2. Ajouter le nom public, l’avatar nullable et `isMine` aux réponses existantes des publications et stories. Le serveur calcule `isMine` depuis l’identité authentifiée ; aucun client ne le déduit localement.
3. Mettre à jour la spécification OpenAPI et régénérer le client Dart selon les procédures existantes.
4. Adapter le dépôt et les écrans mobiles pour afficher ces champs, y compris « Mon story » lorsque `isMine` est vrai.
5. Couvrir les réponses serveur et les états sans avatar par des tests API et mobiles.

## Critères d’acceptation

- Une publication et une story appartenant au membre authentifié sont marquées `isMine: true` ; celles des autres membres sont marquées `false`.
- Les noms et avatars rendus viennent uniquement des champs publics du profil serveur ; un avatar absent reste un état valide.
- Aucune migration, nouvelle route, nouvelle dépendance ou règle métier n’est ajoutée.
- Les tests prouvent la sérialisation des nouveaux champs et l’affichage du propriétaire, d’un autre membre et d’un avatar absent.

## Garde-fous et vérification

- Ne pas exposer d’e-mail, de numéro de téléphone ni d’autre information privée.
- Pas de commande Git en écriture, d’API réelle, de build Android, de `flutter run` ni d’émulateur.
- Lancer les tests API ciblés et les tests Flutter avec `--concurrency=1` ; analyser uniquement les fichiers modifiés.

## Compte rendu

- Le contrat des publications et stories expose désormais `ownerName`, `ownerAvatarUrl` et `isMine`, calculés côté serveur depuis l’identité authentifiée, sans révéler d’information privée.
- La requête SQL des publications/stories réutilise le pseudo public du propriétaire et renvoie `ownerAvatarUrl` sous forme nullable (`null` quand aucun avatar public n’est disponible).
- La génération OpenAPI et le client Dart ont été régénérés, puis les modèles mobiles de publications/stories ont été adaptés pour afficher le nom public et l’état `isMine` sans déduire d’identité côté client.
- Les tests API ciblés sur les publications/stories et les tests Flutter du dépôt/posts/stories ont été exécutés avec succès (`--concurrency=1` pour Flutter, et le fichier e2e posts/stories pour l’API).
- Aucune migration, routage additionnel ni règle métier n’a été ajoutée : le correctif reste limité au contrat public et à ses adaptateurs.
