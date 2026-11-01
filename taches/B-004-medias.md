# B-004 — Médias, envoi direct et traitement

- **Statut :** En cours (Copilot)
- **Outil :** Copilot
- **Dépendances :** B-003 ; le fondateur a retenu des offres gratuites pour les essais du MVP. Les choix payants de production seront analysés avant le lancement officiel.
- **Fichiers autorisés :**
  - `apps/api/src/media/` : règles pures, service, dépôt SQL, contrôleur, module et traitement des états média ;
  - `apps/api/src/media/worker.ts` (ou un point d’entrée ouvrier équivalent dans `apps/api/src/media/`) : traitement asynchrone des médias ;
  - `apps/api/migrations/006_medias.sql` : nouvelles tables et index, sans modifier les migrations existantes ;
  - `apps/api/src/app.module.ts`, `apps/api/src/config.ts` et `.env.example` : branchement du module et configuration sans secret réel ;
  - `apps/api/package.json` et le fichier de verrouillage pnpm : seulement après accord explicite sur les dépendances nécessaires (file de tâches, SDK de stockage) ;
  - les tests unitaires, PostgreSQL, worker et OpenAPI directement liés au module ;
  - `apps/api/openapi.json` et `apps/mobile/lib/core/network/generated/` : artefacts générés par la commande existante si le contrat REST évolue ;
  - toute configuration de déploiement, Docker ou infrastructure : uniquement après décision explicite du fondateur sur le fournisseur et autorisation des fichiers concernés.
- **À lire avant exécution :** `AGENTS.md` ; `docs/backend/plan.md` (sections 1, 2, 3, 5, 6 et 7) ; D-031 et D-034 dans `docs/decisions.md` ; `docs/architecture.md` (modules, médias et robustesse) ; `apps/api/src/battle/` comme modèle.

## Objectif

Permettre à l’application d’envoyer directement les photos et vidéos vers le stockage objet choisi, avec des URL signées émises par le serveur. Après confirmation d’envoi, un ouvrier serveur traite le média et le soumet à la modération avant qu’il puisse être utilisé dans une publication.

Le serveur reste la source de vérité des propriétaires, des états, des autorisations et de la disponibilité des fichiers. Les vidéos ne transitent pas par l’API NestJS.

## Contenu attendu

### 1. Modèle et cycle de vie

- Créer une migration numérotée pour les métadonnées des médias, leurs propriétaires, les clés d’objets et les états de traitement ; ne stocker ni fichier ni URL signée en base.
- Définir et tester les transitions d’état nécessaires au flux prévu par l’architecture : envoi, traitement/vérification, prêt ou refusé. Une erreur technique ne doit jamais rendre un média publiable.
- Rendre les opérations de création, confirmation d’envoi et mise en file idempotentes ; empêcher un utilisateur d’accéder aux médias d’un autre.
- Ne pas ajouter les tables ou routes des publications, commentaires, J’aime ou stories, qui relèvent de B-005.

### 2. Envoi direct et accès aux fichiers

- Fournir une route authentifiée qui crée un média et retourne une URL signée à durée limitée, limitée à un objet précis et à son propriétaire.
- Fournir une route authentifiée de confirmation d’envoi ; vérifier côté serveur l’existence et les métadonnées réelles de l’objet avant toute mise en traitement.
- Valider formats, tailles, durées et dimensions à partir de limites confirmées avant l’exécution ; ne jamais faire confiance au seul nom de fichier ou au `Content-Type` fourni par le téléphone.
- Éviter les clés prévisibles, les chemins arbitraires, les accès publics aux médias non validés et toute fuite de secret de stockage.
- Utiliser un stockage objet compatible S3 et un CDN conformément à D-034 ; isoler leur configuration derrière des interfaces afin de pouvoir changer de fournisseur sans modifier les règles métier.

### 3. Traitement asynchrone et modération

- Mettre les traitements dans un ouvrier séparé du processus HTTP, réutilisant le code du serveur ; utiliser la file de tâches décidée pour le projet.
- Transcoder les vidéos courtes en 360p, 540p et 720p selon l’architecture, produire les vignettes et un aperçu flou ; compresser les photos et produire leur aperçu flou.
- Vérifier les fichiers par leur contenu, gérer les formats invalides et interrompre proprement les traitements en erreur, sans état « prêt » de repli.
- Respecter une étape de modération avant la mise à disposition dans l’application. La politique de décision (automatique, humaine ou combinaison) et le comportement en cas d’indisponibilité doivent être confirmés avant l’exécution ; aucune publication ne contourne cette étape.
- Rendre le traitement rejouable et idempotent ; limiter les ressources et la durée d’exécution selon les limites qui auront été décidées.

### 4. Contrat et intégration

- Documenter avec OpenAPI les routes d’initialisation, de confirmation et de consultation d’état, leurs droits, DTO, réponses et erreurs.
- Régénérer le client Dart avec `pnpm --filter @arene/api openapi:generate` ; ne jamais modifier manuellement le client généré.
- Ne pas modifier les écrans Flutter ni les dépôts de publication : leur branchement et la création des publications restent dans les fiches front/backend correspondantes.

### 5. Garde-fous

- Garder le SQL paramétré dans le repository, l’orchestration dans le service et les règles pures dans des fonctions testées.
- Ne pas ajouter de secret, de compte fournisseur, de ressource cloud ni de coût récurrent. Le fondateur fournit et configure les identifiants hors du dépôt.
- Ne pas changer les décisions D-xxx. Ne jamais rendre un média visible avant le traitement et la modération requis.
- Ne modifier que les fichiers autorisés ci-dessus et cette fiche pour son statut et son compte rendu.

## Décisions du fondateur requises avant exécution

### Choix provisoires autorisés pour les essais MVP

- **Base PostgreSQL :** Neon, projet de test en région Frankfurt (`aws-eu-central-1`), offre gratuite. Le choix de production reste ouvert ; la région d’un projet ne pouvant être changée, ne pas réutiliser ce projet comme base de production sans décision spécifique.
- **Redis :** Upstash, offre gratuite, dans une région européenne proche de la base si elle est disponible.
- **Stockage objet :** Cloudflare R2, compartiment de test privé, offre gratuite. Ne pas rendre les originaux ou médias en attente de modération publiquement accessibles. Le CDN et la diffusion des médias approuvés seront validés sans assouplir cette règle.
- **API et ouvrier FFmpeg :** exécution locale pour les essais, sans ressource de calcul cloud payante.
- Ces choix ne sont ni un engagement de production ni une décision d’hébergement définitive. Les quotas, le coût au-delà des quotas, la région des objets, la résidence des données, les sauvegardes et la disponibilité devront être comparés avant le lancement officiel.

### À décider avant de commencer l’implémentation

1. **Limites d’envoi :** formats, taille maximale, durée vidéo maximale, rétention des originaux et des médias refusés.
2. **Modération :** décision automatique ou humaine, critères de validation et procédure de panne.
3. **Traitement :** formats de sortie et ressources réservées à FFmpeg ; confirmer si les trois résolutions prévues dans l’architecture sont requises dès le MVP.
4. **Dépendances et déploiement :** approuver les bibliothèques nécessaires et autoriser séparément toute modification Docker/IaC.

## Vérification

- Construire l’API et lancer tous les tests serveur contre PostgreSQL.
- Tester les droits d’accès, les URLs signées expirées ou limitées, la confirmation répétée, les objets absents ou falsifiés et les changements d’état.
- Tester les traitements photo/vidéo, les formats rejetés, les vignettes et aperçus flous, l’idempotence de la file et les pannes de stockage/ouvrier.
- Vérifier que les fichiers non modérés, refusés ou en erreur ne sont jamais servis comme médias prêts.
- Vérifier le contrat OpenAPI ; générer le client Dart deux fois et confirmer que la seconde génération n’ajoute aucun changement.
- Tester une restauration/sauvegarde selon la procédure retenue avant un déploiement réel. Ne pas créer de ressource cloud ni exposer de clé pendant les tests.
- Ne pas lancer plusieurs opérations lourdes en même temps. Aucune commande Git, construction Android, `flutter run` ni redémarrage à chaud.

## Compte rendu

- **Implémentation :** envoi signé, confirmation idempotente, vérification du média réel, traitement FFmpeg, file de tâches, modération manuelle et accès privé.
- **Corrections après tests :** aperçu vidéo FFmpeg (rayon de flou compatible), correspondance exacte du type MIME déclaré et détecté, documentation du header `idempotency-key`, réponses HTTP 200 explicites pour confirmation/modération. La migration 006 vérifie désormais les variantes JSONB sans fonction PostgreSQL inexistante.
- **Vérifications :** `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test` — 77 tests réussis, aucun échec. `pnpm --filter @arene/api openapi:generate` exécuté deux fois après les changements ; le second passage de `build_runner` n’a généré aucune sortie supplémentaire. Le contrat documente le header d’idempotence et les réponses 200.
- **Limites restantes :** le test dédié Redis n’a pas été exécuté (`REDIS_URL_TEST` absent). La génération OpenAPI se termine correctement mais journalise l’indisponibilité de Redis local (`127.0.0.1:6379`). Le stockage réel R2/les URL signées du fournisseur et le worker avec Redis ne sont pas validés avec des identifiants réels ; aucun service cloud n’a été créé.
- **Base :** `database.ts` n’a pas été modifié ; le blocage PostgreSQL venait de la migration 006 autorisée par la fiche.
- **MVP :** aucune étape n’a été cochée ; proposer la validation après relecture et test du stockage/Redis configurés.

### Relecture Copilot et corrections autorisées

- **Reprise du worker :** ajout d’un bail PostgreSQL avec jeton, renouvellement pendant le traitement et reprise après expiration ; une nouvelle migration `008_media_processing_recovery.sql` a été autorisée par le fondateur. Test PostgreSQL ajouté pour la reprise et le refus d’un ancien bail.
- **Ressources image :** les photos de plus de 4 096 px sur un côté sont rejetées après le probe et avant le décodage FFmpeg ; test de limite ajouté.
- **Rétention décidée par le fondateur :** après approbation, seul l’original privé est supprimé ; les variantes utilisées dans l’application restent. Les originaux et variantes des contenus refusés sont conservés 24 h puis purgés.
- **Modération :** la régie reçoit le type média et une URL privée vers l’image traitée ou la vidéo 360p, au lieu de l’aperçu flouté de 48 px ; test PostgreSQL ajouté.
- **Vérifications relancées :** `DATABASE_URL_TEST` configurée localement, `pnpm --filter @arene/api test` — 87 tests réussis, 0 échec, tests PostgreSQL inclus.
- **Contrat :** `openapi:export` a terminé avec succès et OpenAPI expose le type du média et la limite de dimension. `openapi:generate` a produit le modèle Dart mis à jour mais s’est terminé en échec au `build_runner` : le DTO généré `story_reaction_dto.dart`, lié au contrat B-005, contient des identifiants d’enum emoji invalides. Ce problème indépendant de B-004 n’a pas été modifié. Redis local indisponible est également journalisé, sans empêcher les tests serveur.
- Le stockage S3 réel n’a pas été testé avec des identifiants ; les tests utilisent le stockage mémoire. Aucun redémarrage Flutter n’a été lancé, conformément aux règles du projet.

### Vérification complémentaire Copilot (30 octobre 2026)

- Relecture du cycle de vie, de l’envoi signé, de la vérification FFprobe/FFmpeg, de la file BullMQ, du worker, des baux de reprise, de la modération et de la rétention : les chemins inspectés ne rendent pas un média `ready` avant une décision de modération.
- `DATABASE_URL_TEST= pnpm --filter @arene/api test` : build réussi, 59 tests réussis, aucun échec. Les tests PostgreSQL ont été ignorés car `DATABASE_URL_TEST` était absent ; cette exécution ne remplace donc pas les tests d’intégration en base.
- Aucun écran Flutter ni dépôt Flutter n’a été modifié dans cette vérification.
- Point à confirmer avant production : les fichiers examinés génèrent des URL de lecture signées directement depuis le stockage S3-compatible ; le CDN prévu par D-034 n’est pas configuré dans le périmètre actuellement inspecté. Le stockage R2 réel et les URLs signées fournisseur restent non testés.
- Aucun changement de code B-004 n’a été requis pendant cette relecture. Statut laissé à « À relire » pour la validation de Claude et du fondateur.
