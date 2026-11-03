# V-003 — Parcours du direct depuis l’accueil

- **Statut :** Remplacée (3 novembre 2026) : la partie serveur est B-018 ; la partie mobile viendra dans sa propre fiche. Les règles de cette fiche restent la référence.
- **Type :** Diagnostic et préparation fonctionnelle
- **Fichiers autorisés :**
  - En lecture seule : [AGENTS.md](../AGENTS.md), [ce-qui-est-decide.md](../docs/ce-qui-est-decide.md), [V-002-diagnostic-echecs-flutter.md](V-002-diagnostic-echecs-flutter.md), [F-032-direct-mobile-serveur.md](F-032-direct-mobile-serveur.md), les fichiers listés ci-dessous et les contrats/API strictement nécessaires pour suivre la découverte et l’ouverture d’un direct.
  - Fichiers applicatifs à examiner en lecture seule : `apps/mobile/lib/features/home/presentation/home_page.dart`, `apps/mobile/lib/features/duels/data/feed_repository.dart`, `apps/mobile/lib/features/duels/data/api_duel_repository.dart`, `apps/mobile/lib/features/live/data/live_repository.dart`, `apps/mobile/lib/features/live/data/api_live_repository.dart`, `apps/mobile/lib/features/live/presentation/live_page.dart`, `apps/mobile/lib/app/router.dart`, `apps/api/src/feed/feed.controller.ts`, `apps/api/src/feed/feed.service.ts`, `apps/api/src/feed/feed.ts`, `apps/api/src/battle/battles.controller.ts`, `apps/api/src/battle/battles.service.ts`, `apps/api/src/battle/battle.repository.ts`, `apps/api/src/battle/battles.gateway.ts` et les tests associés.
  - En écriture : cette fiche uniquement, pour son statut et son compte rendu.
  - Aucun autre fichier ne doit être créé ou modifié. Si une évolution de contrat ou de l’API est nécessaire, la signaler et demander une fiche séparée.

## Contexte et décision validée

L’accueil doit refléter l’état confirmé par le serveur :

- si un direct est actif, afficher **« Rejoindre le direct »** et ouvrir ce direct ;
- si aucun direct actif n’est confirmé, afficher **« Aucun grand direct en cours »** ;
- une erreur, une indisponibilité ou l’absence de données ne prouve jamais qu’un direct est actif.

Le serveur reste la source de vérité. Aucun identifiant, statut ou direct actif ne peut être inventé par le client.

## Problème observé dans V-002

Les tests expriment actuellement des comportements contradictoires :

- `apps/mobile/test/live_test.dart` — « le lien de l’accueil ouvre le grand direct » cherche « Rejoindre » puis attend l’écran live ;
- `apps/mobile/test/feed_test.dart` — « Stories chargent leurs données, le grand direct reste indisponible » attend au contraire l’indisponibilité et l’absence de « Rejoindre », même avec un élément live dans le faux fil ;
- `apps/mobile/test/duels_golden_test.dart` — le Golden de l’accueil montre une différence importante liée notamment à l’état fixe « Grand direct indisponible ».

L’accueil rend actuellement `_LiveBanner` dans son en-tête et pour les éléments `FeedItemType.live` ; ce widget présente toujours un état indisponible. Le `FeedService` consulté compose le fil à partir des duels, publications et sponsors, sans source live. La réponse du contrôleur de batailles `GET /battles` est réservée à la régie. Le dépôt live mobile, lui, rejoint un direct à partir d’un identifiant connu ; `battle:join` valide côté serveur que la bataille existe. Il reste donc à établir quelle source publique peut confirmer un direct actif et fournir son identifiant au mobile.

## Analyse demandée

Documenter, avec les fichiers et éléments de preuve observés :

1. **Découverte côté serveur**
   - Quelle API ou donnée serveur peut attester qu’un direct est actuellement actif ?
   - Le statut disponible distingue-t-il les états actifs, terminés, interrompus, en préparation et indisponibles ?
   - Le flux du fil contient-il réellement une entrée live produite par le serveur ? Si oui, quel est le schéma exact de son contenu ?
   - Si aucune source publique fiable n’existe, l’indiquer explicitement et préciser qu’une évolution API/contrat, dans une fiche séparée, peut être nécessaire.
2. **Identité et validité**
   - Quel identifiant de bataille est transmis au mobile, et par quelle réponse serveur ?
   - Comment vérifier qu’il correspond toujours à un direct actif au moment où l’utilisateur appuie ?
   - Que retourne le serveur si le direct se termine, est interrompu ou devient inaccessible entre l’affichage du bouton et son activation ?
3. **Récupération et actualisation Flutter**
   - Où l’état du direct doit-il être chargé, rafraîchi et invalidé (chargement initial, actualisation du fil, retour de navigation, reconnexion) ?
   - Comment différencier explicitement actif, aucun direct, chargement, erreur et données invalides, sans transformer une erreur en absence confirmée ou en état actif ?
4. **Présentation et navigation**
   - Quel emplacement de l’accueil porte le bouton et l’état vide ?
   - Comment relier le bouton à `/direct/:id` avec l’identifiant réellement reçu du serveur ?
   - Comment gérer un refus ou une fin de direct au moment de rejoindre, sans laisser l’utilisateur dans un direct fantôme ?
5. **Tests et cohérence**
   - Examiner les tests cités ci-dessus et tous les autres tests directement concernés par `_LiveBanner`, les éléments live du fil et la route `/direct/:id`.
   - Définir des faux dépôts qui simulent uniquement des réponses serveur explicites ; ne pas leur faire fabriquer un direct actif par défaut.
   - Réconcilier les tests du fil, du parcours d’accueil et du grand direct afin qu’ils expriment la même règle pour actif, absent et indisponible.
   - Préciser quels scénarios nécessiteront des tests ciblés lors d’une future fiche d’implémentation. Ne pas les lancer dans cette tâche.

## Comportement attendu et critères à documenter

Les conclusions et la future stratégie de vérification doivent couvrir chacun des cas suivants :

1. **Direct actif confirmé :** le bouton « Rejoindre le direct » est visible ; son activation ouvre le direct correspondant à l’identifiant reçu du serveur.
2. **Aucun direct actif confirmé :** afficher « Aucun grand direct en cours » et ne proposer aucun accès à une bataille inexistante.
3. **Chargement ou erreur :** afficher un état de chargement ou une erreur explicite ; ne jamais présenter un faux état actif ni assimiler une erreur à une absence certaine.
4. **Direct terminé ou devenu indisponible :** l’accès ne doit pas conduire à un direct qui n’est plus actif ; le refus serveur est présenté clairement et l’état est actualisé.
5. **Cohérence des tests :** les tests du fil et ceux du direct vérifient les mêmes règles et couvrent les états actif, absent et en erreur.
6. **Autorité serveur :** aucune donnée locale, valeur de démonstration ou décision du client ne peut créer artificiellement un direct actif ou remplacer son identifiant.

## Risques et dépendances

- **Dépendance API/contrat :** si la source de découverte active n’est pas publique ou si elle ne transmet pas un identifiant exploitable, arrêter la préparation de la solution Flutter et recommander une fiche API/contrat dédiée. Ne pas modifier ici l’API, les contrats ou les migrations.
- **Course avec la fin du direct :** le direct peut changer d’état après l’affichage ; seule une confirmation serveur au moment de rejoindre peut prévenir une navigation vers un événement terminé.
- **Confusion des états :** absence, erreur réseau, donnée invalide et statut terminé doivent rester distincts.
- **Régression de tests :** ne pas supprimer la couverture de l’état indisponible pour faire passer le test qui attend un accès fonctionnel.
- **Données factices :** un faux dépôt doit refléter le statut et l’identifiant fournis explicitement, pas remplir silencieusement les valeurs manquantes.

## Hors périmètre et limites

- Aucun code applicatif, test, Golden, contrat ou migration ne doit être modifié.
- Ne supprimer ni modifier aucune des 132 images de diagnostic générées après V-001.
- Ne lancer aucun test, analyse, build, migration, service distant ou serveur.
- Ne lire aucun secret et ne modifier aucun autre fichier que cette fiche.
- Ne commencer aucune implémentation. Une future fiche de correction devra être autorisée séparément et lister précisément les fichiers concernés.

## Livrable attendu

Un compte rendu concis dans cette fiche qui :

- identifie les sources serveur réellement disponibles ou confirme leur absence ;
- décrit les flux de découverte, d’actualisation, de validation de l’identifiant et de navigation ;
- recense les états à afficher et les réponses aux courses/erreurs ;
- cite les tests concernés et propose une suite cohérente de scénarios de vérification ;
- indique les informations manquantes et recommande, si nécessaire, une fiche API séparée avant tout travail Flutter.

## Compte rendu

- Fiche préparée à partir de `AGENTS.md`, `docs/ce-qui-est-decide.md`, `taches/README.md`, `taches/INDEX.md`, V-002 et des sources actuelles du fil, de l’accueil, du direct et de l’API.
- Points techniques déjà identifiés : l’accueil affiche un bandeau live indisponible fixe ; le service du fil consulté n’inclut pas de source de batailles live ; l’endpoint de liste des batailles est réservé à la régie ; le transport Socket.IO du direct requiert un identifiant explicite et le serveur confirme l’existence de la bataille lors de `battle:join`.
- Information encore à établir pendant l’exécution de cette fiche : si une autre source publique ou un contenu live serveur fournit actuellement un statut actif et l’identifiant de bataille au client. Si aucune n’existe, une fiche API/contrat dédiée est à demander avant l’implémentation mobile.
- Aucun code applicatif, test, Golden, contrat, migration ou diagnostic n’a été modifié ; aucune vérification automatisée ni aucun service n’a été lancé.
