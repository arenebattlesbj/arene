# B-011 — Grands directs branchés

- **Statut :** À relire
- **Outil prévu :** Copilot
- **Dépendances :** B-001c, B-002, B-006, B-007, B-008, B-009 et B-010 ; comptes vérifiés, moteur des batailles, verdict, gloire, saisons et portefeuille en place.
- **Fichiers proposés pour autorisation avant exécution :**
  - `apps/api/src/battle/` : intégration du fournisseur vidéo, gestion durable des directs, opérations de régie, reprise après redémarrage, cadeaux depuis l’inventaire, règles et tests directement concernés ;
  - `apps/api/src/wallet/wallet.service.ts` et `wallet.repository.ts` : opération publique permettant de débiter un cadeau de l’inventaire et d’appliquer son effet d’énergie dans la transaction fournie ; aucun SQL de portefeuille dans `battle` ;
  - `apps/api/migrations/015_grands_directs.sql` : nouvelles colonnes, tables, contraintes ou index indispensables au direct ; vérifier le prochain numéro disponible avant création et ne jamais modifier une migration existante ;
  - `apps/api/src/config.ts` et `.env.example` : réglages non secrets du fournisseur vidéo ; aucun secret réel dans le dépôt ;
  - `apps/api/src/app.module.ts` et `apps/api/src/app.module.test.ts` : uniquement si un nouveau module de direct ou de fournisseur est nécessaire, avec assertions OpenAPI ;
  - `apps/regie/src/app/` : parcours réel de régie des directs, dans les pages et routes API strictement nécessaires ; la régie reste réservée au personnel autorisé ;
  - **Autorisation du fondateur pour le test comparatif Agora/LiveKit :** `apps/mobile/agora_smoke/`, projet Flutter Android isolé du produit, son manifeste/verrou et son écran de test uniquement ; ne pas ajouter le SDK au manifeste de production ni modifier l’interface de l’application ;
  - tests unitaires, PostgreSQL, temps réel et OpenAPI directement liés aux changements ;
  - artefacts API générés par les commandes du projet si le contrat REST évolue ; ne jamais modifier manuellement les fichiers générés ;
  - `apps/api/package.json` et le verrou pnpm : uniquement après accord explicite du fondateur pour toute dépendance de fournisseur ;
  - aucun écran Flutter, aucun faux dépôt mobile, aucune migration existante, aucun changement de règle D-xxx, aucun changement du calcul des votes ou du verdict, aucune dépense cloud ni configuration de production sans accord.
- **À lire avant exécution :** `AGENTS.md` ; `docs/backend/plan.md` (sections 1, 2, 3, 5, 6 et 7) ; D-004, D-005, D-010, D-012, D-019, D-020, D-025 et D-034 dans `docs/decisions.md` ; `apps/api/src/battle/` ; `apps/api/src/wallet/` ; `packages/contracts/` ; `taches/B-006-duels-et-fil.md`, `taches/B-007-verdict.md` et `taches/B-010-portefeuille.md`.

## Objectif

Brancher le moteur de bataille aux vrais directs vidéo et à une régie opérationnelle, sans déplacer la source de vérité hors du serveur. Un direct doit rester gouverné par les transitions et l’horloge serveur ; le vote reste caché jusqu’au moment de vérité.

## Questions à confirmer avant l’implémentation

- **Fournisseur vidéo :** D-004 laisse Agora favori et LiveKit en lice, sans décision prise. Le fondateur doit choisir le fournisseur après un test adapté à l’architecture actuelle (Flutter, Android d’entrée de gamme et API). Ne pas intégrer un fournisseur par hypothèse.
- **SDK ou dépendance :** toute nouvelle dépendance nécessite l’accord explicite du fondateur avant modification des manifestes ou verrous.
- **Test Agora autorisé :** le fondateur autorise un SDK Agora et un banc d’essai mobile isolé dans `apps/mobile/agora_smoke/`, sans toucher à l’application de production. Il a configuré `AGORA_APP_ID` et `AGORA_APP_CERTIFICATE` hors du dépôt. Le certificat reste strictement côté serveur ; le prototype Flutter utilise seulement l’App ID et un jeton RTC temporaire fourni séparément.
- **Accès de production :** les identifiants, secrets, projets et réglages réels seront fournis hors du dépôt. Aucun test de production ou déploiement ne doit être prétendu sans accès et validation du fondateur.
- Si le choix du fournisseur ou le test requis n’est pas disponible, ne pas simuler un direct de production : noter le blocage et laisser la fiche en attente.

## Contenu attendu

### 1. Direct vidéo et droits d’accès

- Fournir une frontière d’adaptation propre au fournisseur choisi ; les règles de bataille restent indépendantes de son SDK et de son API.
- Émettre ou vérifier côté serveur les jetons et droits de diffusion nécessaires : créateurs, spectateurs et régie ne reçoivent que les accès correspondant à leur rôle et à la bataille.
- Les secrets du fournisseur restent côté serveur, viennent de l’environnement et ne sont ni journalisés ni retournés. Toute notification fournisseur doit être authentifiée avant traitement.
- Ne jamais faire confiance au client pour déclarer une bataille active, ouvrir ou fermer les votes, choisir un camp ou révéler un résultat.
- Prévoir les erreurs fournisseur, interruptions réseau, reconnexions et coupures de créateur avec des transitions contrôlées par les règles existantes ; aucune reprise ne doit ouvrir implicitement une manche ni prolonger un vote.

### 2. Régie opérationnelle

- Permettre au personnel autorisé de préparer et piloter le direct selon les commandes publiques du moteur : préparation, démarrage, manches, passages, ouverture et fermeture du vote, pause, reprise, rejeu, moments et fin.
- Authentifier et autoriser chaque commande côté serveur ; valider les entrées et documenter les routes, DTO et erreurs dans OpenAPI.
- Afficher uniquement les informations permises par D-010 : la régie peut suivre l’état opérationnel, mais aucune route ou trame destinée aux spectateurs ne révèle les votes avant le moment de vérité.
- Les événements officiels sont enregistrés avant diffusion, numérotés et resynchronisables ; les ticks d’énergie restent éphémères et ne remplacent pas le journal officiel.
- Ne pas ajouter de flux de validation éditoriale des campagnes ou publications, ni d’interface d’administration hors pilotage des directs.

### 3. Reprise durable

- Une bataille en cours ne doit pas être perdue silencieusement au redémarrage du serveur. Reconstituer l’état cohérent à partir des données persistées, ou fermer/mettre en pause explicitement selon une transition sûre et documentée.
- Les séquences d’événements, votes, présences requises, énergie et commandes de régie doivent rester cohérents à la reprise ; une commande rejouée ne produit pas un second effet.
- Aucune reprise ne doit révéler le résultat, réouvrir une fenêtre de vote expirée ou produire un état de victoire différent.

### 4. Envoi des cadeaux achetés

- Ajouter l’opération d’envoi depuis l’inventaire d’un membre vérifié vers son camp dans une bataille active.
- Le serveur valide l’utilisateur, la bataille, le camp, le cadeau et la clé d’idempotence. Le client ne fournit ni prix ni gain d’énergie faisant autorité.
- Le débit d’une unité d’inventaire, l’écriture du journal `gift_send`, l’enregistrement de l’événement et l’effet d’énergie sont atomiques dans la transaction fournie. Utiliser une opération publique de `wallet` et une opération publique de `battle`, sans lecture ou écriture SQL croisée et sans transaction imbriquée.
- Un retry avec la même clé et les mêmes paramètres renvoie le résultat initial ; réutiliser la clé avec des paramètres différents est refusé. Un échec ne débite rien et ne diffuse pas d’événement.
- L’effet se limite au soutien et à l’énergie de D-012. Il ne modifie jamais les votes, points, pronostics, gagnant, verdict ni récompenses de gloire.
- Ne pas inclure le cadeau gratuit sponsorisé « Applaudissements », les reversements aux créateurs ou la rémunération des cadeaux.

### 5. Frontières produit

- Respecter le règlement des Grands directs : trois manches, ordre des passages et fenêtres de vote contrôlés côté serveur, manche 3 à poids double, égalité traitée selon les règles existantes.
- Le vote reste caché jusqu’au moment de vérité (D-010). Seul le verdict fait foi selon B-007 et D-025 ; cadeau, énergie et fournisseur vidéo n’interviennent jamais dans son calcul.
- Les événements officiels déjà définis dans `packages/contracts` restent compatibles ; ne les modifier que si un besoin précis le justifie, avec tests et génération des artefacts concernés.
- Ne pas implémenter de nouvelle expérience mobile ni modifier les décisions. Signaler toute incompatibilité entre le fournisseur choisi et les règles existantes avant de la contourner.

## Vérification

- Construire l’API et exécuter les tests serveur avec PostgreSQL.
- Tester les transitions de bataille et de régie, les autorisations, les validations et les commandes répétées ou concurrentes.
- Tester les jetons d’accès du fournisseur avec un adaptateur simulé, les erreurs, les notifications non authentifiées, les expirations et l’absence de secrets dans les réponses et journaux.
- Tester la reprise après redémarrage à chaque frontière d’écriture pertinente, sans double événement, double débit, perte de vote ou révélation anticipée.
- Tester les cadeaux : inventaire suffisant et insuffisant, bataille inactive, mauvais camp, clé répétée ou réutilisée avec d’autres paramètres, rollbacks, cohérence du journal et de l’énergie, absence d’effet sur le vote et le verdict.
- Tester la dissimulation du vote dans les routes, événements et réponses d’erreur avant le moment de vérité.
- Vérifier migrations, OpenAPI et stabilité des générations API/contrats concernées.
- Ne lancer aucun paiement ou direct réel sans fournisseur configuré et accord du fondateur. Ne pas lancer plusieurs opérations lourdes à la fois. Aucune commande Git, construction Android, `flutter run` ni redémarrage à chaud.

## Compte rendu

- Fiche préparée à partir de B-011 dans `docs/backend/plan.md`, des règles existantes de `battle` et du périmètre de cadeau différé de B-010.
- Le fondateur a d’abord demandé de comparer Agora et LiveKit sur l’architecture Flutter ; après le test du prototype, il a retenu Agora pour B-011.
- Le fondateur autorise un banc d’essai Android Agora isolé dans `apps/mobile/agora_smoke/`. Il a configuré `AGORA_APP_ID` et `AGORA_APP_CERTIFICATE` hors du dépôt ; le certificat ne doit jamais être inclus dans Flutter.
- Prototype isolé créé avec `agora_rtc_engine` 6.6.4 et `permission_handler` 12.0.3. Il permet de rejoindre un canal comme créateur ou spectateur, affiche l’image locale/distante, l’état de connexion, le délai de première image et les statistiques de débit/pertes.
- L’App ID et un jeton RTC temporaire sont saisis dans le prototype ; aucun secret ou jeton n’est enregistré dans le code. L’UID saisi doit correspondre au jeton. L’essai réel demande deux appareils Android pour vérifier émission et réception.
- Vérifications : `flutter analyze` réussi ; `flutter test --concurrency=1` réussi (1 test).
- Pour préserver la mémoire quand l’émulateur tourne, la compilation du prototype limite maintenant Gradle à 1 Go de heap et un worker, désactive parallélisme et démon persistant, et compile Kotlin dans le processus Gradle. La compilation Android n’a pas été relancée par Copilot.
- Le fondateur a ensuite compilé et lancé le prototype dans l’émulateur : connexion Agora confirmée, délai d’environ 58 ms et émission d’environ 64 kb/s. La réception reste à zéro faute de second participant ; aucun test sur téléphone réel n’est consigné.
- Après que le fondateur a lancé le banc d’essai, Gradle a échoué car le module Agora conservait son `compileSdk` par défaut (API 31), malgré le `compileSdk` 35 de l’application. Une surcharge Gradle racine fixe maintenant aussi le `compileSdk` des plugins Android à 35 ; la cible Android et l’application principale ne changent pas.
- Pour réduire le pic mémoire et la taille installée sur l’émulateur : Gradle est limité à 1 Go et un worker, sans parallélisme ni démon persistant ; le prototype Android ne cible que l’ABI x86_64 de l’émulateur.
- Avec l’accord explicite du fondateur, `agora-token` a été ajouté à l’API et au verrou pnpm.
- Première intégration serveur : `POST /battles/{id}/video-token` exige un compte authentifié et vérifié ainsi qu’une bataille active. Seul le créateur vérifié de la bataille reçoit un droit de publication ; les autres reçoivent un rôle spectateur uniquement si `AGORA_AUDIENCE_AUTH_ENABLED=1`. Ce réglage reste désactivé par défaut, car Agora doit d’abord activer l’authentification des co-hôtes. Les jetons expirent après cinq minutes ; le certificat n’est pas inclus dans la réponse.
- Vérifications exécutées : `pnpm --filter @arene/api build` réussi ; tests ciblés Agora, autorisations et OpenAPI réussis (7 tests).
- L’ajout de dépendance a signalé `ERR_PNPM_IGNORED_BUILDS` à cause des scripts de dépendances déjà bloqués par le dépôt ; aucune permission de script n’a été accordée. Le paquet était néanmoins installé localement et le build ainsi que les tests ciblés ont réussi.
- D-004 reste « Proposée » et `docs/ce-qui-est-decide.md` indique encore « À tester en Flutter ». Ils n’ont pas été modifiés, car ils sont hors des fichiers autorisés ; le choix explicite du fondateur pour B-011 est consigné ici.
- Reprise sûre : au redémarrage, les batailles `PREPARATION` ou `LIVE` sont interrompues avec un événement officiel persistant ; aucune manche ni fenêtre de vote ne reprend automatiquement.
- Régie : liste opérationnelle des batailles sans compte de votes et parcours de pilotage branché sur les commandes serveur. `pnpm --filter @arene/regie typecheck` a réussi lors de la vérification précédente.
- Cadeaux : `POST /battles/{id}/gifts/send` exige un compte authentifié et vérifié ; le client ne fournit que le cadeau, le camp et la clé d’idempotence. Le serveur lit le pseudo, le catalogue et le gain d’énergie. Le portefeuille consomme une unité, écrit `gift_send` sans second débit de crédits, et le module bataille enregistre événement officiel, énergie et supporters dans la même transaction PostgreSQL. Un retry identique renvoie le reçu initial ; la clé réutilisée avec d’autres paramètres est refusée.
- La migration 015 permet les écritures `gift_send` à delta et montant FCFA nuls et crée un registre d’envoi idempotent en ajout seul. Aucun contrat d’événement partagé n’a changé.
- Vérifications finales : `pnpm --filter @arene/api build` réussi via le script de test ; `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test` réussi contre PostgreSQL (142 tests réussis, 0 échec). Les scénarios couvrent la concurrence, les retries, le mauvais camp, l’inventaire insuffisant, une bataille inactive et le rollback complet. Le test OpenAPI vérifie la route, son authentification, ses DTO et ses erreurs.
- Restent à valider par le fondateur : réception vidéo avec un second appareil et sur téléphone réel ; activation Agora de l’authentification des spectateurs après confirmation du fournisseur. Aucun direct de production n’a été lancé et `AGORA_AUDIENCE_AUTH_ENABLED` reste désactivé. D-004 et `docs/ce-qui-est-decide.md` restent inchangés, conformément au périmètre autorisé.
- **B-011 est à relire.** Les vérifications locales réalisables sont terminées ; les validations Agora réelles restent explicitement ouvertes.
