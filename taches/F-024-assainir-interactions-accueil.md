# F-024 — Assainir les interactions du fil d’accueil

- **Statut :** À relire
- **Outil :** Copilot
- **Dépendances :** F-019 et F-023 (lecture du fil branchée et stabilisée)
- **Fichiers autorisés :**
  - En lecture/écriture : `apps/mobile/lib/features/home/presentation/home_page.dart`.
  - En lecture/écriture : `apps/mobile/lib/features/duels/presentation/duel_feed.dart` pour supprimer le même déclenchement factice du flux plein écran.
  - En lecture/écriture : `apps/mobile/lib/features/duels/presentation/feed_controller.dart`, uniquement pour retirer l’état local de nouveauté non alimenté par le serveur.
  - En lecture seule : `apps/mobile/lib/features/duels/data/feed_repository.dart` et `apps/mobile/lib/features/duels/presentation/duel_providers.dart`.
  - En lecture/écriture : `apps/mobile/test/feed_test.dart`, uniquement pour vérifier les onglets et l’absence de nouveauté simulée.
  - En lecture/écriture : cette fiche, uniquement pour son statut et son compte rendu.
  - Tout autre fichier est hors périmètre. Si une correction exige une modification hors de cette liste, arrêter et demander.

## Objectif

Ne pas faire croire que les onglets Tendances/Suivis filtrent le fil ou qu’un nouveau duel est arrivé quand aucun signal serveur ne l’a annoncé. Garder « Pour toi » comme flux réellement disponible et conserver son actualisation manuelle.

## Contenu attendu

1. Présenter clairement Tendances et Suivis comme indisponibles pour le moment ; ils ne changent pas la sélection ni le contenu.
2. Retirer le minuteur local qui affichait périodiquement « Nouveaux duels » et supprimer l’état/handler associé s’ils ne servent plus ailleurs.
3. Conserver l’actualisation par geste manuel du fil et son comportement existant.

## Critères d’acceptation

- Seul « Pour toi » est indiqué comme disponible ; toucher Tendances ou Suivis ne fait pas croire qu’un autre fil est chargé.
- Aucun minuteur local ne déclenche la pastille des nouveautés. Elle ne s’affiche pas sans événement réel venant d’une source serveur.
- L’actualisation manuelle continue de recharger le fil et d’afficher le contenu renvoyé par le dépôt.
- Pas de modification API, de dépôt, de règle métier, de dépendance ni de golden sans nécessité.
- Des tests ciblés couvrent l’état des onglets, l’absence de pastille après 45 secondes et la conservation du pull-to-refresh.

## Garde-fous

- Le serveur reste source de vérité ; ne simuler ni nouveautés ni filtres.
- Aucun faux fil, duel, vote ou publication n’est ajouté.
- Pas de commande Git en écriture, d’API réelle, de vote réel, de build Android, de `flutter run` ni d’émulateur.
- Toute commande Flutter test utilise `flutter test --concurrency=1`.

## Vérification

- Lancer `flutter test --concurrency=1 test/feed_test.dart`.
- Lancer `flutter analyze` sur les fichiers autorisés modifiés.

## Compte rendu

- Les onglets « Tendances » et « Suivis » ne changent plus la sélection ni le contenu ; un texte sous les onglets indique qu’ils ne sont pas encore disponibles. « Pour toi » reste le flux actif.
- Suppression du déclenchement toutes les 45 secondes, de la pastille « Nouveaux duels » et de son état associé sur l’accueil et le flux plein écran Duels. L’actualisation manuelle par geste reste fonctionnelle.
- Fichiers modifiés : `apps/mobile/lib/features/home/presentation/home_page.dart`, `apps/mobile/lib/features/duels/presentation/duel_feed.dart`, `apps/mobile/lib/features/duels/presentation/feed_controller.dart`, `apps/mobile/test/feed_test.dart` et cette fiche.
- Vérifications : `cd apps/mobile && flutter test --concurrency=1 test/feed_test.dart` — 8 tests réussis ; `cd apps/mobile && flutter analyze lib/features/home/presentation/home_page.dart lib/features/duels/presentation/feed_controller.dart lib/features/duels/presentation/duel_feed.dart test/feed_test.dart` — aucune anomalie.
- Flutter affiche toujours l’avertissement préexistant sur l’implémentation macOS absente de `flutter_facebook_auth`; il ne bloque pas ces vérifications.
- Aucun endpoint, règle métier, dépendance ou golden n’a été modifié. Aucun appel API réel, vote, build Android, `flutter run` ni émulateur n’a été lancé.
