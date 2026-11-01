# B-002 — Contrat d’API : OpenAPI et client Dart

- **Statut :** À relire
- **Outil prévu :** Copilot
- **Dépendance :** B-001, B-001b et B-001c
- **Fichiers à autoriser avant exécution :**
  - `apps/api/src/` : description OpenAPI des routes existantes et configuration de son exposition ;
  - `apps/api/package.json` et le fichier de verrouillage pnpm, uniquement si les dépendances nécessaires sont approuvées par le fondateur ;
  - `apps/mobile/lib/core/network/` : client HTTP, gestion des jetons, erreurs et code Dart généré ;
  - `apps/mobile/test/` et les tests API concernés ;
  - le script de génération OpenAPI/client et sa configuration, dans un emplacement à confirmer par Claude ;
  - une spécification OpenAPI générée, à un emplacement à confirmer par Claude.
- **À lire :** `AGENTS.md` ; `docs/backend/plan.md` (sections 1, 2, 5 et 6) ; D-028 et D-034 dans `docs/decisions.md` ; `apps/api/src/auth/` et `apps/api/src/battle/` ; `apps/mobile/lib/`.

## Objectif

Poser le contrat entre l’API NestJS et l’application Flutter avant le branchement des fonctionnalités. Les routes REST sont décrites en OpenAPI, et le client Dart est généré à partir de cette description pour éviter les écarts entre serveur et application. Les événements Socket.IO restent définis dans `packages/contracts`.

## Contenu attendu

1. Décrire dans OpenAPI les routes API existantes, leurs entrées, réponses, codes HTTP, authentification et erreurs. Les DTO NestJS et les validations serveur restent la source de vérité ; ne pas changer les règles métier pour faciliter la génération.
2. Fournir une commande reproductible pour générer la spécification OpenAPI puis le client Dart. Les fichiers générés sont identifiés et ne se modifient pas à la main. Le dépôt doit pouvoir vérifier que les fichiers générés sont à jour.
3. Ajouter dans `apps/mobile/lib/core/network/` un client Dio typé à partir du client généré, avec :
   - URL de base configurable sans secret codé en dur ;
   - ajout du jeton d’accès aux requêtes protégées ;
   - renouvellement contrôlé via `/auth/renouveler`, avec `deviceKey`, sans boucle infinie ni renouvellements concurrents ;
   - révocation locale des jetons à la déconnexion et traitement explicite d’un renouvellement refusé ;
   - conversion des erreurs HTTP et réseau en erreurs affichables en français, sans masquer les erreurs serveur inattendues.
4. Définir une interface de stockage des jetons et un faux stockage pour les tests. Ne jamais journaliser les jetons ni les mots de passe. **Ne pas stocker les jetons en clair dans les préférences ordinaires** : le choix du stockage sécurisé mobile devra être confirmé avant implémentation si une dépendance supplémentaire est nécessaire.
5. Ajouter des tests ciblés : génération reproductible ; représentation de routes et erreurs dans OpenAPI ; en-tête d’autorisation ; renouvellement réussi, refusé et simultané ; déconnexion ; traduction des erreurs courantes. Les tests Flutter utilisent des réponses Dio simulées et ne nécessitent ni serveur lancé ni `flutter run`.
6. Ne pas brancher les écrans d’authentification ou les dépôts de fonctionnalités dans cette fiche ; ce travail viendra dans des fiches de branchement dédiées.

## Points à confirmer avant l’exécution

- Le fondateur a autorisé l’ajout des dépendances nécessaires. Les choix appliqués sont `@nestjs/swagger` et OpenAPI Generator `dart-dio`, `flutter_secure_storage` pour les jetons, et `json_serializable` pour la sérialisation du client généré.
- Emplacements retenus : `apps/api/openapi.json` pour la spécification et `apps/mobile/lib/core/network/generated/` pour le client Dart. Ils sont consignés ici pour la relecture.
- La ligne « OpenAPI décrit les routes API existantes » doit être relue avec les fiches ultérieures : B-003 à B-012 ajouteront de nouvelles routes et devront les documenter en suivant la même génération.

## Vérification

- Générer deux fois la spécification et le client, puis confirmer qu’aucun changement supplémentaire n’apparaît à la seconde génération.
- Lancer les tests API contre PostgreSQL : `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test`.
- Lancer `cd apps/mobile && flutter analyze`, puis `cd apps/mobile && flutter test --concurrency=1`.
- Vérifier qu’aucun jeton, mot de passe ou secret n’est écrit dans les journaux ou stocké en clair.
- Ne pas lancer `flutter run`, de redémarrage à chaud ni de commande Git.

## Compte rendu

### Réalisé

- Ajout de l’export OpenAPI NestJS et de la commande reproductible `pnpm --filter @arene/api openapi:generate` ; la spécification est produite dans `apps/api/openapi.json`.
- Description des DTO, des réponses d’authentification et de sécurité, des erreurs HTTP et des erreurs métier 409. Le schéma des événements officiels est construit depuis `packages/contracts`, sans dupliquer leur source.
- Génération du client Dart-Dio dans `apps/mobile/lib/core/network/generated/`, puis intégration comme dépendance locale de l’application.
- Ajout du client réseau Dio, du stockage sécurisé des jetons avec `flutter_secure_storage`, du renouvellement partagé entre requêtes concurrentes, de la déconnexion locale et serveur, et de la traduction des erreurs courantes en français. Aucun jeton ni mot de passe n’est journalisé.
- Ajout des tests OpenAPI et des tests Flutter de l’en-tête d’autorisation, du renouvellement réussi, refusé et simultané, de la déconnexion et des erreurs.
- Aucun changement aux règles métier de score : le public décide seul dans les batailles ordinaires ; la pondération 50/50 ne concerne que les événements spéciaux avec jury, annoncés à l’avance (D-025).

### Vérifications

- `pnpm --filter @arene/api openapi:generate` : réussi ; la génération répétée donne des empreintes identiques pour la spécification et les fichiers du client.
- `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test` : réussi, 60 tests, PostgreSQL compris.
- `cd apps/mobile && flutter analyze` : réussi, aucun problème.
- `cd apps/mobile && flutter test --concurrency=1` : réussi, tous les tests.
- `flutter pub get` : réussi. L’installation pnpm a signalé que des scripts de dépendances étaient ignorés par la politique du dépôt ; le wrapper OpenAPI et les générations ont néanmoins fonctionné.
- Pas de compilation Android, de `flutter run`, de hot reload ni de commande Git.

### À relire

- Vérifier l’intégration native de `flutter_secure_storage` et son minimum Android lors d’une future validation Android autorisée.
- Les nouveaux contrôleurs et DTO ajoutés par les fiches suivantes devront rester documentés avec les décorateurs OpenAPI ; l’export et le générateur sont déjà communs.
