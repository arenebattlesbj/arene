# F-016 — Brancher les notifications Flutter sur l’API

- **Statut :** À relire
- **Outil :** Copilot
- **Dépendances :** F-014 validée ; B-012 implémentée et contrat OpenAPI/client Dart générés.
- **Fichiers autorisés :**
  - `apps/mobile/lib/features/notifications/` : connecter l’écran existant à l’API, ajouter modèles/adaptateurs et état nécessaires ;
  - `apps/mobile/lib/features/settings/` : connecter les préférences de notifications de l’écran existant ;
  - `apps/mobile/lib/core/network/` : utiliser le client API généré existant et ses fournisseurs ; ne pas modifier `generated/` manuellement ;
  - `apps/mobile/test/` : tests des parcours et états décrits dans cette fiche ;
  - `apps/mobile/test/goldens/notifications.png` : uniquement si le rendu de l’écran change et que le golden doit être actualisé.
- **À lire avant exécution :** `AGENTS.md` ; D-013, D-028 et D-034 dans `docs/decisions.md` ; la fiche `F-014-communautes-et-reglages.md` ; les contrats générés de `apps/mobile/lib/core/network/generated/` et les parcours API de notifications.
- **À ne pas modifier :** API, migration, artefacts générés Dart, interface de régie, données réelles ou secrets ; aucun changement de décision D-xxx.

## Objectif

Remplacer les données simulées de l’écran de notifications et de ses préférences par les réponses du serveur, en conservant la maquette validée. Le serveur reste la source de vérité pour le contenu, l’ordre, la lecture et les préférences.

## Contenu attendu

1. **Boîte de réception**
   - Charger les notifications via le client Dart généré et respecter la pagination par curseur.
   - Afficher les états chargement, erreur explicite avec possibilité de réessayer, liste vide et liste remplie ; ne pas remplacer une erreur réseau par une boîte vide.
   - Marquer une notification lue via l’API lors de son ouverture ; permettre de marquer toute la boîte comme lue si l’action existe déjà dans l’interface.
   - Après une lecture réussie, refléter le nouvel état sans faire disparaître ni modifier le contenu reçu du serveur.
   - Ouvrir uniquement les destinations prises en charge (`duel`, `profile`, `post`, `challenge`, `battle`, `moderation`). Une destination inconnue ou indisponible ne doit pas faire planter l’écran ni divulguer de contenu.
   - Ne jamais afficher une tendance avant le vote personnel, un résultat avant sa révélation, ni une information absente du contrat API.

2. **Catégories et préférences**
   - Charger et modifier les préférences de push via les routes API existantes.
   - Présenter un état de sauvegarde et signaler explicitement l’échec ; ne pas afficher une préférence comme enregistrée avant confirmation du serveur.
   - Garder le réglage de chaque catégorie en cohérence avec la liste retournée par l’API, y compris les catégories futures inconnues (ne pas les supprimer ni inventer leur libellé).
   - Conserver les filtres visuels de F-014 seulement si leur correspondance avec les catégories serveur est confirmée avant implémentation ; sinon, demander la décision au fondateur et inscrire la question dans le compte rendu.

3. **Confidentialité et périmètre**
   - Aucun envoi push réel, demande de permission système, enregistrement/révocation de jeton FCM, configuration Firebase ou nouvel achat de dépendance.
   - Aucune invitation de défi ni notification simulée : afficher seulement ce que l’API renvoie.
   - Aucune notification promotionnelle, pression commerciale ou fausse urgence.

## Vérification

- `cd apps/mobile && flutter analyze`
- `cd apps/mobile && flutter test --concurrency=1`
- Tester avec un dépôt API simulé : pagination, liste vide, chargement, panne et reprise, marquage lu, échec de sauvegarde de préférence et destination inconnue.
- Vérifier que les préférences affichées correspondent à la réponse serveur après rechargement.
- Régénérer `notifications.png` seulement si le rendu change ; comparer au golden 390 × 844 et à la maquette de F-014.
- Aucun `flutter run`, build Android/Gradle, envoi FCM réel ou test sans limite de concurrence.

## Décisions requises avant exécution

- Confirmer la correspondance des filtres « Duels », « Communautés » et « Système » de F-014 avec les catégories API (`duel_verdict`, `decisive_vote`, `badge`, `challenge`, `follow`, `comment`, `live`, `moderation`). Proposition à valider : « Duels » regroupe `duel_verdict` et `decisive_vote` ; « Communautés » regroupe `challenge`, `follow` et `comment` ; « Système » regroupe `badge`, `live` et `moderation`.
- Confirmer si l’action « Tout marquer comme lu » doit apparaître dans l’écran si elle n’est pas déjà présente dans la maquette validée.

## Compte rendu

- Correspondance confirmée : « Duels » regroupe `duel_verdict` et `decisive_vote` ; « Communautés » regroupe `challenge`, `follow` et `comment` ; « Système » regroupe `badge`, `live` et `moderation`. L’action « Tout marquer comme lu » a également été autorisée.
- L’écran utilise les réponses de l’API pour la boîte, sa pagination, les préférences et la lecture. Il distingue chargement, erreur avec réessai, boîte vide et boîte remplie. Les préférences inconnues sont conservées ; une mise à jour n’est affichée qu’après confirmation et relecture serveur.
- Le premier chargement utilise le client généré ; la page suivante transmet le curseur via le Dio authentifié, car le client généré ne l’expose pas. Une réponse paginée mal formée produit une erreur explicite.
- Les destinations disponibles sont limitées aux routes présentes dans l’application. `moderation`, sans route dédiée, et toute destination inconnue affichent un message générique sans navigation.
- Écarts visuels restants face à `__Maquette__/ecrans/o2-10-notifications.png` : la maquette montre des avatars/logos, tandis que le contrat API ne fournit pas d’image et l’écran utilise donc des icônes de catégorie ; la maquette place Notifications dans la navigation basse, alors que la navigation commune actuelle conserve Défis ; le panneau de préférences repliable et « Tout marquer comme lu » sont des contrôles ajoutés hors de la maquette. Le filtre actif est orange conformément à D-027, plutôt que blanc comme sur l’image. Le contenu affiché vient du serveur, et non des exemples illustratifs de la maquette.
- Les préférences sont accessibles depuis la ligne Notifications des réglages, sur l’écran de notifications. Aucun test sur une API réelle, envoi push, permission système, configuration Firebase ou changement de dépendance n’a été effectué.
- Vérifications : `cd apps/mobile && flutter analyze` (aucun problème) ; `cd apps/mobile && flutter test --concurrency=1` (151 tests réussis). L’avertissement préexistant sur l’implémentation macOS manquante de `flutter_facebook_auth` reste sans effet sur ces vérifications.
- Les images générées dans `apps/mobile/test/failures/` par une première tentative de golden sont conservées ; aucun fichier n’a été supprimé.
