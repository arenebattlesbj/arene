# B-009 — Défis, quêtes, camps et saisons

- **Statut :** À relire
- **Outil prévu :** Copilot
- **Dépendances :** B-001c, B-003, B-004, B-005, B-006 et B-008 ; à préparer avant B-007. Les effets de résultat et d’avancement doivent être compatibles avec le coordinateur transactionnel de B-007.
- **Fichiers proposés pour autorisation avant exécution :**
  - `apps/api/src/challenges/` : règles pures, service, repository, contrôleur/module si nécessaire et tests des défis, quêtes et camps hebdomadaires ;
  - `apps/api/src/seasons/` : règles pures, service, repository, contrôleur/module si nécessaire et tests des saisons, tableaux, classement des tribus et générique ;
  - `apps/api/migrations/012_defis_saisons.sql` : migration des défis, progression des quêtes, camps, saisons, matches et générique ;
  - `apps/api/src/app.module.ts` et `apps/api/src/app.module.test.ts` : branchement et assertions OpenAPI ;
  - `apps/api/src/db/` : uniquement le type partagé de transaction si nécessaire pour exposer des opérations publiques saisonnières participant à la transaction ouverte par B-007 ;
  - **Extension explicitement autorisée par le fondateur pour B-009 :** `apps/api/src/profiles/profiles.service.ts` et `profiles.repository.ts` pour les tribus permanentes ; `apps/api/src/duels/duels.service.ts` et `duels.repository.ts` pour les votes et pronostics confirmés ; `apps/api/src/posts/posts.service.ts` et `posts.repository.ts` pour l’intégration des réponses aux défis et des liens de partage ; `apps/api/src/battle/battles.service.ts` et `battle.repository.ts` pour persister l’énergie et les supporters actifs des batailles terminées ; `apps/api/src/glory/glory.service.ts` et `glory.repository.ts` pour l’attribution transactionnelle du flair et des gels de quête. Les adaptations restent limitées aux contrats publics et aux intégrations B-009 : ni l’énergie, ni les cadeaux, ni le flair ne modifient les voix ou le verdict.
  - Tests directement liés aux extensions autorisées ci-dessus, dans les mêmes domaines, notamment la persistance de l’énergie et l’idempotence des récompenses de quête ;
  - tests unitaires, PostgreSQL et OpenAPI directement liés à ces modules ;
  - artefacts API générés par les commandes du projet si le contrat évolue ;
  - aucun écran Flutter, aucun autre traitement de verdict ni attribution de gloire hors des récompenses de quête explicitement autorisées, aucun stockage média direct, aucune dépendance nouvelle sans accord explicite.
- **À lire avant exécution :** `AGENTS.md` ; `docs/backend/plan.md` (sections 1, 2, 3, 4 et 6) ; D-013, D-023, D-025, D-026, D-033 et D-034 dans `docs/decisions.md` ; les services publics de profils, médias, publications, stories et duels ; les contrats simulés dans `apps/mobile/lib/features/challenges/` et `apps/mobile/lib/features/seasons/` ; `taches/B-004-medias.md`, `taches/B-005-publications-stories.md`, `taches/B-006-duels-et-fil.md` et `taches/B-007-verdict.md`.

## Objectif

Fournir les règles serveur des défis récurrents et des saisons à élimination directe, avec progression persistée et classement des tribus. Le serveur est la source de vérité ; le client Flutter ne fait qu’afficher les résultats.

## Contenu attendu

### 1. Défis et quêtes

- Gérer les défis flash, les quêtes quotidiennes, le rendez-vous photo du dimanche et les camps de la semaine conformément à D-023 et aux contrats simulés cités.
- Les périodes et transitions sont contrôlées par l’horloge serveur ; une échéance client ou un compte à rebours local ne peut pas prolonger un défi.
- La progression d’une quête est idempotente et dérivée d’actions serveur confirmées (vote, pronostic, partage ou participation) ; le client ne peut pas s’attribuer une réussite.
- Les soumissions photo/vidéo utilisent les services publics de médias et de publications, ne contournent pas la modération B-004/B-005 et ne rendent jamais visible un média non approuvé.
- Respecter D-013 : aucun défi sur le physique, la politique, un pays, une ethnie ou une religion ; les règles de modération s’appliquent avant diffusion.

### 2. Camps de la semaine

- Administrer les deux camps de la semaine avec noms et période, en respectant D-033 ; permettre aux membres de rejoindre un camp selon la fenêtre définie.
- Les camps temporaires de la semaine ne remplacent pas la tribu permanente d’un créateur.
- Les appartenances et compteurs sont calculés côté serveur, idempotents et protégés contre l’auto-attribution de participation.

### 3. Saisons et progression

- Modéliser une saison, ses étapes, ses matches programmés, le bracket à élimination directe, les participants et les états de qualification.
- Un résultat officiel validé par B-007 fait avancer le gagnant et élimine le perdant ; une égalité ou un verdict annulé ne doit pas faire avancer arbitrairement un participant.
- Fournir une opération publique et typée pour appliquer l’avancement de saison dans la transaction commune ouverte par B-007. Elle ne démarre ni ne valide une transaction et ne lit pas directement les tables du verdict.
- Distinguer progression du tableau, classement des tribus et attribution des trophées/titres : B-009 possède le tableau et les scores de classement convenus ; B-008 attribue les récompenses ; B-007 coordonne atomiquement les effets du verdict.
- Prévoir le générique de fin de saison avec les votants conformément aux règles du produit, sans exposer les bulletins individuels ni altérer le secret du vote.

### 4. Classement et règles à confirmer

- Rendre le tableau, les matches, le classement des tribus et l’état de saison disponibles via des routes paginées et authentifiées adaptées au contrat simulé.
- Ne pas inventer la formule de classement des tribus : les données de maquette montrent participation et énergie, mais la règle officielle de calcul et les départages doivent être confirmés avant implémentation.
- Si le format exact de saison, le nombre de participants, le calendrier, le traitement des abandons ou la constitution du générique ne sont pas décidés, l’indiquer dans le compte rendu et demander confirmation.

### 5. Contrat et frontières

- Documenter les routes, DTO, états, pagination, erreurs et autorisations dans OpenAPI.
- Utiliser les services publics des modules ; pas d’accès SQL direct aux tables `profiles`, `media`, `posts`, `duels`, `battle`, `glory` ou `verdict`.
- Aucun effet d’un sponsor, cadeau, énergie, paiement ou pronostic ne modifie les voix ni le verdict officiel.
- Ne pas implémenter la cérémonie, le scellement du verdict, l’attribution des badges/coupes/flair, ni les écrans Flutter dans cette fiche.

## Vérification

- Construire l’API et exécuter les tests serveur avec PostgreSQL.
- Tester transitions et limites temporelles des défis, actions répétées, progression de quête, soumissions modérées et changements de camp.
- Tester construction et progression du bracket, égalités, résultats manquants, annulations, matches simultanés et reprise après échec.
- Tester l’opération saisonnière dans une transaction commune simulée ; vérifier rollback complet si un autre effet métier échoue.
- Tester que ni cadeaux, énergie, sponsor ni pronostics ne modifient le vote ou le vainqueur.
- Vérifier droits, pagination, migrations, OpenAPI et stabilité de la génération du client.
- Ne pas lancer plusieurs opérations lourdes en même temps. Aucune commande Git, construction Android, `flutter run` ni redémarrage à chaud.

## Compte rendu

- Implémenté les défis flash, les quêtes quotidiennes, les soumissions via les services de médias/publications existants, les votes publics sur les réponses, et les camps hebdomadaires. Les quêtes reposent sur des actions serveur confirmées, sont idempotentes, attribuent 10 points de flair chacune (30 maximum par jour) et ne débloquent le gel distinct qu'après les trois quêtes.
- Implémenté les saisons à nombre configurable de participants (puissance de deux), calendrier par tour, bracket, progression transactionnelle après résultat confirmé, gestion de l'abandon confirmé et générique des votants sans exposition des bulletins. Les trois meilleures réponses d'un défi flash sont sélectionnées selon le vote public.
- Le classement des tribus compte les supporters actifs distincts issus de l'énergie, des votes et de la présence ; l'énergie totale (cadeaux inclus) départage les égalités, sans toucher aux votes ni aux verdicts. La migration `012_defis_saisons.sql` et le contrat OpenAPI ont été ajoutés/mis à jour.
- Extensions réalisées uniquement dans les surfaces autorisées ci-dessus : Duels pour valider les actions de vote, Battle pour persister énergie/supporters et fournir les métriques, Glory pour les récompenses transactionnelles, et Publications pour les intégrations de défis et de partage. Aucune dépendance ou modification Flutter ajoutée.
- Vérification finale réussie : `pnpm --filter @arene/api test` (121 tests réussis, dont les tests PostgreSQL ; aucun échec ni test ignoré). La génération OpenAPI/client Dart a réussi, puis `dart analyze` du client généré n’a signalé aucun problème. Le générateur a affiché un avertissement de compatibilité de version du SDK/analyzer ; aucune dépendance n’a été mise à niveau. Redis était indisponible pendant l’export OpenAPI, sans empêcher la génération.
- Point à traiter avant diffusion de défis : les publications soumises passent par la modération existante et une réponse non approuvée reste invisible, mais aucun processus explicite d'approbation éditoriale des titres/thèmes de défi n'est relié ici. Ne pas considérer la conformité éditoriale D-013 comme automatiquement couverte.
- Proposition : considérer B-009 vérifiée côté serveur ; les cases MVP restent à cocher après validation du fondateur.
