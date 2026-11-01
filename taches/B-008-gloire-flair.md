# B-008 — Flair, badges, coupes, titres, séries et Jury du Peuple

- **Statut :** À relire
- **Outil prévu :** Copilot
- **Dépendances :** B-001c, B-003 et B-006 ; à préparer avant B-007. Les contrats d’effets de verdict doivent rester compatibles avec le coordinateur transactionnel de B-007.
- **Fichiers proposés pour autorisation avant exécution :**
  - `apps/api/src/glory/` : règles pures, service, repository, contrôleur/module si des routes sont nécessaires et tests de la gloire ;
  - `apps/api/migrations/010_battle_spectator_presence.sql` : persistance du suivi des spectateurs par manche, ajout nécessaire pour vérifier la présence réelle au Jury du Peuple ;
  - `apps/api/migrations/011_gloire_flair.sql` : migration SQL du journal de flair, badges, coupes, titres, séries et données du Jury du Peuple ;
  - `apps/api/src/app.module.ts` et `apps/api/src/app.module.test.ts` : branchement et assertions OpenAPI ;
  - `apps/api/src/db/` : uniquement le type partagé de transaction si nécessaire pour exposer des opérations publiques de gloire pouvant participer à la transaction ouverte par B-007 ;
  - `apps/api/src/battle/battle.ts`, `apps/api/src/battle/battles.service.ts`, `apps/api/src/battle/battle.repository.ts`, `apps/api/src/battle/battles.gateway.ts` et tests du module bataille : persister la présence aux passages et exposer au service le seul ensemble de spectateurs éligibles ; ne pas changer les règles de vote ni le résultat du moteur ;
  - tests unitaires, PostgreSQL et OpenAPI directement liés au module ;
  - artefacts API générés par les commandes du projet si le contrat évolue ;
  - aucun écran Flutter, aucun module saison/défis, aucune modification des règles de vote de B-006, aucun paiement ni dépendance nouvelle sans accord explicite.
- **À lire avant exécution :** `AGENTS.md` ; `docs/backend/plan.md` (sections 1, 2, 3, 4 et 6) ; D-007, D-010, D-023, D-025, D-026 et D-034 dans `docs/decisions.md` ; les services publics d’authentification, profils et duels ; les contrats simulés dans `apps/mobile/lib/features/profile/`, `apps/mobile/lib/features/verdict/` et `apps/mobile/lib/features/duels/` ; `taches/B-006-duels-et-fil.md` et `taches/B-007-verdict.md`.

### Extension autorisée par le fondateur

- Le fondateur autorise l’ajout ciblé de persistance et d’exposition interne des spectateurs du module `battle` afin que le Jury du Peuple soit tiré uniquement parmi les personnes réellement présentes aux deux passages.
- L’extension ne modifie pas les règles métier du vote ni le score du moteur. Les données de présence ne sont pas exposées aux clients ordinaires.
- Ordre prévu des migrations après `009_duels_feed.sql` : `010_battle_spectator_presence.sql`, `011_gloire_flair.sql`, `012_defis_saisons.sql`, puis `013_verdict.sql`.

## Objectif

Créer le backend de la réputation et des récompenses méritées, ainsi que le processus du Jury du Peuple. Le serveur attribue et expose ces éléments ; aucune récompense ne s’achète et aucune n’influence les voix ou le verdict.

## Contenu attendu

### 1. Flair et séries

- Définir des règles pures, testées, pour l’attribution de flair aux pronostics justes, sans argent, mise, transfert ni achat de points.
- Enregistrer les variations de flair dans un journal append-only ; toute correction passe par une écriture compensatoire, jamais par la réécriture de l’historique.
- Appliquer les pronostics et verdicts issus des services publics existants, sans accès SQL aux tables des autres modules. Un même verdict ne peut attribuer le flair deux fois.
- Gérer les séries de votes quotidiens et les gels de série selon les décisions et contrats de l’application ; une absence protégée par un gel ne rompt pas la série.
- Si une règle nécessaire (barème du flair, seuils, attribution ou renouvellement des gels) n’est pas fixée dans les documents et contrats cités, la relever comme question avant de l’inventer.

### 2. Badges, coupes et titres

- Modéliser les familles créateur, votant et tribu ; attribuer les badges et coupes gagnés selon des règles explicites et idempotentes.
- Conserver leur saison et leur date d’obtention ; exposer la rareté selon une mesure définie et reproductible.
- Les récompenses ne sont jamais vendues. Un titre actif ne peut être choisi que parmi les titres gagnés ; le serveur valide le changement.
- Prévoir la coupe de vainqueur, la coupe des supporters et le titre/coupe de champion comme résultats de domaines distincts : B-008 gère la gloire, B-009 la progression de saison, et B-007 coordonnera leurs écritures dans une transaction commune.
- Ne pas révoquer ou effacer une récompense hors des règles documentées ; toute règle de perte pour triche doit rester traçable.

### 3. Jury du Peuple

- Implémenter le processus serveur prévu par D-025 et le plan : sélection vérifiable de sept spectateurs parmi les meilleurs flairs, invitations, acceptations ou refus et remplacement en cas de refus.
- Chaque membre dispose d’une voix publique de même poids que les autres voix ; le Jury du Peuple n’est pas un jury de notes et n’ajoute aucun poids spécial au résultat.
- Sceller son choix jusqu’au moment prévu par la cérémonie ; révéler les noms et choix selon le contrat du verdict, sans divulgation anticipée.
- Rendre le tirage vérifiable et auditable, sans exposer de données personnelles inutiles.
- Avant exécution, demander confirmation des critères de sélection (« meilleurs flairs »), du départage des égalités, de la source d’aléa vérifiable et du nombre de remplacements : ces paramètres ne sont pas entièrement spécifiés et ne doivent pas être inventés.

### 4. Frontière transactionnelle avec B-007

- Fournir des opérations publiques typées permettant au coordinateur B-007 d’appliquer flair, récompenses et choix du Jury du Peuple dans la transaction PostgreSQL commune.
- Ces opérations participent à la transaction fournie et ne l’ouvrent ni ne la valident elles-mêmes ; aucune requête SQL croisée depuis un autre module.
- Tester l’idempotence et le rollback des écritures de gloire lorsque la transaction de verdict échoue.
- Ne pas implémenter le calcul ou le scellement du verdict lui-même dans cette fiche.

### 5. Contrat et accès

- Décrire les routes de lecture du profil de gloire et les routes d’action nécessaires (choisir un titre, répondre à une invitation du Jury), avec authentification, autorisation, validation et erreurs en français dans OpenAPI.
- Les opérations réservées au personnel doivent utiliser les gardes de rôles existants ; aucune route administrative ne fait confiance au client pour attribuer une récompense.
- Ne pas modifier les écrans Flutter ni leurs dépôts simulés.

## Vérification

- Construire l’API et exécuter les tests serveur avec PostgreSQL.
- Tester le journal append-only, les écritures compensatoires, les octrois idempotents, les titres non gagnés refusés et l’absence d’influence sur votes, énergie, argent ou verdict.
- Tester la persistance idempotente des vues des deux passages, la reprise après redémarrage et l’exclusion des créateurs de l’ensemble de candidats au Jury du Peuple.
- Tester les séries, gels et pronostics justes/faux aux limites temporelles définies.
- Tester tirage et remplacement du Jury du Peuple, refus, égalités et absence de divulgation avant cérémonie, après confirmation des paramètres ouverts.
- Tester une transaction commune simulée avec succès et rollback ; une opération de gloire ne doit pas valider prématurément la transaction.
- Vérifier droits, routes OpenAPI, migrations et stabilité de la génération du client.
- Ne pas lancer plusieurs opérations lourdes en même temps. Aucune commande Git, construction Android, `flutter run` ni redémarrage à chaud.

## Compte rendu

- Implémenté : journal de flair append-only et compensations, calcul des séries selon le jour béninois et gels plafonnés à deux, récompenses idempotentes, titres uniquement sélectionnables après obtention, routes authentifiées et opération transactionnelle publique pour B-007.
- Rareté : le dénominateur est actuellement la population ayant une activité enregistrée dans la famille ; le pourcentage est arrondi à un chiffre. La famille tribu reste sans population tant que B-009 ne lui fournit pas son registre de membres.
- Implémenté : suivi persistant des passages A/B ; le vivier du Jury exclut les participants et les comptes non actifs ou non vérifiés. Tirage engagé par hash, graine chiffrée, sept invitations initiales et jusqu’à sept remplacements ; aucun jury n’est créé si le vivier ne peut fournir sept acceptations.
- Vérification : build API réussi ; suite complète séquentielle avec PostgreSQL : 107 tests réussis, 0 échec. Génération OpenAPI/client Dart terminée ; son démarrage a signalé Redis inaccessible (`127.0.0.1:6379`), sans empêcher l’export ni la génération. Les tests couvrent OpenAPI, append-only, idempotence, rollback, séries, gels, égalités au seuil du top 100, refus/remplacement et absence de jury avec un vivier insuffisant.
- Limites à relire : les opérations transactionnelles sont exposées, mais leur raccordement aux appels de vote quotidiens de B-006 et au coordinateur B-007 reste à faire dans leurs fiches respectives ; aucun fichier de ces domaines n’a été modifié ici.
- Questions : la fiche ne fixe pas de délai de réponse aux invitations ; le remplacement ne se déclenche actuellement qu’après un refus explicite. Confirmer aussi le dénominateur de rareté souhaité pour les familles créateur/votant et la population de référence des tribus.
- Périmètre : `apps/api/src/battle/battle.module.ts`, ajouté lors du travail préalable pour exposer le service de bataille à la gloire, ne figure pas explicitement dans la liste des fichiers autorisés de cette fiche ; à confirmer lors de la relecture.
