# B-006 — Duels du quotidien, votes, pronostics et fil « Pour toi »

- **Statut :** À relire
- **Outil prévu :** Copilot
- **Dépendances :** B-001c, B-002, B-003, B-004 et B-005 ; B-004 et B-005 doivent être relues/validées et leurs contrats stabilisés avant exécution.
- **Fichiers proposés pour autorisation avant exécution :**
  - `apps/api/src/duels/` : règles pures, service, repository, contrôleur, module et tests des duels quotidiens, votes et pronostics ;
  - `apps/api/src/feed/` : règles pures de composition, service, repository si nécessaire, contrôleur, module et tests du fil serveur ;
  - `apps/api/migrations/009_duels_feed.sql` : nouvelles tables, index et contraintes uniquement ; vérifier le prochain numéro disponible avant de créer la migration ;
  - `apps/api/src/app.module.ts` : branchement des nouveaux modules ;
  - `apps/api/src/app.module.test.ts` : assertions OpenAPI des nouvelles routes ;
  - tests unitaires, PostgreSQL et OpenAPI directement liés aux modules duels et fil ;
  - `apps/api/openapi.json` et `apps/mobile/lib/core/network/generated/` : uniquement les artefacts générés par `pnpm --filter @arene/api openapi:generate` si le contrat évolue ;
  - `apps/api/src/posts/posts.service.ts` et `apps/api/src/profiles/profiles.service.ts` : seulement si une méthode publique est indispensable pour lire les publications ou relations d’abonnement ; aucune lecture directe de leurs tables ;
  - `apps/api/src/posts/posts.module.ts` : export public de `PostsService` pour composer le fil sans requête SQL croisée ;
  - `apps/regie/src/app/page.tsx` : lien vers la gestion des campagnes sponsorisées ;
  - `apps/regie/src/app/campagnes/page.tsx` : nouvel écran de gestion des campagnes par l’équipe ;
  - `apps/regie/src/app/api/campagnes/route.ts` : proxy même origine vers l’API, sans activation globale de CORS ;
  - `apps/api/package.json` et le fichier de verrouillage pnpm : seulement après accord explicite si une dépendance nouvelle s’avère nécessaire ;
  - `.env`, secrets, fournisseur de paiement, ressources cloud, Docker, Redis et infrastructure : hors périmètre, sauf autorisation distincte.
- **À lire avant exécution :** `AGENTS.md` ; `docs/backend/plan.md` (sections 1, 2, 3, 4, 5 et 6) ; D-007, D-010, D-011, D-013, D-015, D-023, D-025 et D-034 dans `docs/decisions.md` ; `taches/F-012-fil-sans-fin.md` ; `apps/api/src/battle/` ; les contrats simulés `apps/mobile/lib/features/duels/data/` et `apps/mobile/lib/features/duels/domain/`.

## Objectif

Créer le backend des duels quotidiens, des votes gratuits, des pronostics et du fil mélangé paginé. Le serveur est la source de vérité des duels, des votes, des reçus, des droits d’accès et de l’ordre du fil. Le client Flutter sera raccordé dans une fiche distincte.

Cette fiche ne couvre pas la transaction officielle de verdict, son scellement, sa révélation à l’Heure du Verdict, le calcul du flair/badges, ni le portefeuille : ces domaines relèvent respectivement de B-007, B-008 et B-010.

## Contenu attendu

### 1. Duels quotidiens

- Créer des règles pures testées pour les états et transitions autorisés des duels, sans état « ouvert » implicite en cas d’erreur.
- Fournir les routes serveur de consultation, pagination et création/gestion nécessaires au périmètre finalement autorisé.
- Pour le MVP, les duels sont publiés par des créateurs invités seulement, conformément à l’étape 4.1 de `docs/mvp-v1-etapes.txt`. Les duels ouverts à tous restent hors périmètre.
- Un duel comporte une question, deux candidats distincts et les contenus photo/vidéo approuvés requis par B-004. Un média non approuvé, absent ou appartenant à un autre compte ne peut jamais être exposé.
- Respecter les règles de modération avant diffusion et les garde-fous D-013 ; aucun duel sur le physique, la politique, un pays, une ethnie ou une religion.
- Les créateurs et leurs médias ne peuvent être présentés que dans leur camp contextualisé au duel ; orange à gauche et bleu à droite (D-033).

### 2. Votes et reçus

- Le vote est gratuit ; une voix ne peut jamais être achetée ni modifiée par un cadeau, l’énergie, un sponsor ou un paiement.
- Le serveur vérifie la fenêtre de vote à partir de son horloge. L’équipe configure les heures d’ouverture et de fermeture de chaque duel avant son ouverture ; les horaires ne sont plus modifiables ensuite et le vote ferme au plus tard à 20 h 55. Tous les verdicts quotidiens restent révélés à 21 h, conformément à D-023 et à l’étape 4.5 du MVP.
- Appliquer les protections recommandées et prévues au MVP : compte vérifié âgé d’au moins trois jours, une voix par compte et appareil, téléphone facultatif ; aucune présence préalable n’est requise pour un duel quotidien.
- Garantir en base l’unicité d’un vote par duel et appliquer les protections par compte et appareil retenues par les décisions du fondateur.
- Rendre l’enregistrement idempotent : une réponse rejouée ne crée pas une seconde voix ; le reçu retourné permet de vérifier que la voix est comptée.
- La tendance est absente des listes, pages du fil et réponses d’un utilisateur qui n’a pas voté ; elle n’est fournie qu’après l’enregistrement de son propre vote.
- Ne jamais exposer qui mène à un utilisateur qui n’a pas encore voté. Le verdict officiel et les totaux finaux restent sous la responsabilité de B-007.

### 3. Pronostics

- Enregistrer un pronostic gratuit et idempotent avant l’heure limite donnée par le serveur ; le verrouiller lorsque la période de pronostic est terminée.
- Les pronostics portent sur le résultat du duel et ne permettent ni mise, ni transfert d’argent, ni achat de points.
- B-006 fournit l’état et le résultat nécessaires au futur calcul ; l’attribution de flair et les classements relèvent de B-008.
- Aucun pronostic ne modifie les voix, le score, le verdict ou la gloire.

### 4. Fil « Pour toi » et sponsorisation

- Fournir une pagination par curseur stable, résistante aux insertions entre deux pages, sans doublons ni trous de contenu autorisé.
- Composer le fil côté serveur à partir des sources par leurs services publics, sans lecture directe des tables des modules `posts`, `profiles`, `media` ou `battle`.
- Respecter le mélange validé dans F-012 : le vote reste au cœur ; après 4 à 6 duels ou publications, présenter un autre type de carte selon les éléments disponibles.
- Les placements sponsorisés sont des duels votables clairement étiquetés « Sponsorisé » ; ils ne changent ni l’éligibilité des voix ni leur poids.
- La régie permet à l’équipe de créer et gérer une campagne en indiquant la marque, le duel, la période de diffusion et son état. L’accès est réservé au personnel autorisé. Cette gestion n’effectue ni paiement ni facturation et ne nécessite aucune intégration fournisseur.
- Respecter F-012 : au plus une carte sponsorisée sur six, jamais en premier, jamais deux de suite et jamais à côté d’un direct ou d’une cérémonie. Aucune publicité ne coupe un moment décisif (D-015).
- Respecter l’ordre et la déduplication sur toutes les pages du fil, y compris au rafraîchissement.

### 5. Contrat et architecture

- Décrire en OpenAPI les routes, les DTO, l’authentification, les règles d’accès, les curseurs, les reçus, les tendances, les campagnes et les erreurs.
- Régénérer le client Dart avec `pnpm --filter @arene/api openapi:generate` ; ne jamais modifier manuellement le code généré.
- SQL paramétré dans les repositories, orchestration dans les services, règles pures testées, validation dans les contrôleurs.
- Ne pas inclure le scellement ou la révélation du verdict, l’attribution du flair, les badges, les paiements ou le branchement Flutter dans cette fiche.
- N’ajouter aucune dépendance, ressource cloud, dépense récurrente ou secret.

## Choix confirmés pour cette fiche

- Périmètre et fichiers proposés autorisés, y compris la gestion des campagnes dans `apps/regie`, l’export de `PostsService` et le proxy de régie ; aucune nouvelle dépendance n’est autorisée sans accord séparé.
- Duels du MVP réservés aux créateurs invités ; les duels ouverts à tous restent hors périmètre.
- Horaires d’ouverture et de fermeture configurables par duel avant l’ouverture, fermeture au plus tard à 20 h 55, sans modification après le début du vote ; verdict quotidien commun à 21 h (D-023 et étape 4.5 du MVP).
- Éligibilité recommandée : compte vérifié âgé d’au moins trois jours, une voix par compte et appareil, téléphone facultatif ; pas de présence préalable pour les duels quotidiens.
- Pronostics gratuits inclus ; aucun argent en jeu et aucun calcul ou attribution de flair dans B-006 (B-008).
- Campagnes sponsorisées incluses, gérées par l’équipe dans la régie ; marque, duel et période de diffusion configurables. Aucun paiement ni traitement de facturation dans cette fiche.
- La tendance reste cachée à chaque utilisateur jusqu’à l’enregistrement de son propre vote ; l’affichage agrégé avant 21 h est permis uniquement après ce vote. Le verdict officiel relève de B-007.

## Prérequis avant exécution

- Faire relire et valider B-004 et B-005, puis stabiliser leurs contrats utilisés par les duels et la composition du fil.
- B-006 conserve le verdict commun à 21 h et ne modifie aucune décision existante.

## Vérification

- Construire l’API et exécuter tous les tests serveur avec PostgreSQL.
- Vérifier le contrôle d’accès de la gestion des campagnes, leurs périodes d’affichage et l’impossibilité de modifier une fenêtre de vote déjà commencée ; tester le parcours régie.
- Tester les règles de création, transitions, droits d’accès, validation des médias, éligibilité et horaires selon les décisions confirmées.
- Tester les votes concurrents et rejoués, l’unicité par compte/appareil, le reçu, ainsi que l’absence de tendance avant son propre vote.
- Tester les pronostics avant/après leur limite et leur séparation du vote, du résultat et des crédits.
- Tester la pagination stable lors d’insertions concurrentes, les doublons entre pages et les règles de mélange/sponsor sur au moins 200 éléments.
- Vérifier qu’aucune réponse ne révèle les votes ou le camp en tête avant le vote personnel ou le moment officiel prévu.
- Vérifier OpenAPI ; générer le client Dart deux fois et confirmer que la seconde génération n’ajoute aucun changement.
- Exécuter `pnpm --filter @arene/regie typecheck` et `pnpm --filter @arene/regie build` séparément.
- Ne pas lancer plusieurs opérations lourdes à la fois. Aucune commande Git, construction Android, `flutter run` ni redémarrage à chaud.

## Compte rendu

- Le module des duels est branché dans `AppModule`. Les routes publiques du duel, du vote et du pronostic restent authentifiées ; la création des duels et les opérations sur les campagnes sont réservées aux rôles régie/admin.
- Le fil `GET /feed` combine les duels et publications via les services publics de leurs modules. Il utilise un curseur signé avec l’instantané de départ, et le compositeur pur applique une fréquence d’au moins cinq cartes organiques avant un sponsor, sans sponsor en premier ni près d’un direct ou d’une cérémonie.
- La gestion des campagnes comprend l’API (lister, créer, modifier état/période/marque), une page de console d’équipe dans `apps/regie` et son proxy de même origine. Une campagne associe une marque, un duel votable et une période ; elle ne touche pas aux voix ni au verdict.
- Le fondateur a confirmé qu’une console d’administration séparée est appropriée ; l’application mobile reste destinée aux utilisateurs et créateurs.
- OpenAPI et client Dart générés par la commande existante. Après un premier passage qui a changé le manifeste `.openapi-generator/FILES`, deux passages successifs n’ont plus changé les empreintes des artefacts générés.
- Vérifications réussies : `pnpm --filter @arene/api build`, `DATABASE_URL_TEST= pnpm --filter @arene/api test` (59 réussis, aucun échec ; tests PostgreSQL ignorés), `pnpm --filter @arene/regie typecheck` et `pnpm --filter @arene/regie build`.
- La suite PostgreSQL avec `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test` a été tentée, mais la connexion a échoué (`ECONNREFUSED 127.0.0.1:5435`) : la validation d’intégration en base reste à faire lorsque PostgreSQL local sera démarré.
- Prérequis à confirmer en relecture : B-004 et B-005 sont encore au statut « À relire » ; leur validation et les tests PostgreSQL restent requis avant clôture complète de B-006.

### Suite de validation (30 octobre 2026)

- Le fondateur a confirmé dans la discussion que B-005 est validée.
- Nouvelle tentative : `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test`. Le build API passe, mais la suite échoue dès l’initialisation des tests PostgreSQL avec `ECONNREFUSED 127.0.0.1:5435`; les tests d’intégration de B-006 ne sont donc pas validés.
- Aucun contournement par démarrage de Docker ou modification d’infrastructure : ces éléments sont hors du périmètre autorisé de la fiche.
- Statut « À relire » pour signaler le blocage de validation. Les tests PostgreSQL devront être relancés quand la base de test sera démarrée et accessible.
- **Correction après demande du fondateur :** le service `db` du projet était simplement arrêté. `docker compose up -d --wait db` l’a démarré et Docker l’a déclaré sain. Après relance avec `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test`, le build a réussi et les 97 tests ont réussi (0 échec). Les tests de limitation Redis restent ignorés faute de `REDIS_URL_TEST`. Le blocage PostgreSQL est levé ; statut maintenu à « À relire » pour la validation de la fiche.
