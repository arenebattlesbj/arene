# L-004 — Lot 4 : publier et mon profil

- **Statut :** À faire
- **Outil :** Copilot
- **Plan :** lot 4 de [docs/plan-par-lots.md](../docs/plan-par-lots.md), avec l'ajout 4.6 du fondateur (des commentaires vivants).
- **Maquettes à reproduire à la lettre**, dans `__Maquette__/ecrans/` :
  - `o2-03-creer-publication.png` : créer une publication ;
  - `o2-01-accueil.png` : la rangée des stories ;
  - `p3-06-profil-vitrine.png`, `p2-09-mes-votes.png` : mon profil ;
  - `p1-08-profil-createur.png`, `o2-07-profil-createur.png` : le profil d'un créateur ;
  - `o3-06-abonnes.png` : abonnés et abonnements ;
  - `o3-04-commentaires.png` : les commentaires.

  Couleurs : les deux thèmes du lot 0 (D-042).
- **Fichiers autorisés :**
  - `apps/mobile/lib/` (sauf `*.g.dart`) et `apps/mobile/test/` ;
  - `apps/mobile/lib/core/network/generated/` **seulement** par `pnpm --filter @arene/api openapi:generate` ;
  - `apps/api/src/posts/`, `apps/api/src/profiles/`, `apps/api/src/media/`, `apps/api/src/notifications/` et leurs tests ;
  - les migrations SQL nécessaires à ce lot (photo de profil, couverture, réponses, cœurs et épinglage des commentaires). Ajoute-les à la suite des migrations existantes, sans en modifier une ancienne.
  - Interdit : la régie, `packages/contracts`, les règles du produit, Git en écriture, les constructions Android.
- **À lire :** [AGENTS.md](../AGENTS.md) (dont les règles des goldens), la charte de [CLAUDE.md](../CLAUDE.md), D-026 (rien ne s'achète), D-041, D-042, D-043.

## Règles qui l'emportent sur les maquettes

- **D-041, aucune fonction factice :**
  - « Ajouter une position » (o2-03) : retire la ligne, et le texte « L'ajout de position n'est pas encore disponible. » avec elle ;
  - « Défier » sur le profil d'un créateur (p1-08) ouvre aujourd'hui l'onglet Duels, ce qui trompe. Garde le bouton, mais un toucher affiche « Bientôt : tu pourras défier ce créateur en duel. » ;
  - « abonnés en commun » (o3-06) : le serveur ne le sait pas ; affiche « 245 k abonnés ».
- **D-026 :** emblèmes, titres (« Oracle des batailles ») et badges se gagnent ; aucun bouton d'achat près d'eux.
- **Photos de profil et de couverture :** comme les publications, elles sont validées par la régie avant d'être visibles par les autres. Leur auteur les voit tout de suite, avec la mention « En attente de validation ».

## Étape A — Le serveur (dans cet ordre)

1. **Photo de profil et couverture**
   - Migration : `avatar_media_id` et `cover_media_id` sur le profil, qui pointent vers des médias de type image.
   - `PATCH /profiles/me` accepte `avatarMediaId` et `coverMediaId` (le média doit appartenir à la personne). `null` retire la photo.
   - Toutes les réponses qui montrent une personne renvoient `avatarUrl`, et `coverUrl` pour le profil. Concernées : profil, publications (`ownerAvatarUrl`, toujours `null` aujourd'hui), commentaires, stories, abonnés, candidats des duels (`profilePictureUrl`), verdict. La photo n'est renvoyée aux autres qu'une fois validée.
   - Tests : photo validée visible par tous ; photo en attente visible seulement par son auteur ; le média d'un autre est refusé.
2. **Notification de modération d'une publication**
   - Publication validée : « Ta publication est en ligne. » Le toucher ouvre la publication.
   - Publication refusée : « Ta publication n'a pas été acceptée : {raison}. » Le toucher ouvre une page qui explique la raison, avec un bouton « Publier autre chose ».
   - Même chose pour une story, et pour la photo de profil ou de couverture.
   - Tests pour les deux cas.
3. **Commentaires vivants (4.6)**
   - Migration :
     - `parent_id` sur `post_comments` ;
     - une table `post_comment_likes` (`unique(comment_id, user_id)`) ;
     - `pinned_at` sur `post_comments`.
   - **Un seul niveau de réponses.** Répondre à une réponse la rattache au commentaire d'origine, et son texte commence par « @pseudo ».
   - `GET /posts/:id/comments` renvoie les commentaires d'origine, chacun avec :
     - `replyCount`, `likeCount`, `likedByMe` ;
     - `likedByPostAuthor` (pour « ❤ par Orion ») ;
     - `pinned`.
   - `GET /posts/comments/:id/replies` renvoie les réponses, page par page.
   - `POST` et `DELETE /posts/comments/:id/like` ; `POST` et `DELETE /posts/comments/:id/pin`. Seul l'auteur de la publication épingle, un seul commentaire épinglé par publication, et le commentaire épinglé passe en tête.
   - **Notifications :** « Orion a répondu à ton commentaire », « Nova a aimé ton commentaire ». Pas de notification quand on aime son propre commentaire.
   - D-043 s'applique aux réponses : publication tout de suite, filtre des mots interdits, signalement, suppression par l'auteur de la publication.
   - Tests pour chaque règle.
4. Régénère le client Dart.

## Étape B — L'application

### 4.1 — Créer une publication (o2-03)

- Onglets Photo, Vidéo et Plusieurs (jusqu'à 10 photos), le texte avec son compteur « 0/500 », et l'aperçu des médias choisis, qu'on peut retirer.
- Les hashtags tapés dans le texte apparaissent en pastilles sous le texte.
- « Qui peut voir cette publication ? » : Tout le monde, ou Mes abonnés.
- **Publier :** la progression de l'envoi (vidéo comprise), puis « Ta publication est envoyée. Elle apparaîtra après validation. ». La publication est visible tout de suite sur son profil, avec « En attente de validation ».
- Erreurs humaines : vidéo trop longue, fichier trop lourd, pas de réseau.

### 4.2 — Les stories

- **Publier une story** : depuis « Mon story » dans la rangée de l'accueil, une photo ou une vidéo.
- **Regarder** :
  - toucher à droite pour passer à la suivante, à gauche pour revenir ;
  - les stories défilent seules ;
  - à la fin des stories d'une personne, on passe à celles de la personne suivante ;
  - glisser vers le bas pour fermer.
- **Une story vue** a un cercle gris dans la rangée ; une story pas encore vue, un cercle orange.
- La visionneuse reste toujours sombre (déjà fait au lot 0).

### 4.3 — La validation par la régie, côté application

- Les deux notifications de l'étape A, et la page « Pourquoi ma publication a été refusée ».

### 4.4 — Mon profil (p3-06, p2-09)

- **En-tête :**
  - la couverture, la photo de profil, le pseudo et l'emblème ;
  - le titre gagné (« Oracle des batailles ») ;
  - « 4 voix décisives · Série de 12 jours » (p2-09).
- **Modifier :**
  - changer la photo de profil (galerie, recadrage carré) ;
  - changer la couverture (galerie, recadrage large) ;
  - la catégorie et la présentation.

  La photo s'envoie par le circuit des médias déjà en place.
- **Onglets :** Ma vitrine, Mes badges, Mes votes (comme p2-09 : catégorie, duel, « Gagné · Nova » en vert ou « Perdu · Zenith », date), Mes publications, Mes duels.
- Sans photo : le rond avec l'initiale, comme aujourd'hui.

### 4.5 — Le profil d'un créateur, abonnés et abonnements (p1-08, o2-07, o3-06)

- **En-tête :** couverture, photo, nom, badge, catégorie, et trois chiffres réels (Abonnés, Publications, Duels).
- **Boutons :** « S'abonner » (orange, texte blanc), qui devient « Abonné » ; « Défier », avec la règle ci-dessus.
- **Présentation, puis onglets :** Publications (grille de 3, avec ▶ et le nombre de vues pour les vidéos, si le serveur le donne), Duels, À propos.
- **Abonnés et abonnements (o3-06)** : deux onglets, et chaque ligne a la photo, le pseudo, le badge, « 245 k abonnés », puis « Suivre » ou « Suivi ».

### 4.6 — Les commentaires vivants (o3-04)

- Sous chaque commentaire :
  - le cœur et son nombre ;
  - « Répondre », qui met « @pseudo » dans le champ ;
  - « Voir 3 réponses », qui déplie les réponses en retrait.
- « ❤ par Orion », petite mention sous un commentaire aimé par l'auteur de la publication.
- Le commentaire épinglé est en tête, avec « Épinglé » ; l'auteur de la publication épingle ou désépingle depuis ⋮.
- Le cœur s'allume tout de suite, puis le serveur confirme ; en cas d'échec, il revient en arrière.

## Critères d'acceptation

- Tests du serveur au vert ; `flutter analyze` sans nouveau diagnostic ; `flutter test --concurrency=1` tout vert (lance la suite complète **avant** de dire que c'est fini).
- Tests Flutter pour :
  - publier une photo, une vidéo, plusieurs photos ;
  - la story suivante et précédente ;
  - la notification de refus qui ouvre la raison ;
  - changer sa photo de profil ;
  - s'abonner depuis le profil d'un créateur ;
  - répondre à un commentaire, l'aimer, l'épingler ;
  - « Défier » qui affiche « Bientôt ».
- Goldens, dans les deux thèmes sauf pour la visionneuse de story (toujours sombre) :
  - `publier`, `publier-plusieurs` ;
  - `story-visionneuse` ;
  - `mon-profil`, `mes-votes` ;
  - `profil-createur` ;
  - `abonnes` ;
  - `commentaires-reponses` ;
  - `publication-refusee`.

  Suis les règles des goldens d'AGENTS.md, et ouvre chaque image avant de la livrer.
- Compare chaque golden à sa maquette et liste les écarts dans le compte rendu.

## Essai du fondateur

Claude pose les photos de profil et de couverture générées par le fondateur sur Orion, Nova et Votant_Essai (`.local/medias-essai/profils/`), et les valide dans la régie.

1. Construire et installer : `scripts/construire-apk.sh emulateur --installer`.
2. **Les photos partout :** le fil, les commentaires, le profil d'Orion et celui de Nova montrent leurs vraies photos de profil et de couverture.
3. **Ma photo :** depuis ton compte, choisis une photo de profil et une couverture. Tu les vois tout de suite, avec « En attente de validation ». Claude les valide, puis elles s'affichent partout.
4. **Publier :** une photo, puis une vidéo, puis 3 photos. Chacune affiche « En attente de validation » sur ton profil. Claude valide la première et refuse la deuxième avec une raison : tu reçois les deux notifications, et la deuxième ouvre la raison.
5. **Une story :** publie-la depuis « Mon story », puis regarde les stories d'Orion et de Nova (toucher à droite, à gauche, glisser vers le bas).
6. **Le profil d'Orion :** « S'abonner » devient « Abonné » ; « Défier » affiche « Bientôt » ; les abonnés et les abonnements s'affichent.
7. **Les commentaires :**
   - réponds au commentaire de quelqu'un, puis aime un commentaire ;
   - depuis le compte d'Orion, aime ton commentaire sous sa publication : « ❤ par Orion » apparaît ;
   - toujours depuis le compte d'Orion, épingle un commentaire.
8. Refaire 2, 4 et 7 en thème clair.

## Fin du lot : le PDF

Quand le fondateur dit « lot 4 validé », suis la partie « Fin du lot » de la fiche L-001, avec les numéros `4-1` à `4-6`, et `captureClair` pour les écrans parlants.

## Compte rendu

_À remplir par Copilot : étapes réalisées, fichiers, migrations, vérifications (avec le résultat de la suite complète), écarts restants avec les maquettes, questions._
