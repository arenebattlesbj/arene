# F-027 — Lire les vidéos des publications dans le fil

- **Statut :** À relire
- **Outil :** Copilot
- **Dépendances :** F-025 (affichage des médias du fil), F-026 (lecteur vidéo mobile)
- **Fichiers autorisés :**
  - En lecture/écriture : `apps/mobile/lib/features/home/presentation/home_page.dart`, pour afficher et coordonner les vidéos dans les publications.
  - En lecture/écriture : `apps/mobile/test/feed_test.dart`, uniquement pour les tests des médias vidéo dans les publications.
  - En lecture seule : `apps/mobile/lib/features/duels/data/feed_repository.dart` et `apps/mobile/lib/features/duels/data/api_duel_repository.dart`, pour vérifier le transport serveur des médias.
  - En lecture seule : `apps/mobile/pubspec.yaml`, pour confirmer l’usage de `video_player` déjà autorisé dans F-026.
  - En lecture seule : `apps/api/src/posts/posts.service.ts` et `apps/api/src/media/media.service.ts`, pour vérifier le type des médias et les variantes signées.
  - En lecture/écriture : cette fiche, uniquement pour son statut et son compte rendu.
  - Tout autre fichier est hors périmètre. Si une correction exige une modification hors de cette liste ou une dépendance, arrêter et demander.

## Objectif

Permettre de lire les vidéos des publications provenant du fil, avec le lecteur déjà installé pour les Duels, sans présenter les vidéos comme lues avant action du spectateur.

## Comportement attendu

1. N’utiliser que les variantes et URL HTTPS effectivement fournies par le serveur ; ne jamais déduire d’URL à partir d’un identifiant.
2. Afficher un bouton « Lire la vidéo » ; ne charger et ne lire qu’après activation explicite.
3. Garantir qu’une seule vidéo du fil est lue à la fois. Une nouvelle lecture suspend la précédente.
4. Afficher les états de chargement, pause/reprise, URL absente/invalide et erreur de lecture.
5. Préserver l’affichage des images et le texte de la publication.
6. Ne pas modifier le vote, l’API, le serveur, ni ajouter de dépendance.

## Critères d’acceptation

- Tests couvrant l’absence d’autoplay, démarrage au toucher, suspension de la précédente, URL HTTPS absente/invalide et erreur de lecture.
- Les données utilisées proviennent de `serverContent` ; aucun média d’exemple n’est montré comme contenu serveur.
- Aucun nouvel endpoint, aucune règle métier et aucune dépendance nouvelle.

## Garde-fous

- Le serveur reste la source de vérité.
- Lecture déclenchée par le spectateur, pour maîtriser les données mobiles.
- Pas de commande Git en écriture, d’API réelle, de build Android, de `flutter run` ni d’émulateur.
- Toute commande Flutter test utilise `flutter test --concurrency=1`.

## Vérification

- Confirmer les champs de média et les variantes signées dans les fichiers autorisés.
- Lancer `cd apps/mobile && flutter test --concurrency=1 test/feed_test.dart`.
- Lancer `flutter analyze` sur les seuls fichiers modifiés.

## Compte rendu

- Les cartes de publications reconnaissent les médias `video`, sélectionnent la variante serveur en plus faible résolution disponible et n’utilisent l’URL que si elle est HTTPS. Aucune URL n’est déduite d’un identifiant.
- La lecture démarre uniquement après activation explicite de « Lire la vidéo ». Le fil partage un groupe de lecture : lancer une autre vidéo suspend la précédente. Les contrôles permettent pause/reprise et les erreurs, URL absentes et URL non sécurisées sont signalées.
- L’affichage des images et du texte serveur reste préservé. Aucune dépendance nouvelle, API réelle ou règle métier n’a été ajoutée.
- Vérifications : `flutter test --concurrency=1 test/feed_test.dart` — 18 tests réussis ; `flutter analyze lib/features/home/presentation/home_page.dart test/feed_test.dart` — aucune anomalie.
- Flutter affiche un avertissement préexistant sur l’implémentation macOS absente de `flutter_facebook_auth`.
- Limite de validation : aucune lecture sur téléphone Android, aucun build ni émulateur n’ont été lancés. Vérifier la lecture réelle et le comportement réseau sur téléphone avant la mise en service.
