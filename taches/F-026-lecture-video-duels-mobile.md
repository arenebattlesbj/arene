# F-026 — Lire les vidéos des candidats dans les Duels

- **Statut :** À relire
- **Outil :** Copilot
- **Dépendances :** F-023 (fil des Duels stabilisé)
- **Fichiers autorisés :**
  - En lecture/écriture : `apps/mobile/lib/features/duels/presentation/duel_media.dart`.
  - En lecture/écriture : `apps/mobile/lib/features/duels/presentation/duel_card.dart`, pour coordonner la lecture unique entre les candidats.
  - En lecture/écriture : `apps/mobile/lib/features/duels/domain/duel.dart` et `apps/mobile/lib/features/duels/data/api_duel_repository.dart`, pour transporter le type vidéo et ses variantes fournies par le serveur.
  - En lecture/écriture : `apps/mobile/pubspec.yaml` et `apps/mobile/pubspec.lock`, uniquement pour ajouter la dépendance vidéo approuvée par le fondateur.
  - En lecture/écriture : `apps/mobile/test/features/duels/duel_media_test.dart` et `apps/mobile/test/features/duels/api_duel_repository_test.dart`, uniquement pour les tests du média dans les Duels et de son mapping.
  - En lecture/écriture : cette fiche, uniquement pour son statut et son compte rendu.
  - Tout autre fichier est hors périmètre. Si une correction exige une modification hors de cette liste ou une dépendance, arrêter et demander.

## Objectif

Permettre au public de lire les vidéos des candidats d’un Duel dans l’application mobile, sans changer les règles de vote ni le poids visuel des deux camps.

## Comportement attendu

1. Utiliser `video_player`, dont l’ajout au manifeste et au verrou Flutter est autorisé par le fondateur pour cette fiche.
2. N’utiliser que les variantes et URL HTTPS effectivement renvoyées par le serveur ; ne jamais déduire une URL à partir d’un identifiant.
3. Ne pas lancer les vidéos automatiquement. Le spectateur démarre la lecture en touchant le candidat ; au plus une vidéo est lue à la fois.
4. Conserver l’affichage actuel des images et proposer des états explicites pour le chargement, l’erreur ou une vidéo indisponible.
5. Ne pas modifier le vote, la tendance, le verdict, ni les données serveur.

## Critères d’acceptation

- Tests couvrant au minimum média image préservé, vidéo sans lecture automatique, démarrage explicite si le lecteur existant le permet, URL invalide et erreur de lecture.
- Aucune lecture automatique ni lecture simultanée des deux candidats.
- Les données manquantes ou les erreurs de lecture sont visibles et ne produisent pas de faux succès.
- Aucun nouvel endpoint, aucune modification API, aucune règle métier et aucune autre dépendance que `video_player`.

## Garde-fous

- Le serveur reste la source de vérité ; l’application affiche les médias qu’il fournit.
- Le vote reste gratuit et suit le flux existant, indépendamment de la lecture vidéo.
- Favoriser une lecture déclenchée par l’utilisateur pour maîtriser les données mobiles et l’équité entre les camps.
- Pas de commande Git en écriture, d’API réelle, de build Android, de `flutter run` ni d’émulateur.
- Toute commande Flutter test utilise `flutter test --concurrency=1`.

## Vérification

- Confirmer les champs de média et les URL signées dans les fichiers autorisés.
- Lancer `cd apps/mobile && flutter test --concurrency=1 test/features/duels/duel_media_test.dart test/features/duels/api_duel_repository_test.dart`.
- Lancer `flutter analyze` sur les seuls fichiers modifiés.

## Compte rendu

- Avec l’accord du fondateur, ajout de `video_player` (`^2.14.1`) et mise à jour du verrou Flutter. Le mapping du Duel conserve maintenant le type vidéo et choisit la variante signée HTTPS de plus faible résolution disponible (par exemple `360p`) ; les variantes malformées ou non HTTPS sont rejetées.
- Dans l’écran détaillé, une vidéo ne se charge qu’après toucher « Lire la vidéo ». Le groupe de lecture attend la pause de l’autre candidat avant de démarrer ; les écrans inactifs arrêtent leur lecture. Les cartes compactes indiquent d’ouvrir le Duel pour lire la vidéo. L’affichage actuel des images est conservé.
- Le vote reste séparé : les contrôles du lecteur ne soumettent ni ne sélectionnent de vote. Les erreurs, URL manquantes et plateformes sans lecteur affichent un état explicite.
- Vérifications : 16 tests ciblés réussis (`duel_media_test.dart` et `api_duel_repository_test.dart`) ; analyse Flutter ciblée sans anomalie.
- Flutter affiche toujours l’avertissement préexistant sur l’implémentation macOS absente de `flutter_facebook_auth`.
- Limite de validation : aucune lecture sur téléphone Android, aucun build ni émulateur n’ont été lancés. Reproduire le parcours et valider le rendu sur un vrai téléphone avant la mise en service.
