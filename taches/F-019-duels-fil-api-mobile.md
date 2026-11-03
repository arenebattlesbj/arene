# F-019 — Brancher le fil et le vote des duels à l’API

- **Statut :** À relire
- **Outil :** Copilot
- **Dépendances :** F-004 et F-012 validées ; B-002 contrat OpenAPI/client Dart disponible ; API B-006 duels et fil implémentée.
- **Fichiers autorisés (proposition mobile, après décision) :**
  - `apps/mobile/lib/features/duels/data/` : ajouter l’adaptateur API des duels et du fil ; conserver le faux dépôt si nécessaire aux tests de démonstration.
  - `apps/mobile/lib/features/duels/presentation/duel_providers.dart` et `apps/mobile/lib/features/duels/presentation/feed_controller.dart` : injecter l’API, états d’erreur et reprise sans confirmation locale trompeuse.
  - `apps/mobile/lib/features/duels/presentation/duel_card.dart` et `apps/mobile/lib/features/duels/presentation/duels_page.dart` : verrouiller un duel déjà voté par le compte et proposer la reprise/état vide ; autorisation complémentaire du fondateur.
  - `apps/mobile/lib/features/duels/presentation/duel_media.dart` : afficher les URL signées des images reçues de l’API, avec repli explicite en cas d’échec ; autorisation complémentaire du fondateur.
  - `apps/mobile/lib/features/home/presentation/home_page.dart` : afficher les publications API via leurs champs serveur, sans créer de publications locales de substitution.
  - `apps/mobile/lib/features/duels/domain/` uniquement si un adaptateur typé est nécessaire ; ne pas changer les règles de vote ou le format visuel validé.
  - `apps/mobile/test/duels_domain_test.dart`, `apps/mobile/test/duel_widgets_test.dart`, `apps/mobile/test/feed_test.dart` et nouveaux tests sous `apps/mobile/test/features/duels/` : tests de mapping, appels, pagination, erreurs et interactions.
  - `apps/mobile/test/goldens/` uniquement si le rendu des états chargement/erreur change ; golden à 390 × 844.
  - Réutiliser le client Dio partagé. Pour les pages `/feed` et `/duels`, transmettre `cursor` par une requête Dio ciblée : le fondateur a autorisé ce contournement limité, les méthodes Dart générées ne l’exposant pas.
  - Ne modifier aucun fichier généré manuellement, aucune dépendance, aucun contrat ni code API dans cette fiche.
- **À lire avant exécution :** `AGENTS.md` ; D-005, D-007, D-010, D-023, D-028 et D-034 dans `docs/decisions.md` ; `F-004-fil-et-vote.md`, `F-012-fil-sans-fin.md`, `B-002-contrat-api.md`, `B-006-duels-et-fil.md` ; `apps/api/src/duels/duels.controller.ts`, `apps/api/src/duels/duels.service.ts`, `apps/api/src/feed/feed.controller.ts` ; client réseau, repositories/provider/domaines et tests mobile concernés. Lecture seule complémentaire autorisée par le fondateur : `apps/api/src/feed/feed.service.ts`, `apps/api/src/posts/posts.service.ts` et `apps/api/src/media/media.service.ts`.

## Objectif

Remplacer les données et actions factices du fil Duels par les lectures et votes réellement confirmés par l’API, en conservant les règles et le rendu déjà validés. Le serveur reste l’unique source de vérité.

## Contenu attendu

1. **Lecture du fil et des duels**
   - Charger les pages depuis les routes existantes, transmettre le curseur serveur, préserver l’ordre et éviter les doublons.
   - Mapper explicitement les réponses aux modèles de domaine. Rejeter/signaliser les payloads invalides ou types non pris en charge ; ne pas fabriquer de duel, reçu ou donnée présentée comme réelle.
   - Fournir des états chargement, erreur avec réessai, liste vide et pagination ; une panne ne devient jamais une liste d’exemples ou un succès local.

2. **Vote**
   - Soumettre seulement le choix confirmé par l’utilisateur à `POST /duels/:id/votes`, avec la clé d’idempotence requise par le serveur.
   - Afficher la voix enregistrée et le reçu uniquement après la réponse serveur valide. Une erreur permet de réessayer sans confirmer le vote.
   - Conserver le verrouillage après vote accepté par le serveur ; ne pas accepter localement un doublon comme un vote réussi.
   - N’afficher aucune tendance avant la confirmation du vote personnel. Le résultat officiel reste celui du serveur à l’Heure du Verdict (21 h), sans révéler un résultat anticipé.

3. **Séparation démonstration / réel**
   - Les environnements utilisant l’adaptateur API ne doivent pas afficher les exemples de `FakeDuelRepository` ou `FakeFeedRepository` comme des réponses du serveur.
   - Garder des faux dépôts uniquement pour les tests ou démos explicitement sélectionnés.
   - N’implémenter ni publication, pronostic, direct, paiement ni communauté dans cette fiche.

## Décisions et blocages relevés au cadrage

- **Accès sans compte :** D-028 l’autorise ; le fondateur a choisi une fiche backend préalable B-013 pour rendre les lectures du fil et des duels accessibles aux invités. Ne pas contourner les gardes côté mobile.
- **Curseur dans le client généré :** les contrôleurs API acceptent `cursor`, mais les méthodes générées n’exposent actuellement que `limit`. Le fondateur autorise une requête Dio ciblée dans l’adaptateur mobile ; pas de modification manuelle des fichiers générés.
- Reprendre l’implémentation mobile seulement après relecture/validation de B-013 et vérification des routes de lecture invitées.

## Vérification

- `cd apps/mobile && flutter analyze`
- `cd apps/mobile && flutter test --concurrency=1 test/duels_domain_test.dart test/duel_widgets_test.dart test/feed_test.dart` puis tests ajoutés concernés.
- Dépôts HTTP simulés : lecture pages/curseurs, JSON invalide, types inconnus, liste vide, panne/reprise ; succès et échec du vote, clé d’idempotence, aucun reçu/tendance avant réponse serveur, impossibilité du doublon.
- Aucun appel à une API de production, aucun vote réel, aucun `flutter run`, aucune construction Android/Gradle.
- Ne pas actualiser les goldens sans changement visuel justifié et signaler toute comparaison visuelle impossible.

## Compte rendu

- B-013 a été validée par le fondateur avant la reprise de F-019. Les lectures utilisent le client Dio partagé : les invités conservent leur accès lecture et les actions protégées restent soumises à l’authentification serveur.
- Ajout de `ApiDuelRepository` pour les routes `/duels`, `/feed` et `POST /duels/:id/votes`. Les curseurs de fil sont transmis par Dio ; les erreurs HTTP, réseau et payloads invalides restent explicites, sans repli vers des exemples.
- Les réponses sont vérifiées avant mapping : deux candidats distincts et camps ordonnés, état du duel, tendance uniquement si un vote personnel est présent, et publications avec leur contenu serveur. Les entrées de fil non prises en charge sont rejetées.
- Le vote utilise une clé d’idempotence conservée lors d’un nouvel essai après échec. La confirmation et la tendance ne sont montrées qu’après une réponse valide du serveur ; un vote déjà enregistré est verrouillé sans fabriquer de reçu historique.
- Les providers des Duels et du fil utilisent l’adaptateur API par défaut ; les faux dépôts restent disponibles pour les tests/démos explicitement remplacés. `DuelsPage` affiche un état vide et une action « Réessayer ».
- L’accueil affiche les publications via leur texte et le nombre réel de médias, sans créer ni mémoriser de publication factice. Les campagnes affichent la marque renvoyée par l’API.
- Les URL signées des variantes image des candidats sont transmises au widget média existant ; une image en erreur affiche « Média indisponible ». Les variantes vidéo ne sont pas lues dans cette fiche : elles restent en placeholder.
- Tests Dio ajoutés pour le mapping duel et média image, curseur, publication, type non pris en charge, payload invalide, erreur suivie d’un nouvel essai avec la même clé et verrouillage après succès. Un test widget vérifie le verrouillage d’un vote serveur sans inventer reçu ou heure.
- Vérifications : `cd apps/mobile && flutter analyze` sans problème ; `flutter test --concurrency=1 test/features/duels/api_duel_repository_test.dart test/duel_widgets_test.dart test/feed_test.dart test/duels_domain_test.dart` : 21 tests réussis. Flutter affiche un avertissement préexistant concernant l’implémentation macOS manquante de `flutter_facebook_auth`, sans échec d’analyse ni des tests.
- Aucun fichier généré ou API n’a été modifié ; aucune dépendance ajoutée, commande Git, construction Android, émulateur ou `flutter run` n’a été utilisé.
- Différences visuelles restantes par rapport aux maquettes : les médias vidéo gardent le placeholder ; une publication API est rendue avec son texte et le nombre de médias mais sans nom/avatar de créateur ni aperçu média, car le contenu renvoyé par le fil ne contient pas de nom affichable et cette fiche ne branche pas la lecture de ces pièces jointes. Goldens non actualisés.
- Question à trancher en relecture : faut-il étendre F-019 pour lire les vidéos des duels et afficher les médias/identités des publications API ? Le lecteur et les données de profil nécessaires ne sont pas modifiés ici.
