# F-023 — Fiabiliser le fil et la liste des Duels sur mobile

- **Statut :** À relire
- **Outil :** Copilot
- **Dépendances :** F-019 (branchement du fil et des votes à l’API ; relecture Claude en attente)
- **Fichiers autorisés :**
  - En lecture/écriture : `apps/mobile/lib/features/duels/data/api_duel_repository.dart`.
  - En lecture/écriture : `apps/mobile/lib/features/duels/data/feed_repository.dart`.
  - En lecture/écriture : `apps/mobile/lib/features/duels/data/duel_repository.dart` pour exposer le chargement paginé des Duels.
  - En lecture/écriture : `apps/mobile/lib/features/duels/presentation/duel_providers.dart`, `apps/mobile/lib/features/duels/presentation/feed_controller.dart` et `apps/mobile/lib/features/duels/presentation/duels_page.dart`.
  - En lecture seule : `apps/mobile/lib/features/duels/domain/` et `apps/mobile/lib/features/home/presentation/home_page.dart` pour comprendre les modèles et les états du fil ; ne pas modifier ces fichiers dans cette première étape.
  - En lecture/écriture : `apps/mobile/test/features/duels/`, `apps/mobile/test/feed_test.dart` et `apps/mobile/test/duel_widgets_test.dart`, uniquement pour les tests directement liés au comportement traité.
  - En lecture seule : `apps/mobile/lib/core/network/` et le client généré, `apps/mobile/test/features/duels/api_duel_repository_test.dart`, ainsi que les routes API de duels et de fil pour vérifier le contrat serveur.
  - En lecture/écriture : cette fiche, uniquement pour son statut et son compte rendu.
  - Tout autre fichier est hors périmètre. Si une correction exige une modification hors de cette liste, arrêter et demander.

## Objectif

Rendre robuste le chargement du flux Duels déjà branché, sans fabriquer de données ni modifier les règles du vote. Cette fiche traite seulement la pagination et la tolérance aux éléments de fil que le mobile ne sait pas afficher ; les médias, les onglets de l’accueil et les publications complètes feront l’objet de lots distincts.

## Contenu attendu

1. **Pagination de `/duels` :** lire et transmettre le curseur selon le contrat existant, accumuler les pages sans doublons, gérer proprement fin de liste, erreur et nouvel essai. Ne charger la page suivante qu’à la demande ou au seuil déjà conforme aux conventions de l’écran.
2. **Éléments de fil non pris en charge :** une entrée valide d’un type non rendu par le mobile ne doit plus faire échouer toute la page. La traiter selon le modèle existant (carte générique informative ou omission explicite), sans lui attribuer de contenu, action ou résultat inventé. Un payload invalide reste une erreur explicite.
3. **États utilisateur :** conserver les états chargement, erreur, réessai, liste vide et fin de liste ; ne jamais remplacer une erreur par des exemples locaux.

## Critères d’acceptation

- La seconde page des Duels utilise le curseur serveur et n’ajoute pas de doublons ; les erreurs de pagination sont visibles et réessayables sans perdre les éléments déjà chargés.
- Un type de fil connu mais non pris en charge n’empêche pas l’affichage des éléments valides de la page ; un objet malformé reste signalé comme erreur.
- Le vote demeure gratuit, protégé par serveur et idempotent. Aucun reçu, tendance ou résultat n’est fabriqué ou révélé avant la réponse serveur attendue.
- Aucun endpoint, contrat, code généré, dépendance, règle métier ou écran hors périmètre n’est modifié.
- Des tests ciblés couvrent curseur, concaténation sans doublons, fin de liste, erreur/réessai et type de fil non pris en charge.

## Garde-fous

- Le serveur est la source de vérité ; ne pas créer de données de remplacement.
- Ne pas toucher aux actions de vote, aux publications, aux vidéos, aux paiements, aux directs ou aux notifications dans cette fiche.
- Pas de commande Git en écriture, d’API réelle, de vote réel, de build Android, de `flutter run` ni d’émulateur.
- Toute commande Flutter test utilise `flutter test --concurrency=1`.

## Vérification

- Vérifier le contrat réel des routes et les tests existants avant l’implémentation.
- Lancer les tests concernés avec `flutter test --concurrency=1` et un `flutter analyze` ciblé.
- Ne pas actualiser les goldens sans changement visuel justifié.

## Compte rendu

- La liste des Duels consomme maintenant le curseur serveur par pages de 10. Les identifiants déjà affichés sont dédupliqués ; la page suivante est demandée par un bouton, et une erreur conserve les Duels chargés avec un nouvel essai possible. L’état vide, le chargement initial et la fin de liste restent distincts.
- Les entrées `live` et `ceremony`, prévues au contrat mais non rendues par le mobile connecté, sont validées puis omises au lieu de faire échouer toute la page. Un élément malformé et un type inconnu restent des erreurs explicites ; aucun contenu de remplacement n’est créé.
- Fichiers modifiés : `apps/mobile/lib/features/duels/data/api_duel_repository.dart`, `apps/mobile/lib/features/duels/data/duel_repository.dart`, `apps/mobile/lib/features/duels/presentation/duel_providers.dart`, `apps/mobile/lib/features/duels/presentation/duels_page.dart`, `apps/mobile/test/features/duels/api_duel_repository_test.dart`, ajout de `apps/mobile/test/features/duels/duels_pagination_test.dart` et cette fiche.
- Vérifications : `cd apps/mobile && flutter test --concurrency=1 test/features/duels/api_duel_repository_test.dart test/features/duels/duels_pagination_test.dart test/duel_widgets_test.dart test/feed_test.dart` — 22 tests réussis ; `cd apps/mobile && flutter analyze lib/features/duels/data/api_duel_repository.dart lib/features/duels/data/duel_repository.dart lib/features/duels/presentation/duel_providers.dart lib/features/duels/presentation/duels_page.dart test/features/duels/api_duel_repository_test.dart test/features/duels/duels_pagination_test.dart test/duel_widgets_test.dart test/feed_test.dart` — aucune anomalie.
- Flutter signale toujours l’implémentation macOS absente de `flutter_facebook_auth`; l’avertissement n’empêche pas les vérifications.
- Les autres améliorations relevées dans l’audit (lecture vidéo, métadonnées et médias complets des publications, onglets non fonctionnels et nouveauté simulée de l’accueil) ne sont pas incluses dans ce lot et restent à planifier en fiches distinctes.
- Aucun endpoint, contrat, code généré, règle métier ou dépendance n’a été modifié. Aucun appel API réel, vote, build Android, `flutter run` ni émulateur n’a été effectué.
