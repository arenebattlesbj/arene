# A-003 — Audit complet de l’état du projet

- **Statut :** À relire
- **Objectif :** produire pour le fondateur un audit factuel de l’état actuel d’Arène, sans corriger ni modifier le projet.
- **Fichiers autorisés :**
  - En lecture seule : tous les fichiers suivis du dépôt nécessaires à l’audit, notamment `apps/api/`, `apps/mobile/`, `apps/regie/`, `packages/contracts/`, `docs/`, `taches/`, `art/` et `__Maquette__/`.
  - En lecture seule : les manifestes, configurations, migrations, tests, scripts, fichiers de déploiement et documentation du dépôt.
  - Interdits de lecture et de reproduction : secrets, valeurs de `.env`, identifiants Firebase privés ou jetons. Ne pas interroger de services ou bases distants.
  - En lecture/écriture : cette fiche uniquement pour son statut et son compte rendu.
  - Aucune modification, suppression, création ou migration d’autre fichier ; aucun test, build ou commande de déploiement n’est nécessaire à cet audit statique.

## Périmètre du rapport

Examiner l’architecture, les fonctionnalités réellement présentes, les parcours duels et votes, cadeaux et paiements, l’expérience mobile/web, le backend, la base, la sécurité, les lacunes et les priorités de finalisation. Distinguer preuves de code, tests, simulations, intégrations configurées et éléments non vérifiés. Ne jamais présenter l’existence d’un écran comme preuve d’un service opérationnel.

## Compte rendu

Audit statique terminé. Aucun fichier du projet autre que cette fiche n’a été modifié. Aucun test, build, migration, appel distant ou examen de secret n’a été effectué.

- Monorepo pnpm : API NestJS/PostgreSQL/Socket.IO, application Flutter, régie Next.js/React et contrats TypeScript/Dart générés. Les 17 migrations décrivent comptes, profils, médias, publications, duels, directs, verdicts, portefeuille, notifications, défis/saisons et modération.
- Les duels quotidiens possèdent des validations serveur, des contraintes SQL contre les votes répétés, une tendance masquée avant le vote du membre et un verdict prévu à 21 h (Bénin). Les grands directs ont aussi des règles serveur et un journal d’événements séquencé, mais leur état opérationnel n’est pas repris après redémarrage.
- Blocage du vote des grands directs depuis le mobile : l’API exige l’événement `battle:watching` pour chacun des deux passages ; le client Flutter inspecté ne l’émet pas et affiche une surface vidéo indisponible. Le vote de direct n’est donc pas démontré comme utilisable de bout en bout.
- Authentification, profils/suivis, publications, commentaires, réactions, médias, défis/camps, notifications et plusieurs parcours serveur existent. Certaines intégrations dépendent de services externes/configuration et n’ont pas été validées en exécution.
- Le portefeuille Flutter utilise toujours `FakeWalletRepository`, malgré les routes serveur de portefeuille et de vérification Google Play. Aucune intégration Mobile Money ni achat Flutter réel n’a été constaté.
- Recherche, saisons/classements, communautés générales et aide restent absents ou en démonstration côté mobile ; les saisons ont des routes serveur ciblées, sans liste mobile. La régie présente des pages de pilotage de directs et campagnes, mais pas de file visible de modération. Les campagnes actives ne constituent pas une validation éditoriale.
- Limite de sécurité distribuée : le compteur des échecs de connexion par identifiant est conservé dans une map en mémoire de l’instance ; le garde Redis limite aussi les requêtes par adresse, mais le verrou d’identifiant ne persiste pas entre instances/redémarrages.
- Tests présents repérés : 34 fichiers API et 41 fichiers Flutter. Ils n’ont pas été lancés ; aucune conclusion n’est tirée sur l’état de compilation ni sur le déploiement, les clés d’intégration ou le comportement sur téléphone.
- Le compte rendu détaillé et les priorités sont remis dans la réponse à l’utilisateur, sans créer de rapport séparé.
