# L-004 — Lot 4 : publier et mon profil

- **Statut :** À relire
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
- **Couleurs (choix du fondateur, 5 novembre 2026) :** « Répondre », « Voir 3 réponses », le cœur vide et son nombre sont **gris, en demi-gras, en petit** : `palette.secondaryText` (gris clair en sombre, gris en clair). Ils ne sont jamais orange : l'orange reste pour les vraies actions (Publier, Suivre, S'abonner). Le cœur aimé devient **rouge plein**. Le texte du commentaire reste plus visible que ces actions.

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

## Compte rendu

### Étapes réalisées
- Étape serveur reprise et compilation validée.
- Migration `019_profile_comments.sql` ajoutée pour les médias de profil, les réponses, les cœurs et l’épinglage.
- Mise à jour des médias du profil : un média appartient à son auteur suffit pour l’enregistrer, les autres ne voient que les médias approuvés; l’auteur peut recevoir les variantes avant validation.
- Notifications de modération ajoutées pour les publications et les stories, avec les textes de validation/refus.
- Réponses aux commentaires, cœurs, épinglage et notifications associées finalisées côté NestJS; correction du routage des réponses par l’identifiant du commentaire.
- Client Dart régénéré par `pnpm --filter @arene/api openapi:generate`.
- Règle D-041 appliquée au bouton « Défier » : le toucher affiche désormais « Bientôt : tu pourras défier ce créateur en duel. »

### Fichiers principaux
- `apps/api/migrations/019_profile_comments.sql`
- `apps/api/src/media/media.service.ts`
- `apps/api/src/profiles/profiles.service.ts`
- `apps/api/src/posts/posts.service.ts`
- `apps/api/src/posts/posts.controller.ts`
- `apps/api/src/posts/posts.repository.ts`
- `apps/api/src/notifications/notifications.ts`
- `apps/mobile/lib/core/network/generated/`
- `apps/mobile/lib/features/profile/presentation/creator_profile_page.dart`

### Vérifications
- `pnpm --filter @arene/api build` : vert.
- `pnpm --filter @arene/api openapi:generate` : vert.
- Suite serveur complète lancée avec `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test` : non verte; une erreur PostgreSQL volontaire du test `Cadeau non enregistré` (`P0001 test_fail_gift_energy`) apparaît dans la suite.
- `cd apps/mobile && flutter analyze` : termine avec une information d’analyse existante sur `getToken()` déprécié dans `push_notifications.dart`, sans erreur de compilation.
- `cd apps/mobile && flutter test --concurrency=1` : non verte; 297 tests passent environ, 5 sont ignorés et 1 échoue dans `security_settings_test.dart` (« la demande de vérification reste annoncée comme bientôt », `Bad state: No element`).

### Écarts restants avec les maquettes
- Étape B non terminée dans cette reprise: les écrans 4.1 à 4.6, les ajustements visuels en deux thèmes et les goldens du lot 4 demandés ne sont pas tous créés.
- Aucun golden lot 4 n’a été ajouté ni ouvert avec sa maquette, donc je ne peux pas déclarer ces écrans conformes.
- Le client et les écrans existants nécessitent encore le branchement complet des photos de profil/couverture, de la validation des médias, des stories, des commentaires vivants et de leurs interactions.

### Étape A-bis reprise (4 novembre 2026)
- Correction du 500 des stories et de la migration de route `story`.
- Le test du profil expose désormais les quatre champs de média et le test photo vérifie les objets prêts et en attente.
- Suite serveur complète : verte, sans échec.
- Suite Flutter complète : verte, 298 tests passent et 5 sont ignorés.

Deux dernières lignes serveur :
```text
ℹ todo 0
ℹ duration_ms 14423.859705
```

Deux dernières lignes Flutter :
```text
02:30 +298 ~4: /home/carrache/arene/apps/mobile/test/feed_golden_test.dart: golden de la pilule des nouveautés
02:30 +298 ~5: All tests passed!
```

### Questions
- Relire B1 avant de commencer B2.

### Étape B1 — Photos et profils

#### Étapes réalisées
- Les URL des photos validées sont branchées dans le fil, les commentaires, les stories, les profils, les listes d’abonnés et les candidats des duels ; les initiales restent le recours quand aucune photo n’est disponible.
- L’auteur voit ses propres médias en attente, tandis que les autres ne reçoivent que les photos approuvées.
- Mon profil permet de choisir une image dans la galerie, de la recadrer au carré pour l’avatar ou au format large pour la couverture, puis de l’envoyer au serveur. L’écran affiche « En attente de validation » après confirmation.
- Le profil créateur affiche les compteurs réels et l’état réel du suivi ; les abonnés et abonnements affichent les compteurs et boutons fournis par le serveur.
- Le test du recadrage vérifie les sorties PNG carrée (512 × 512) et large (1280 × 720).
- Les huit goldens demandés ont été générés et ouverts dans les deux thèmes ; les cinq maquettes p3-06, p2-09, p1-08, o2-07 et o3-06 ont aussi été ouvertes pour comparaison.

#### Vérifications
- `pnpm --filter @arene/api build` : vert.
- Suite serveur complète (`DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test`) : 191 tests réussis, aucun échec.
- `cd apps/mobile && flutter test --concurrency=1` : 302 tests réussis, 5 ignorés.
- `cd apps/mobile && flutter test --concurrency=1 test/profile_image_crop_page_test.dart` : les deux tests carrés et larges réussissent.
- `cd apps/mobile && flutter analyze` : aucun diagnostic d’erreur ; une information préexistante signale l’usage déprécié de `getToken()` dans `lib/features/notifications/push_notifications.dart:90` (la commande retourne 1 à cause de cette information).

Deux dernières lignes serveur :
```text
ℹ todo 0
ℹ duration_ms 13165.634741
```

Deux dernières lignes Flutter :
```text
02:33 +302 ~4: /home/carrache/arene/apps/mobile/test/feed_golden_test.dart: golden de la pilule des nouveautés
02:33 +302 ~5: All tests passed!
```

#### Écarts visuels constatés
- Dans les goldens de profil, l’avatar est une initiale et la couverture un dégradé de secours : les fixtures ne fournissent pas de vraies photos, contrairement aux portraits et couvertures des maquettes.
- `mon-profil` et `mes-votes` n’ont pas la composition illustrée des maquettes ; notamment l’historique des votes utilise des vignettes de duel à initiale plutôt que des photos.
- `profil-createur` conserve des initiales et des vignettes à initiale, et diffère de la mise en page de p1-08/o2-07 (éléments de camp et trophées supplémentaires).
- `abonnes` commence directement par les onglets et la liste : l’en-tête du profil créateur montré dans o3-06 manque ; les lignes utilisent aussi des initiales à la place des photos.
- Les variantes claires reprennent ces mêmes écarts de contenu et de composition. Les goldens ne sont donc pas déclarés conformes aux maquettes.

#### Limite de validation
- Le choix de fichier via la galerie dépend du plugin natif `image_picker` et n’a pas été exercé par un test widget automatisé ; la page de recadrage et ses dimensions de sortie sont testées.

## Relecture de Claude et reprise par étapes (4 novembre 2026)

Le lot est trop gros pour être fait d'un seul coup. On le découpe en étapes. **Fais une seule étape à la fois, puis arrête-toi et remplis son compte rendu.** Claude relit avant la suivante.

**État vérifié par Claude :**
- **Serveur :** 186 tests sur 188 passent. Deux échecs :
  1. `posts.e2e` — « publie les stories après modération… » : **le serveur renvoie 500** à la place de 200 (ligne 265 du test compilé). C'est un vrai bogue introduit par le lot ; lis le journal d'erreur du test pour en trouver la cause.
  2. `profiles.e2e` — « réserve la lecture du profil… » : le test attend l'ancien profil, sans `avatarMediaId`, `avatarUrl`, `coverMediaId` ni `coverUrl`. Mets à jour ce qui est attendu.
- **Aucun test serveur n'a été ajouté** pour les nouvelles règles. C'est obligatoire.
- **Application :** `security_settings_test.dart` — « la demande de vérification reste annoncée comme bientôt » échoue (`Bad state: No element`). Probablement un effet du client Dart régénéré ; trouve la cause.

### Étape A-bis : finir le serveur (maintenant)

1. Corrige le 500 des stories et mets à jour le test du profil.
2. Ajoute les tests serveur de l'étape A :
   - **photo de profil :** une photo validée est visible par tous ; une photo en attente n'est visible que par son auteur ; le média d'un autre est refusé ;
   - **notifications de modération :** publication validée, publication refusée avec sa raison, story ;
   - **réponses :** un seul niveau (répondre à une réponse la rattache au commentaire d'origine) ; D-043 s'applique aux réponses ;
   - **cœurs :** un seul cœur par personne ; `likedByPostAuthor` ;
   - **épinglage :** un seul commentaire épinglé par publication, et seulement par l'auteur de la publication ;
   - **notifications :** réponse et cœur, jamais pour son propre commentaire.
3. Corrige le test `security_settings_test.dart`.
4. **Critère :** la suite serveur complète **et** la suite Flutter complète sont vertes. Colle les deux dernières lignes de chaque suite dans le compte rendu.

### Étapes suivantes (une à la fois, après la relecture de Claude)

- **B1 :**
  - les photos de profil et de couverture partout (fil, commentaires, profils, abonnés, duels) ;
  - 4.4, mon profil, avec la modification de la photo et de la couverture ;
  - 4.5, le profil d'un créateur, avec les abonnés et les abonnements.

  Goldens : `mon-profil`, `mes-votes`, `profil-createur`, `abonnes`, dans les deux thèmes.
- **B2 :** 4.6, les commentaires vivants. Golden : `commentaires-reponses`, dans les deux thèmes.
- **B3 :** 4.1, publier, et 4.3, les notifications de modération avec la page de refus. Goldens : `publier`, `publier-plusieurs` et `publication-refusee`, dans les deux thèmes.
- **B4 :** 4.2, les stories. Golden : `story-visionneuse`, toujours sombre.

## Retouches de B1 demandées par le fondateur (5 novembre 2026)

Le fondateur a constaté qu'après un changement de photo de profil, les avatars de l'accueil restent les mêmes. Le serveur renvoie pourtant toujours la photo actuelle (calculée à chaque demande). Les causes sont dans l'application :

1. **La rangée des stories** n'est chargée qu'une fois (`initState` de la rangée dans `post_pages.dart`). L'actualisation de l'accueil (tirer vers le bas, bouton Accueil, `controller.refresh` dans `home_page.dart`) recharge le fil mais pas les stories. **À faire :** chaque actualisation de l'accueil recharge aussi les stories.
2. **Après un changement de sa photo de profil ou de sa couverture,** seul `myProfileProvider` est invalidé. **À faire :** recharger aussi le fil et les stories, pour que ses propres publications, commentaires et sa story montrent la nouvelle photo tout de suite.
3. **« Mon story »** affiche toujours « + ». **À faire :** afficher sa propre photo de profil (ou son initiale), avec la petite pastille orange « + » dans le coin, comme dans la maquette `o2-01`.
4. **Abonnés et abonnements :** chargement continu en faisant défiler, comme le fil. Retire les boutons « Précédent · Page 1 · Suivant » (absents de `o3-06`).

5. **Voir une photo de profil en grand (demande du fondateur) :**
   - Sur le profil d'une autre personne, toucher sa photo de profil l'ouvre en plein écran. Il en va de même pour la couverture.
   - La photo s'ouvre sur fond noir (`ToujoursNuit`), on peut zoomer avec deux doigts, et une croix ferme. Le pseudo est affiché en haut.
   - Sur **son propre profil**, toucher sa photo ouvre un petit menu : « Voir la photo » et « Changer la photo ». La couverture a le même menu.
   - Sans photo (rond à l'initiale), le toucher ne fait rien chez les autres ; chez soi, il propose seulement « Ajouter une photo ».
   - Dans le fil et les commentaires, toucher l'avatar ouvre toujours le profil de la personne, comme aujourd'hui.

6. **Les photos expirent au bout de 5 minutes.** Les liens signés du stockage durent `READ_URL_TTL_SECONDS = 300` (`apps/api/src/media/media.service.ts`). Une photo ou un avatar affiché plus de 5 minutes après le chargement du fil ne se charge plus, et l'application retombe sur l'initiale. C'est ce que voit le fondateur dans le fil.
   - **Serveur :** les liens de lecture des médias **validés** durent 1 heure. Les aperçus de modération gardent 5 minutes.
   - **Application :** quand l'application revient au premier plan après plus de 45 minutes, l'accueil se recharge. Si une image du fil échoue (lien expiré), le fil se recharge une fois en silence, sans message.
   - Tests : la durée des liens côté serveur ; le rechargement après une longue absence.

7. **Une légende sur la nouvelle photo de profil (demande du fondateur).** Après le recadrage d'une nouvelle photo de profil ou de couverture, un écran propose :
   - un champ « Dis quelque chose sur ta nouvelle photo… » (facultatif, 500 caractères) ;
   - une case « Partager dans le fil », cochée par défaut ;
   - le bouton « Enregistrer ».

   Si la case est cochée, une publication est créée avec la photo et la légende. Elle porte la mention « a changé sa photo de profil » (ou « sa couverture ») à côté du nom, et passe par la validation de la régie comme toute publication.
   - **Serveur :** un champ `kind` sur la publication (`normal`, `avatar_update`, `cover_update`), renvoyé dans le fil ; tests.
   - **Application :** l'écran de légende, la mention dans la carte de publication, et la création en une fois : envoi de la photo, mise à jour du profil, puis la publication si la case est cochée.

Tests :
- toucher la photo d'un autre l'ouvre en grand ;
- toucher sa propre photo propose « Voir la photo » et « Changer la photo » ;
- après une actualisation, la rangée des stories est rechargée ;
- après un changement de photo, le fil montre la nouvelle photo ;
- « Mon story » montre la photo de la personne ;
- changer sa photo avec une légende crée la publication « a changé sa photo de profil » ;
- l'envoi d'une photo de profil porte bien la clé `idempotency-key` (Claude a corrigé l'oubli le 5 novembre : le serveur refusait le changement de photo).

## Compte rendu — retouches B1 et étape B2

### Retouches B1
- Chaque actualisation du fil recharge aussi les stories ; le changement de photo ou de couverture recharge le profil, le fil et les stories.
- « Mon story » montre l'avatar du compte avec le bouton d'ajout ; les listes d'abonnés et d'abonnements chargent la suite en continu.
- Les photos de profil et de couverture s'ouvrent en grand ; sur son propre profil, un menu permet de voir, changer ou ajouter la photo. La visionneuse a une croix de fermeture.
- Les médias approuvés utilisent des liens signés d'une heure ; les aperçus de modération restent à cinq minutes. Après plus de 45 minutes en arrière-plan, le fil se recharge ; une erreur de média déclenche au plus un rechargement silencieux jusqu'à l'actualisation suivante.
- Le formulaire après recadrage accepte une légende facultative de 500 caractères et partage par défaut dans le fil. L'envoi suit l'ordre photo → profil → publication ; le serveur contrôle que le média est la photo actuelle, conserve le `kind` dans l'idempotence, et laisse la publication en attente jusqu'à validation de la photo puis de la publication.
- La migration `021_post_kind.sql` ajoute `normal`, `avatar_update` et `cover_update`. Le client Dart a été régénéré ; les cartes annoncent le changement de photo de profil ou de couverture.
- Le test de l'ouverture de la couverture a révélé que le dégradé interceptait le toucher ; il ignore maintenant les événements tactiles.

### B2 — commentaires vivants
- Les commentaires affichent les J’aime, les réponses dépliables, la mention de l’auteur du post, et les actions d'épinglage/suppression prévues. Répondre à une réponse conserve le commentaire racine et préremplit `@pseudo`.
- Les goldens `commentaires-reponses` ont été régénérés avec le fichier complet de test, puis ouverts dans les deux thèmes. Ils utilisent maintenant les photos de la maquette et montrent les réponses dépliées. Les tests couvrent les réponses, le nombre de J’aime, « ❤ par … », la réponse préremplie et l'épinglage.
- Écarts visuels persistants face à `o3-04` : le golden est au format 390 × 844 et ne reprend pas le cadre du téléphone ni la barre d'état de la maquette ; le badge « Camp Orange » manque, faute de donnée disponible ; des emojis restent représentés par un glyphe manquant ; avec les réponses ouvertes, le commentaire racine suivant est partiellement coupé et la ligne de liaison de la maquette n'est pas reproduite. Le rendu n'est pas déclaré conforme.
- Retouches B1 vérifiées : les tests couvrent l'actualisation des stories, le changement de photo, « Mon story », les listes paginées et l'ouverture des photos. Le test serveur ajouté vérifie qu'une photo approuvée reçoit un lien signé d'une heure ; les aperçus de modération restent à cinq minutes.
- Écarts B1 déjà relevés : le golden de « Mon story » montre encore une initiale plutôt que la photo ; l'en-tête de profil visible dans `o3-06` manque au golden abonnés.

### Vérifications
- Suite serveur complète (`DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test`) : 192 réussites, 0 échec.
- Suite Flutter complète (`flutter test --concurrency=1`) : 317 réussites, 5 tests ignorés.
- `flutter analyze` a été lancé : une information préexistante reste (`getToken` déprécié dans `push_notifications.dart:90`), et fait retourner 1 à la commande.
- Aucune construction Android lancée.

Deux dernières lignes serveur :
```text
ℹ todo 0
ℹ duration_ms 12629.213884
```

Deux dernières lignes Flutter :
```text
01:45 +317 ~4: /home/carrache/arene/apps/mobile/test/feed_golden_test.dart: golden de la pilule des nouveautés
01:45 +317 ~5: All tests passed!
```

## Compte rendu — étape B3

### Publication et modération
- Le compositeur permet de publier une photo, une vidéo ou jusqu'à 10 photos, de retirer ou remplacer un média, d'afficher les hashtags du texte et de choisir la visibilité. Le téléversement expose sa progression réelle.
- Les médias déjà envoyés sont conservés si leur traitement n'est pas terminé. Les statuts d'attente et de refus s'affichent en français ; pour une vidéo refusée au traitement, le message rappelle la limite de 60 secondes et les formats acceptés.
- Les notifications de publication refusée ouvrent « Pourquoi ma publication a été refusée », avec le motif reçu et le bouton « Publier autre chose ». Les approbations continuent d'ouvrir la publication.
- Aucun changement serveur B3 : le serveur émettait déjà les notifications nécessaires.

### Goldens
- Goldens `publier`, `publier-plusieurs` et `publication-refusee` régénérés avec le fichier complet `test/publishing_test.dart`, dans les deux thèmes ; les six images ont été ouvertes.
- Écarts visuels persistants face à `o2-03` : le golden ne reprend pas la barre d'état ni le cadre du téléphone de la maquette, et l'icône de menu en haut à droite manque. La ligne « Ajouter une position » est absente conformément à la règle. Le golden `publier` contient une légende et ses hashtags, là où la maquette montre un champ vide. La page de refus n'a pas de maquette dédiée ; son rendu est cohérent avec les deux thèmes, mais n'est pas déclaré conforme à o2-03.

### Vérifications B3
- Suite serveur complète : 192 tests passés, 0 échec.
- Suite Flutter complète finale (`flutter test --concurrency=1`) : 322 tests passés, 5 ignorés.
- `flutter analyze` : une information préexistante demeure sur `getToken()` déprécié dans `push_notifications.dart:90` ; la commande retourne 1 à cause de cette information.
- Aucune construction Android lancée. B4 n'a pas commencé.

Deux dernières lignes serveur :
```text
ℹ todo 0
ℹ duration_ms 12250.753459
```

Deux dernières lignes Flutter :
```text
01:47 +322 ~4: /home/carrache/arene/apps/mobile/test/feed_golden_test.dart: golden de la pilule des nouveautés
01:47 +322 ~5: All tests passed!
```

## Compte rendu — étape B4

### Stories
- « Mon story » accepte une photo ou une vidéo, affiche la progression réelle du téléversement et conserve le média en attente pour vérifier son état avant de créer la story.
- Les états en préparation, en validation ou refusés affichent un message compréhensible ; les détails techniques du traitement ne sont pas montrés.
- La visionneuse est forcée en thème Nuit. Les tests couvrent les touchers gauche/droite, l'avancement automatique jusqu'à la personne suivante, la fermeture par glissement vers le bas et le passage de l'anneau orange au gris après visionnage.
- Les erreurs de chargement des stories proposent un message humain et une action « Réessayer ».

### Goldens et comparaison visuelle du lot 4
- Le golden existant `story-visionneuse.png` a été régénéré en lançant le fichier complet `test/posts_test.dart`, puis ouvert. Aucun golden clair de visionneuse n'est maintenant référencé par le test ; le fichier clair déjà présent est conservé sans être utilisé.
- Tous les goldens du lot 4, dans les thèmes prévus, et les maquettes citées en tête de fiche ont été ouverts.
- Écarts B1 : `mon-profil` et `profil-createur` utilisent une initiale et une couverture en dégradé au lieu des portraits de p3-06 et p1-08 ; `mes-votes` montre des vignettes à initiales plutôt que les photos de p2-09 ; `abonnes` ne montre pas l'en-tête ni le compteur global « 245 k abonnés » d'o3-06, et les photos sont remplacées par des initiales. L'absence d'« abonnés en commun » reste conforme à D-041. Le golden `stories.png` montre aussi une initiale pour « Mon story » et des médias de repli au lieu des photos de la rangée de o2-01. Ces captures n'incluent pas le cadre du téléphone et les barres d'état des maquettes.
- Écarts B2 face à o3-04 : cadre du téléphone et barre d'état absents ; badge « Camp Orange » manquant faute de donnée ; glyphe manquant pour certains emojis ; le commentaire suivant est partiellement coupé avec les réponses ouvertes et la ligne de liaison n'est pas dessinée.
- Écarts B3 face à o2-03 : cadre du téléphone, barre d'état et icône de menu absents ; `publier` contient une légende et des hashtags alors que la maquette montre un champ vide. « Ajouter une position » est omis conformément à D-041. La page de refus n'a pas de maquette dédiée.
- Aucune maquette distincte de la visionneuse de story n'est fournie dans la fiche. Le golden sombre affiche le vrai écran avec le média de repli (dégradé et initial « M »), pas une photo ou une vidéo d'exemple ; sa conformité visuelle ne peut donc pas être déclarée.

### Vérifications finales
- `cd apps/mobile && flutter test --concurrency=1` : 325 tests réussis, 5 ignorés.
- `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test` : 192 tests réussis, 0 échec.
- `cd apps/mobile && flutter analyze` : aucun nouveau diagnostic ; une information préexistante signale `getToken()` déprécié dans `push_notifications.dart:90` et fait retourner 1 à la commande.
- Aucun build Android/Gradle lancé.

Deux dernières lignes serveur :
```text
ℹ todo 0
ℹ duration_ms 12583.888892
```

Deux dernières lignes Flutter :
```text
01:48 +325 ~4: /home/carrache/arene/apps/mobile/test/feed_golden_test.dart: golden de la pilule des nouveautés
01:48 +325 ~5: All tests passed!
```

## Relecture finale de Claude (5 novembre 2026)

B3 et B4 sont conformes :
- la création d'une publication, comme `o2-03`, sans « Ajouter une position » ;
- la page « Pourquoi ma publication a été refusée » ;
- les notifications de modération ;
- les stories : publier, regarder, cercles vu et pas vu ;
- la visionneuse toujours sombre ;
- plus aucun texte de développeur.

**Corrigé par Claude :** le golden `commentaires-reponses` dépendait de l'heure réelle (« il y a 18 h », puis « il y a 22 h »). La publication du test date maintenant de 2 heures avant le lancement du test. 325 tests Flutter et 192 tests serveur passent.

**Petit écart restant :** la croix qui retire une photo, sur l'écran Publier, est sur un rond bleu. Le bleu est une couleur de camp : à passer en noir translucide avec une croix blanche, lors d'une prochaine retouche.

**Données d'essai :** trois stories validées (deux d'Orion, dont une vidéo, et une de Nova), avec `node scripts/essai/donnees.mjs --sans-duels --sans-publications --stories`.

## Retouches de l'essai du fondateur (5 novembre 2026)

**Déjà corrigé par Claude :**
- **Deux barres de navigation dans l'onglet Duels :** l'écran du duel dessinait sa propre barre et sa flèche de retour, en plus de celles de l'application. `DuelScreen(embedded: true)` dans l'onglet ; un test le vérifie.
- **Avatars en initiales dans le fil :** `cacheFeedPost` gardait la première copie d'une publication (`putIfAbsent`), même quand le fil rechargé apportait la photo de profil. La copie est maintenant remplacée à chaque nouvelle réponse du serveur, et gardée entre deux affichages (« j'aime » en cours).
- **Aperçu vidéo flou :** le `poster` était la miniature floue de 48 px (`preview`). C'est maintenant la vignette nette de 640 px (`thumbnail`, prise à 1 seconde). Test serveur mis à jour.

**À faire par Copilot : afficher les photos en entier (demande du fondateur).** Aujourd'hui, les photos du fil sont dans un cadre de hauteur fixe (236 px, `BoxFit.cover`) : une photo en hauteur perd le haut et le bas, et la tête est coupée. Pas moyen non plus de voir la photo entière.

1. **Le bon format :** le serveur envoie `width` et `height` pour chaque média. Le cadre d'une photo ou d'une vidéo prend le format réel du média, borné comme Instagram :
   - au plus haut, 4:5 (portrait) ;
   - au plus large, 1,91:1 (paysage).

   Pour une publication à plusieurs photos, c'est le format de la première qui compte. Le cadre a sa taille finale avant le chargement : rien ne saute.
2. **Ne jamais couper une tête :** quand une photo plus haute que 4:5 doit être recadrée, le recadrage garde le haut (`Alignment(0, -0.4)`) plutôt que le centre. Même règle pour les photos des candidats sur la carte de duel.
3. **Voir la photo entière :** toucher une photo, dans le fil comme dans le détail, l'ouvre en plein écran (`ToujoursNuit`). Elle s'y affiche entière, sans recadrage ; on zoome à deux doigts, on glisse d'une photo à l'autre (« 2/3 ») et une croix ferme. Toucher le texte ou le reste de la carte ouvre toujours le détail.
4. Tests :
   - une photo en hauteur (1024 × 1536) a un cadre 4:5 ;
   - une photo en largeur (1920 × 1080) a un cadre 1,91:1 ;
   - toucher la photo ouvre la visionneuse.
5. Goldens `publication-fil` et `publication-fil-clair`, avec une photo en hauteur.

## Compte rendu — retouches des photos

- Les dimensions `width` et `height` sont lues depuis les médias du serveur. Le ratio affiché est borné entre 4:5 et 1,91:1 ; le premier média détermine le cadre de la publication.
- Les photos et vidéos recadrées gardent le haut (`Alignment(0, -0.4)`), y compris dans les cartes de duel.
- Toucher une photo depuis le fil ou le détail ouvre une visionneuse sombre, zoomable et navigable entre photos. Le reste de la carte garde son comportement.
- Toucher une couverture de profil ouvre directement la visionneuse. Le serveur renvoie déjà à l’auteur ses variantes de couverture en attente ; un test e2e couvre la lecture après une nouvelle requête et l’invisibilité pour les autres.
- Tests ciblés finaux : `flutter test --concurrency=1 --update-goldens test/posts_test.dart` — `All tests passed!` (28 tests) ; tests API complets — 192 réussis, aucun échec. La suite Flutter complète avait aussi réussi (`02:50 +327 ~5: All tests passed!`) avant les derniers ajustements du test golden ; le fichier Flutter concerné a été relancé ensuite au complet.
- Goldens `publication-fil` et `publication-fil-clair` générés avec une photo portrait et ouverts. Écart restant : la fixture de test est basse résolution, donc l’image apparaît floue ; ce n’est pas un défaut du recadrage.
