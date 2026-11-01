# B-003 — Profils, tribus, abonnements et limite de fréquence

- **Statut :** À relire
- **Outil prévu :** Copilot
- **Dépendances :** B-001, B-001b, B-001c et B-002
- **Fichiers à autoriser avant exécution :**
  - `apps/api/src/profiles/` : règles pures, service, dépôt SQL, contrôleur et module ;
  - `apps/api/migrations/005_profils.sql` (nouvelle migration ; ne pas modifier les migrations existantes) ;
  - `apps/api/src/app.module.ts` : enregistrer le module ;
  - `apps/api/src/auth/` : remplacer la limite en mémoire des routes d’authentification par la limite Redis commune, sans changer l’authentification ;
  - `apps/api/src/rate-limit.ts` : limiteur Redis partagé par l’authentification et les profils (autorisé par le fondateur pendant l’exécution) ;
  - `apps/api/src/config.ts` et `.env.example` à la racine : configuration Redis, sans secret réel ;
  - `apps/api/package.json` et le fichier de verrouillage pnpm, seulement après approbation explicite des dépendances Redis nécessaires ;
  - tests API du module profils, tests PostgreSQL et tests OpenAPI concernés ;
  - `apps/api/openapi.json` et `apps/mobile/lib/core/network/generated/` : artefacts générés par la commande B-002 si le contrat évolue ;
  - toute configuration Redis locale nécessaire, seulement après accord de Claude sur l’emplacement et le mode de lancement.
- **À lire avant exécution :** `AGENTS.md` ; `docs/backend/plan.md` (sections 1, 2, 3, 5 et 6) ; D-020, D-028, D-032, D-033 et D-034 dans `docs/decisions.md` ; `apps/api/src/battle/` comme modèle ; `apps/api/src/auth/` pour les comptes, rôles et gardes.

## Objectif

Créer le module serveur des profils, des tribus permanentes et des abonnements aux créateurs. L’application Flutter conserve ses écrans et se branchera au contrat REST existant ; aucun écran ni dépôt Flutter ne doit être modifié dans cette fiche.

Mettre également en place le composant de limitation de fréquence Redis prévu par D-034 et migrer la limite des routes d’authentification, aujourd’hui en mémoire, sans modifier les règles ni les limites métier déjà définies.

## Contenu attendu

### 1. Modèle PostgreSQL

- Ajouter `005_profils.sql` sans toucher à `001_init.sql` ni aux migrations existantes.
- Créer les structures nécessaires aux profils, aux abonnements et aux tribus, avec clés étrangères, contraintes d’unicité et index adaptés aux lectures paginées.
- Le compte existant dans `users` reste la source de vérité pour l’identité et les rôles. Ne pas dupliquer les e-mails, mots de passe, rôles ou l’état de vérification du compte.
- L’appartenance à une tribu est permanente et distincte des camps orange/bleu temporaires des duels et des camps de la semaine (D-033). **Décision du fondateur pendant l’exécution :** la création et l’adhésion aux tribus sont exclues de ce lot jusqu’à clarification des règles ; ne pas ajouter de flux qui les permet.
- Ne pas ajouter de possibilité d’acheter un statut, un bouclier, un titre ou une place dans une tribu.

### 2. Profils et vérification

- Ajouter des routes de lecture protégées ou publiques selon les besoins du produit, à préciser dans le contrat : consulter un profil par identifiant, consulter son propre profil et modifier les champs personnels autorisés.
- Un profil présente les données utiles prévues par le produit, son emblème, ses statistiques de publications et d’abonnés, sa tribu et son éventuel titre gagné. Les statistiques sont calculées ou lues côté serveur.
- Le bouclier orange s’affiche uniquement à partir du rôle `createur_verifie` déjà géré par B-001c (D-032). Ne pas créer de mécanisme parallèle de vérification ni permettre à un utilisateur de modifier cet état.
- Toute modification de profil exige une session valide ; les champs modifiables et leur validation doivent être explicitement décrits par DTO et tests.

### 3. Abonnements et tribus

- Permettre de s’abonner à un créateur et de se désabonner ; garantir l’idempotence et empêcher les abonnements en double.
- Fournir la liste des abonnés et des abonnements, avec pagination stable, ainsi que les nombres correspondants.
- Les données de tribu et le nombre de supporters sont reportés à une fiche ultérieure : le fondateur demande d’exclure la création et l’adhésion à une tribu tant que les règles ne sont pas définies.
- Une publication peut proposer « Rejoindre sa tribu » pour le créateur (D-031), mais la règle exacte d’appartenance et les opérations disponibles dans ce lot doivent être confirmées avant exécution.
- Ne jamais traiter « Camp Orange » ou « Camp Bleu » comme l’identité permanente d’un créateur. Les tribus ne désignent ni pays, ni ethnie, ni religion (D-013, D-033).

### 4. Limitation de fréquence avec Redis

- Créer une interface injectable de limite de fréquence avec une implémentation Redis et un faux pour les tests ; le dépôt PostgreSQL reste réservé aux données métier.
- Remplacer la limite en mémoire des routes `/auth/*` sans relâcher la règle en place (10 requêtes par minute et par adresse), et prévoir la politique à appliquer aux nouvelles routes après validation avec Claude.
- Les compteurs doivent être atomiques et expirer après leur fenêtre. Le comportement en cas d’indisponibilité de Redis doit être décidé et testé explicitement ; ne pas contourner silencieusement la limite.
- Ne pas ajouter d’adaptateur Redis Socket.IO, BullMQ, ni d’architecture multi-instance dans cette fiche : leur besoin et leur périmètre restent ceux du plan backend.
- Aucune dépendance Redis, aucun service Docker et aucun secret de connexion ne sont ajoutés avant confirmation de Claude et approbation du fondateur, conformément aux règles du dépôt.

### 5. Contrat REST

- Décrire chaque nouvelle route, son authentification, ses DTO, ses réponses et ses erreurs avec OpenAPI.
- Réutiliser la commande `pnpm --filter @arene/api openapi:generate` de B-002 ; ne jamais modifier manuellement le client Dart généré.
- Les événements temps réel restent dans `packages/contracts`. Ne pas ajouter de diffusion d’événements de profil ou de tribu sans besoin validé.

### 6. Garde-fous

- Les règles métier restent dans des fonctions pures testées ; le service orchestre ; le repository contient le SQL paramétré ; le contrôleur valide les entrées et gère le transport.
- Respecter les rôles et les gardes existants, ne pas exposer les coordonnées privées, jetons, données de sécurité ou journaux d’audit dans les profils publics.
- Aucune modification du vote, du score, de l’énergie, des cadeaux, des paiements ou des décisions D-xxx.
- Ne modifier que les fichiers autorisés ci-dessus et cette fiche pour son statut et son compte rendu.

## Décisions du fondateur pendant l’exécution

- Profils : lecture réservée aux comptes connectés ; modification et abonnements également protégés.
- Redis : dépendance autorisée ; les requêtes soumises à limite échouent explicitement si Redis est indisponible.
- Abonnements : 30 actions par minute et par compte.
- Tribus : création et adhésion exclues de ce lot. Le nombre de tribus par utilisateur, la gestion et la définition des supporters restent à décider.

## Points à confirmer par Claude avant livraison

1. **Redis local :** un test réel a été effectué avec un conteneur temporaire ; confirmer la procédure durable de lancement local. Aucun changement à `docker-compose.yml` n’a été fait.
2. **Périmètre de limite :** les 10 requêtes par minute par adresse sur `/auth/*` sont conservées ; le fondateur a choisi 30 actions d’abonnement par minute et par compte.
3. **Champs du profil :** catégorie et présentation/bio correspondent au profil Flutter déjà implémenté ; Claude confirme que le périmètre reste fidèle à cet écran.
4. **Tribus :** adhésion, création, gestion et nombre de supporters sont hors périmètre de cette livraison.

## Vérification

- Construire l’API et lancer tous les tests serveur contre PostgreSQL, tests existants compris.
- Tester les règles pures des profils, les contraintes d’unicité, les abonnements répétés, les droits d’accès et la pagination.
- Tester la limite Redis avec plusieurs requêtes concurrentes, l’expiration de fenêtre, le seuil existant de l’authentification et l’indisponibilité Redis selon le comportement décidé.
- Vérifier le contrat OpenAPI et régénérer le client Dart deux fois ; confirmer que la seconde génération n’ajoute aucun changement.
- Ne pas lancer plusieurs opérations lourdes en même temps. Aucune commande Git, construction Android, `flutter run` ni redémarrage à chaud.

## Compte rendu

### Réalisé

- Ajout des profils et abonnements PostgreSQL : lecture protégée, modification de la catégorie et de la présentation (bio), compteurs côté serveur, abonnements idempotents et listes paginées par curseur. Le rôle serveur reste la source du badge de vérification.
- Ajout du limiteur Redis partagé et atomique. La limite existante de l’authentification reste à 10 requêtes/minute par adresse ; suivre/ne plus suivre est limité à 30 actions/minute par compte. Une panne Redis est journalisée et renvoie explicitement une erreur 503.
- Les flux et tables de tribus restent exclus, conformément au choix du fondateur.
- Contrat OpenAPI et client Dart régénérés. Les générations successives n’ont plus modifié les artefacts source ; `build_runner` a indiqué « wrote 0 outputs ».
- Un test Redis réel a été exécuté contre un conteneur temporaire sur le port 6380, puis le conteneur a été arrêté. Aucune configuration Docker persistante n’a été ajoutée.

### Vérifications

- `pnpm --filter @arene/api build` : réussi.
- `DATABASE_URL_TEST=... REDIS_URL_TEST=... pnpm --filter @arene/api test` : **70 tests réussis, 0 échec**, incluant PostgreSQL et Redis réel.
- Vérification Redis : 20 appels concurrents, seuil de 10, expiration de la fenêtre et comportement en cas d’indisponibilité.
- Génération OpenAPI/client répétée ; le test vérifie les routes, DTO et sécurité du profil.
- `flutter analyze` : aucun problème.
- `flutter test --concurrency=1` : **111 tests réussis**.

### À confirmer en relecture

- Confirmer la procédure durable de lancement de Redis en développement : le test réel a utilisé un conteneur temporaire, sans modifier `docker-compose.yml`.
- Confirmer la fidélité des champs du profil à l’écran Flutter de référence et valider la limite de 30 actions/minute par compte.
- La création, l’adhésion et les statistiques de tribus demeurent hors périmètre et nécessitent une fiche dédiée.
