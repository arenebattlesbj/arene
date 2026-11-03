# F-025 — Afficher les médias des publications du fil

- **Statut :** À relire
- **Outil :** Copilot
- **Dépendances :** F-023 (pagination du fil)
- **Fichiers autorisés :**
  - En lecture/écriture : `apps/mobile/lib/features/home/presentation/home_page.dart`.
  - En lecture seule : `apps/mobile/lib/features/duels/data/feed_repository.dart`, `apps/mobile/lib/features/duels/data/api_duel_repository.dart` et le client réseau pour confirmer la forme des médias renvoyés par le fil.
  - En lecture seule : `apps/api/src/posts/posts.service.ts` et `apps/api/src/media/media.service.ts` pour confirmer le contrat de médias approuvés et leurs variantes signées.
  - En lecture/écriture : `apps/mobile/test/feed_test.dart`, uniquement pour les tests des publications du fil.
  - En lecture/écriture : cette fiche, uniquement pour son statut et son compte rendu.
  - Tout autre fichier est hors périmètre. Si une correction exige une modification hors de cette liste ou une dépendance, arrêter et demander.

## Objectif

Améliorer la carte d’une publication issue du serveur : afficher son texte et ses images approuvées quand leurs URL signées sont présentes, au lieu de n’afficher qu’un compteur de médias. Ne jamais substituer une publication factice au contenu du serveur.

## Contenu attendu

1. Afficher les images des objets média serveur à partir de la variante signée prévue par le contrat ; préserver le ratio et proposer un état explicite si une image échoue.
2. Afficher les médias vidéo sans prétendre les lire dans cette fiche ; indiquer clairement que la vidéo n’est pas encore lisible sur mobile.
3. Rendre l’identité du propriétaire sans inventer un nom : utiliser seulement les champs réellement renvoyés par l’API ; si seul `ownerId` est fourni, ne pas l’utiliser comme pseudo ni inventer d’auteur.
4. Si une publication reçue ne contient pas les champs attendus, afficher un état indisponible explicite, sans exemple provenant de `FakePostRepository`.

## Critères d’acceptation

- Le corps de publication, la visibilité et les médias rendus proviennent exclusivement de `serverContent`.
- Les images utilisent uniquement une URL HTTPS serveur ; échec et URL absente ont un état visible et non trompeur.
- Les vidéos ne sont jamais présentées comme lues ; aucun lecteur fictif ni animation de lecture n’est ajouté.
- Le repli sur le faux dépôt et la création d’un post local dans la branche publication du fil sont supprimés pour les entrées serveur.
- Des tests couvrent texte seul, image valide, média vidéo non lisible et contenu serveur invalide/absence de contenu ; aucun appel API réel.
- Pas de dépendance nouvelle, endpoint, code généré, règle métier, changement de vote, ni modification hors fichiers autorisés.

## Garde-fous

- Le serveur est la source de vérité ; aucune donnée d’exemple n’est montrée comme réponse API.
- Aucun média ne doit être demandé à une URL non HTTPS ou déduite d’un identifiant.
- Ne pas ajouter de lecteur vidéo tiers dans cette fiche : une dépendance éventuelle exigera l’accord préalable du fondateur.
- Pas de commande Git en écriture, d’API réelle, de build Android, de `flutter run` ni d’émulateur.
- Toute commande Flutter test utilise `flutter test --concurrency=1`.

## Vérification

- Confirmer les formes `mediaType`, `variants` et les URL signées dans les services serveur autorisés et leur mapping mobile.
- Lancer `cd apps/mobile && flutter test --concurrency=1 test/feed_test.dart`.
- Lancer `flutter analyze` sur les seuls fichiers modifiés.

## Compte rendu

- Les cartes de publications du fil n’utilisent plus le dépôt de posts fictifs et ne fabriquent plus de contenu à partir du titre ou de la description d’une entrée. Un contenu serveur absent ou invalide affiche un état indisponible explicite.
- Le texte et la visibilité proviennent de `serverContent`. Les médias image utilisent la variante `image` fournie par le serveur uniquement si son URL est HTTPS ; une URL absente/invalide et un échec de chargement affichent un état explicite.
- Les médias vidéo sont signalés comme non lisibles dans cette version ; aucun lecteur ni dépendance n’a été ajouté. Aucun pseudo n’est inventé à partir de `ownerId`.
- Vérifications : `flutter test --concurrency=1 test/feed_test.dart` — 14 tests réussis ; `flutter analyze lib/features/home/presentation/home_page.dart test/feed_test.dart` — aucune anomalie.
- Flutter affiche un avertissement préexistant sur l’implémentation macOS absente de `flutter_facebook_auth`; il ne bloque pas les vérifications.
- Limite restante : la lecture des vidéos nécessitera un chantier séparé et l’accord préalable du fondateur avant toute dépendance nouvelle.
