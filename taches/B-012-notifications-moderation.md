# B-012 — Notifications, modération et protection des membres

- **Statut :** À relire
- **Outil prévu :** Copilot
- **Dépendances :** B-001c, B-003, B-004, B-005 et B-006 ; contrats publics et règles des modules concernés stabilisés avant branchement.
- **Fichiers proposés pour autorisation avant exécution :**
  - `apps/api/src/notifications/` : règles pures, service, repository, contrôleur, module, adaptateurs push et tests ;
  - `apps/api/src/moderation/` : règles pures, service, repository, contrôleur, module et tests des signalements, blocages et décisions de modération ;
  - `apps/api/migrations/016_notifications_moderation.sql` : nouvelles tables, index et contraintes uniquement ; vérifier le prochain numéro disponible avant création et ne jamais modifier une migration existante ;
  - `apps/api/src/app.module.ts` et `apps/api/src/app.module.test.ts` : branchement des modules et assertions OpenAPI ;
  - `apps/api/src/config.ts` et `.env.example` : réglages non secrets du fournisseur push, sans identifiant ni secret réel ;
  - `apps/api/src/posts/`, `apps/api/src/media/`, `apps/api/src/profiles/`, `apps/api/src/feed/` et `apps/api/src/duels/` : intégration par leurs services publics pour filtrer les contenus bloqués, publier les événements nécessaires et réutiliser les parcours de modération existants ; aucune lecture SQL croisée ;
  - `apps/api/src/auth/` : uniquement si nécessaire pour enregistrer de façon sûre les appareils et leurs jetons push via son service public ;
  - `packages/contracts/src/schema.ts` et les artefacts générés par les commandes du projet, uniquement si un événement Socket.IO de notification est nécessaire ; ne jamais modifier manuellement les fichiers générés ;
  - `apps/api/openapi.json` et `apps/mobile/lib/core/network/generated/` : uniquement les artefacts générés par `pnpm --filter @arene/api openapi:generate` si le contrat REST évolue ;
  - tests unitaires, PostgreSQL, OpenAPI et temps réel directement liés aux changements ;
  - `apps/api/package.json` et le verrou pnpm : seulement après accord explicite pour toute nouvelle dépendance, notamment un SDK Firebase ;
  - aucune interface Flutter, aucune interface de régie, aucun secret, déploiement, ressource cloud ou changement de décision D-xxx sans accord séparé.
- **À lire avant exécution :** `AGENTS.md` ; `docs/backend/plan.md` (sections 1, 2, 3, 5, 6 et 7) ; D-013, D-028 et D-034 dans `docs/decisions.md` ; `apps/api/src/auth/`, `apps/api/src/posts/`, `apps/api/src/media/`, `apps/api/src/profiles/`, `apps/api/src/feed/` et les gardes de régie.

## Objectif

Fournir au serveur les notifications enregistrées et les notifications push, ainsi qu’un socle de signalement, blocage et audit de modération. Le serveur décide des destinataires, des autorisations, des états et des conséquences. Les notifications ne doivent ni pousser à acheter ni créer de fausse urgence.

Cette fiche complète les parcours de modération déjà présents : les médias ont une prévisualisation et une décision de modération ; les publications, stories et commentaires ont une file et des opérations de modération. Elle ne les remplace pas et ne doit pas créer une seconde file concurrente. La table `security_audit` existante reste inchangée et continue de couvrir les événements de sécurité du compte.

## Contenu attendu

### 1. Notifications enregistrées et push

- Ajouter un module `notifications` avec une boîte de réception paginée, une lecture individuelle ou en lot, et des préférences par catégorie.
- Enregistrer et révoquer les jetons push liés à un utilisateur et à un appareil authentifié ; protéger les jetons comme des secrets : jamais dans les réponses de lecture, les journaux ou les erreurs.
- Définir un contrat de notification typé et limité aux informations nécessaires. Le contenu d’une notification ne révèle jamais un vote secret, une tendance avant le vote personnel, un résultat avant sa révélation, ni un contenu auquel son destinataire n’a plus accès.
- Émettre les notifications par les services publics des domaines concernés, sans accès direct à leurs tables. Couvrir les événements confirmés par le fondateur avant implémentation ; ne pas inventer de notification pour un événement non disponible.
- Isoler l’envoi FCM derrière un adaptateur. Une panne push ne supprime pas la notification enregistrée ; prévoir des tentatives contrôlées et une désactivation explicite d’un jeton déclaré invalide, sans succès simulé ni erreur silencieuse.
- Respecter les préférences et la révocation des appareils. Les notifications sensibles ne doivent pas inclure de secret ni de donnée personnelle non nécessaire.
- Ne pas ajouter de compte à rebours, de pression commerciale, de promotion de paiement ou de notification qui coupe un direct ou une cérémonie.

### 2. Signalements et blocages

- Permettre à un membre authentifié de signaler un contenu ou un compte avec une catégorie validée et un commentaire facultatif borné ; empêcher les signalements répétés identiques de créer des doublons non maîtrisés.
- Réserver la consultation et le traitement des signalements aux rôles de modération autorisés ; documenter les routes, les DTO, les états et les erreurs dans OpenAPI.
- Permettre de bloquer et débloquer un compte. Le blocage ne supprime ni ne modifie les voix, les reçus, les verdicts, les journaux comptables ou les événements officiels.
- Exposer une opération publique de vérification des blocages et l’utiliser dans les lectures et interactions pertinentes, notamment fil, publications, commentaires, profils et actions sociales, sans requêtes SQL entre modules.
- Définir le comportement précis des blocages réciproques, des contenus déjà ouverts, des duels et des notifications avant de l’implémenter ; ne pas déduire une règle produit absente des décisions.
- Un signalement n’entraîne pas automatiquement une sanction ni une suppression. Les mesures nécessitent une décision de modération explicite et traçable.

### 3. Modération et journal d’audit

- Réutiliser les files et décisions de modération existantes de `media` et `posts` ; ajouter seulement les opérations transversales nécessaires aux signalements, aux blocages et au suivi des décisions.
- Enregistrer les décisions sensibles dans un journal d’audit en ajout seul : auteur de l’action, type de cible, identifiant, décision, motif, date serveur et identifiant de corrélation. Ne pas copier le contenu complet du média ou de la publication dans le journal.
- Contrôler chaque action côté serveur par rôle et vérifier l’état courant de la cible. Une requête répétée ou concurrente ne doit pas appliquer deux fois une sanction ou notifier deux fois le membre.
- Prévoir une voie d’appel ou de contestation seulement si le fondateur en confirme les règles et le périmètre ; sinon, noter explicitement que ce parcours n’est pas couvert par la fiche.
- Ne jamais permettre à une action de modération de réécrire un vote, un résultat, un reçu financier ou un événement officiel.

### 4. Données et contrat

- Créer des tables idempotentes pour les notifications, jetons push, préférences, signalements, blocages, décisions et audit de modération, avec clés étrangères, contraintes d’unicité et index adaptés.
- Garder les journaux d’audit en ajout seul ; les notifications peuvent être marquées lues, mais leur contenu et leur destinataire ne sont pas modifiables par le client.
- Décrire les routes, schémas, rôles, curseurs, erreurs et règles de confidentialité dans OpenAPI. Générer le client Dart si le contrat REST évolue ; ne pas modifier le client à la main.
- N’ajouter un événement Socket.IO que si le contrat temps réel existant l’exige, avec génération et validation des artefacts concernés.
- Utiliser des requêtes SQL paramétrées, des transactions pour les effets atomiques et des règles pures testées.

## Décisions du fondateur requises avant exécution

- Confirmer le fournisseur FCM, le mode de développement/test et la disponibilité des identifiants hors du dépôt. Aucun envoi réel ni déploiement ne sera effectué sans confirmation.
- Autoriser explicitement toute nouvelle dépendance nécessaire à l’adaptateur FCM.
- Définir les catégories de signalement, les rôles autorisés à modérer, les états et les décisions disponibles, ainsi que l’existence ou non d’un parcours d’appel.
- Confirmer le comportement des blocages dans les duels, les directs, les contenus déjà ouverts et les notifications.
- Confirmer la liste des événements qui produisent une notification et les informations visibles dans leur texte.
- Faire relire et valider les dépendances B-004, B-005 et B-006 et stabiliser leurs contrats publics avant leur intégration transversale.

## Vérification

- Construire l’API et exécuter les tests serveur avec PostgreSQL.
- Tester l’isolation des notifications par utilisateur, la pagination, les préférences, les lectures répétées, l’enregistrement et la révocation des jetons.
- Tester l’adaptateur push avec un faux fournisseur : succès, panne, jeton invalide, retry, absence de doublon et absence de fuite de jeton ou de secret.
- Tester la création et le traitement des signalements, les autorisations, les doublons concurrents et l’absence de sanction automatique.
- Tester les blocages et leur application dans les parcours concernés, sans effet sur les votes, les verdicts, les paiements ou les reçus.
- Vérifier l’ajout seul du journal d’audit et l’impossibilité de contourner les rôles par une route alternative.
- Vérifier que les notifications ne divulguent ni résultat scellé, ni tendance interdite, ni contenu inaccessible.
- Vérifier OpenAPI et, si nécessaire, générer deux fois le client Dart et confirmer que la seconde génération n’ajoute aucun changement.
- Ne pas lancer plusieurs opérations lourdes à la fois. Aucune commande Git, construction Android, `flutter run`, dépense cloud ou envoi FCM réel sans autorisation.

## Compte rendu

- Ajout de la boîte de notifications, des préférences, des jetons FCM chiffrés et d’une file persistante avec tentatives contrôlées. L’envoi réel reste désactivé par défaut ; aucun identifiant Firebase ni secret n’a été ajouté.
- Ajout des signalements, des blocages réciproques et des décisions de modération réservées à `regie` et `admin`. Les décisions sont auditées ; aucune sanction automatique, aucun bannissement permanent ni parcours d’appel n’a été ajouté.
- Les blocages filtrent les lectures pertinentes et empêchent les nouveaux accès vidéo et interactions de direct (présence, vote, tambour et cadeau). Ils ne réécrivent pas les voix ni les événements déjà enregistrés ; les notifications liées aux comptes bloqués sont filtrées.
- Notifications branchées pour les abonnements, commentaires approuvés, récompenses, verdicts révélés, voix décisives, décisions de modération et débuts de direct. Le flux de défi reçu n’existe pas comme invitation individuelle dans l’API actuelle : aucune notification artificielle n’a été créée.
- Décisions du fondateur appliquées : catégories de signalement `harassment`, `hate_discrimination`, `violence_danger`, `sexual_content`, `spam_scam`, `impersonation`, `intellectual_property`, `other` ; rôles `regie` et `admin` ; décisions `dismiss`, `hide`, `restore`, `suspend_7_days` ; blocage réciproque, refus des nouveaux accès au prochain rafraîchissement et suppression réciproque des notifications.
- Avec l’accord du fondateur, le périmètre couvre aussi `apps/api/src/battle/` pour relier les blocages aux accès et actions de direct et notifier ses abonnés. Le fondateur a également autorisé à inclure dans la relecture les intégrations de notifications déjà présentes dans `apps/api/src/glory/` et `apps/api/src/verdict/`. Aucun fichier Flutter, aucun envoi FCM réel et aucun déploiement n’ont été réalisés.
- La table `security_audit` existante et les migrations précédentes restent inchangées ; la migration 016 ajoute le schéma de notifications et de modération.
- Vérification OpenAPI/client : `pnpm --filter @arene/api openapi:generate` réussi ; `apps/api/openapi.json` contient les routes de notifications, signalements et blocages, et le client Dart expose `NotificationsApi` et `ModrationApi`. `dart analyze` dans le client généré ne signale aucun problème. Après une première passe de génération, la deuxième a normalisé `.openapi-generator/FILES` ; la troisième n’a produit aucune différence sur les 639 fichiers de sortie suivis dans la comparaison.
- Vérification : `pnpm --filter @arene/api build` réussi ; `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test` réussi avec PostgreSQL (149 tests réussis, 0 échec). La suite couvre aussi la migration en schéma de test et le refus des actions de direct après blocage.
- Aucun changement de décision D-xxx ni étape MVP cochée. Claude peut relire l’implémentation ; l’envoi FCM réel et le branchement Flutter restent à autoriser et valider séparément.
