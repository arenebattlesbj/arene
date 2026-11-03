# F-028 — Terminer les parcours du fil mobile

- **Statut :** À relire
- **Fichiers autorisés :**
  - En lecture/écriture : `apps/mobile/lib/features/home/presentation/home_page.dart` et ses tests dans `apps/mobile/test/feed_test.dart`.
  - En lecture/écriture : `apps/mobile/lib/features/duels/data/api_duel_repository.dart`, `apps/mobile/lib/features/duels/presentation/duels_page.dart`, leurs providers/repository nécessaires dans `apps/mobile/lib/features/duels/` et les tests Duels correspondants.
  - En lecture seule : les contrats HTTP consommés et `apps/api/src/feed/` et `apps/api/src/duels/` pour vérifier les capacités existantes.
  - En lecture/écriture : cette fiche, uniquement pour son statut et son compte rendu.
  - Tout autre fichier est hors périmètre ; si le besoin dépasse ces fichiers, arrêter et demander.

## Objectif

Achever les parcours encore incomplets du fil et de la liste des Duels, sans refaire les changements de F-023 à F-027.

## Travail attendu

1. Vérifier les états déjà corrigés par F-023 et F-024 ; conserver l’omission sûre des éléments non affichés, la pagination du fil `/feed`, l’actualisation et l’absence de nouveauté simulée.
2. Ajouter la pagination serveur à l’onglet `/duels` si l’API la prend en charge ; sinon afficher une limite explicite et ne pas simuler de page suivante.
3. Garder « Tendances » et « Suivis » clairement indisponibles tant que leurs filtres ne sont pas réellement servis.
4. Les zones histoires/direct de l’accueil ne doivent pas se faire passer pour des données réelles : brancher uniquement si un parcours serveur existant est disponible, sinon afficher leur indisponibilité clairement.

## Critères d’acceptation

- Aucune page serveur n’est abandonnée ou répétée lors de la pagination.
- Aucun faux contenu ou faux succès n’est affiché.
- Tendances/Suivis et toute fonction non prise en charge restent explicitement indisponibles.
- Les tests ciblés couvrent pagination et états indisponibles ; tests Flutter avec `--concurrency=1`.

## Garde-fous et vérification

- Serveur source de vérité ; pas de changement des règles de vote ou de la tendance cachée avant le vote.
- Pas de commande Git en écriture, d’API réelle, de build Android, de `flutter run` ni d’émulateur.
- Lancer les tests ciblés du fil et des Duels, puis `flutter analyze` sur les seuls fichiers modifiés.

## Compte rendu

- La pagination serveur par curseur est disponible sur `/feed` et `/duels`. Le branchement Duels déjà présent la consomme ; les tests vérifient le passage des curseurs, l’accumulation sans doublon et la reprise après erreur.
- Le dépôt conserve désormais les entrées live et cérémonie reçues par `/feed`, au lieu de les supprimer de la page. L’accueil les présente comme indisponibles, sans inventer de contenu ni proposer un faux bouton d’accès.
- Les histoires et le bandeau de grand direct statiques ont été remplacés par des états explicitement indisponibles. « Tendances » et « Suivis » restent désactivés et signalés comme non disponibles.
- La pagination/actualisation du fil, l’absence de nouveauté simulée et les états sûrs déjà en place ont été conservés.
- Vérifications : `flutter test --concurrency=1 test/feed_test.dart test/features/duels/duels_pagination_test.dart test/features/duels/api_duel_repository_test.dart` — réussi ; `flutter analyze` sur les quatre fichiers Flutter modifiés — aucune anomalie.
- Les commandes Flutter affichent toujours l’avertissement préexistant sur l’implémentation macOS manquante de `flutter_facebook_auth` ; il n’empêche pas les tests ni l’analyse.
- Référence visuelle : aucune image de maquette n’était jointe à cette fiche ; comparaison visuelle à faire lors de la relecture. Aucun build ni test sur téléphone lancé.
