# B-007 — Verdict officiel, sceau et Heure du Verdict

- **Statut :** À relire
- **Outil prévu :** Copilot
- **Dépendances :** B-006, B-008 et B-009 ; les domaines des votes, de la gloire et des saisons doivent être prêts afin que B-007 coordonne leurs écritures dans une transaction commune.
- **Fichiers proposés pour autorisation avant exécution :**
  - `apps/api/src/verdict/` : règles pures, service, repository, contrôleur/module si des routes sont nécessaires, traitement durable des échéances et tests du verdict ;
  - `apps/api/migrations/013_verdict.sql` : tables du verdict et des clés, contraintes et index ;
  - `apps/api/src/app.module.ts` et `apps/api/src/app.module.test.ts` : branchement et vérification OpenAPI ;
  - `apps/api/src/duels/duels.service.ts` et `apps/api/src/duels/duels.repository.ts` : intégration transactionnelle strictement nécessaire avec les votes quotidiens ;
  - `apps/api/src/battle/` : intégration strictement nécessaire avec le résultat et le moment de vérité des Grands directs ;
  - `apps/api/src/glory/` et `apps/api/src/seasons/` : appels aux opérations publiques d’application des effets de verdict dans la transaction fournie par le coordinateur, sans requêtes SQL croisées ;
  - `packages/contracts/src/schema.ts` et ses tests : événements du verdict chiffré et de révélation, si le contrat temps réel doit évoluer ;
  - artefacts générés par les commandes existantes des contrats et de l’API, uniquement si les schémas évoluent ;
  - aucun écran Flutter, aucune interface de régie, aucun module portefeuille, aucune modification interne aux règles de gloire hors appels publics autorisés, aucune dépendance nouvelle sans accord explicite.
- **À lire avant exécution :** `AGENTS.md` ; `docs/backend/plan.md` (sections 1, 2, 3, 4 et 6) ; D-005, D-010, D-019, D-023, D-025 et D-034 dans `docs/decisions.md` ; `apps/api/src/battle/` ; les contrats de `packages/contracts/` ; `taches/B-006-duels-et-fil.md`.

## Objectif

Produire et révéler les verdicts officiels des duels quotidiens et des Grands directs sans fuite anticipée. Le serveur est l’unique source de vérité ; le verdict est persisté de façon durable et idempotente, préparé sous forme chiffrée, puis révélé avec sa clé au moment officiel.

## Contenu attendu

### 1. Calcul et persistance du verdict

- Compter exclusivement les votes valides selon les règles de B-006 et du moteur de bataille ; le sponsor, les cadeaux, l’énergie et les pronostics n’influencent jamais le résultat.
- Appliquer D-025 : le public décide à 100 % pour les Duels et les Grands directs ordinaires ; une égalité est nulle. Ne traiter les notes d’un jury que pour un événement spécial explicitement configuré selon D-025, avec son poids annoncé et immuable.
- Définir des règles pures testées pour le calcul, les égalités, les voix décisives et les transitions du verdict, sans valeur par défaut qui déclarerait un candidat gagnant en cas d’erreur.
- Persister le résultat, les totaux nécessaires au bilan, les voix décisives et l’état de publication de manière durable et idempotente. Une reprise après panne ne doit ni recalculer un autre résultat ni publier deux révélations.
- Respecter la contrainte d’architecture D-034 : un verdict et ses écritures métier doivent être atomiques. Ne pas contourner les frontières des modules par des requêtes SQL croisées.

### 2. Scellement et révélation

- Chiffrer le résultat à l’avance et conserver la clé de façon séparée du paquet chiffré, suivant le modèle `verdicts` / `verdict_keys` du plan backend.
- Diffuser ou rendre disponible le paquet chiffré avant la révélation sans exposer gagnant, totaux déchiffrables ni clé.
- À l’Heure du Verdict, libérer la clé et le résultat à 21 h, heure du Bénin, pour les duels du jour ; pour un Grand direct, révéler au moment de vérité défini par le serveur.
- Vérifier l’horloge côté serveur. Les retards, redémarrages et reprises de traitement doivent être explicites, durables et idempotents ; aucun client ne déclenche ni ne décide le verdict.
- Ne jamais exposer le gagnant ou les totaux finaux avant la révélation officielle, y compris par les réponses REST, les erreurs, les logs ou les événements temps réel.

### 3. Contrat et frontières

- Définir les routes nécessaires à la consultation du paquet et du verdict révélé, avec authentification, autorisations, validation et erreurs documentées en OpenAPI.
- Définir les événements temps réel nécessaires, avec identifiant de verdict, horodatage officiel et séquence appropriée ; les clients doivent pouvoir se resynchroniser après une déconnexion.
- La régie ne choisit pas manuellement le gagnant et ne peut pas forcer une révélation anticipée.
- Coordonner le résultat, les effets de gloire et l’avancement de saison dans la même transaction PostgreSQL, en utilisant les opérations publiques des modules B-008 et B-009 sur le même contexte transactionnel ; aucun module ne valide seul la transaction.
- Ne pas coder l’interface Flutter ni les animations de cérémonie dans cette fiche.

## Séquence et décision confirmées

- Le fondateur a choisi de réaliser B-008 puis B-009 avant B-007, afin que tous les domaines nécessaires existent avant le coordinateur du verdict.
- B-008 expose les opérations de gloire compatibles avec une transaction commune ; B-009 expose les opérations de progression saisonnière. B-007 ouvre et valide l’unique transaction, puis appelle ces opérations publiques avec le même contexte transactionnel.
- Les modules restent propriétaires de leurs règles et repositories ; aucun accès SQL croisé, aucune transaction imbriquée et aucune validation prématurée.
- Ordre prévu des migrations : `010_battle_spectator_presence.sql`, `011_gloire_flair.sql`, `012_defis_saisons.sql`, puis `013_verdict.sql`.

## Vérification

- Construire l’API et exécuter les tests serveur avec PostgreSQL.
- Tester les résultats pour duel et direct : victoire, égalité, absence de vote valide, événements spéciaux avec jury autorisé et données incohérentes.
- Tester l’idempotence en cas de demandes concurrentes, de reprises et de redémarrage entre calcul, diffusion du paquet et révélation.
- Vérifier qu’aucune API, erreur ou trame temps réel ne permet de connaître le résultat avant l’instant officiel ; tester les limites juste avant et à l’heure de révélation selon la convention décidée.
- Vérifier le chiffrement, la séparation et le contrôle d’accès à la clé, sans exposer les secrets dans les journaux.
- Tester le respect des événements numérotés et la resynchronisation du client après une séquence manquée.
- Vérifier les migrations et OpenAPI ; régénérer les contrats concernés avec les commandes du projet et confirmer qu’une seconde génération est stable.
- Ne pas lancer plusieurs opérations lourdes en même temps. Aucune commande Git, construction Android, `flutter run` ni redémarrage à chaud.

## Compte rendu

- **Terminé :** calcul pur du verdict des duels et des Grands directs, égalités sans gagnant, voix décisives, scellement AES-256-GCM et clé conservée séparément.
- Le résultat et ses effets requis sont conservés dans le paquet chiffré. Avant l’heure officielle, aucun résultat officiel en clair n’est écrit dans les tables de résultats ; la gloire, la progression des saisons et le passage du duel à « completed » ne sont pas appliqués.
- À la révélation, le coordinateur verrouille le verdict et applique, dans une seule transaction PostgreSQL, les résultats officiels, les effets de gloire, la progression de saison et la libération de la clé. Une erreur annule toutes ces écritures. La route de consultation et l’événement de révélation ne présentent que le résultat public, sans les données internes d’effets.
- Les Grands directs sont révélés au moment de vérité décidé par le serveur ; les duels du jour sont révélés à 21 h au Bénin. Les routes REST authentifiées permettent de récupérer l’état après reconnexion.
- **Vérifications :** `pnpm --filter @arene/api build` réussi ; `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test` réussi (**125 tests, 0 échec**). Le test PostgreSQL vérifie notamment qu’aucun résultat officiel ni changement d’état du duel n’est écrit avant la révélation.
- **À relire :** vérifier l’atomicité de la révélation et le comportement de resynchronisation REST avec les événements temps réel.
