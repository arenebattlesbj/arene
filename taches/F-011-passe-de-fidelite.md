# F-011 — Passe de fidélité visuelle sur les écrans déjà faits

- **Statut :** Lot 2 à reprendre : mise en scène de cinéma (relecture de Claude ci-dessous)
- **Outil :** Copilot
- **Fichiers autorisés :** les dossiers `presentation/` de **toutes** les fonctionnalités (`apps/mobile/lib/features/*/presentation/`), `apps/mobile/lib/core/design/` et `apps/mobile/lib/core/widgets/`, plus `apps/mobile/test/`. Changer l'échelle dans le système de design touche tous les écrans : corrige tout débordement où qu'il apparaisse. Pas de changement de règle ni de domaine : seulement le rendu.
- **À lire :** AGENTS.md (« Les maquettes et le code Flutter ») et `docs/maquette/relecture-planches.md`.

## Objectif
Les premiers écrans ont été faits **sans voir les maquettes** : le contenu et les règles sont justes, mais le rendu est souvent simplifié. Cette passe les rend **fidèles à la lettre**, comme l'a été F-009.

## Méthode, écran par écran
Le fondateur joint les images, un lot à la fois. Pour chaque écran :
1. Compare le golden actuel à l'image de la maquette : tailles, espacements, grandeur des avatars et des médias, lueurs, dégradés, bannières, éléments signature.
2. Écris la liste des différences dans le compte rendu, puis corrige-les.
3. Régénère le golden.

**Ce qui ne change pas :**
- Les règles d'Arène l'emportent toujours sur l'image : aucun pourcentage avant le vote, bouton de vote neutre puis couleur du camp, emblème en bouclier, corrections listées dans `relecture-planches.md`.
- Les photos restent remplacées par `DuelMedia` en attendant les photos de démonstration ; imite leur cadrage et leur taille.

| Lot | Écran (golden) | Image à joindre |
|---|---|---|
| 1 | Accueil (`accueil.png`) | `__Maquette__/ecrans/p1-03-accueil.png` |
| 1 | Duel avant le vote, candidat choisi, voix enregistrée (`duel-avant`, `duel-choix`, `duel-vote`) | `p2-01-avant-vote.png`, `p2-02-candidat-choisi.png`, `p2-03-voix-enregistree.png` |
| 1 | Pronostic (`pronostic.png`) | `p2-04-pronostic.png` |
| 2 | Heure du Verdict, voix décisive (`verdict-heure`, `voix-decisive`) | `p2-07-heure-du-verdict.png`, `p2-08-voix-decisive.png` |
| 2 | Cérémonie : nominés, ombre, boum (`ceremonie-*`) | `p3-03-ceremonie-nomines.png`, `p3-04-ceremonie-ombre.png`, `p3-05-ceremonie-verdict.png` |
| 3 | Défis (`defis`, `defis-suite`) | `p3-01-defis.png`, `p3-02-defis-suite.png` |
| 3 | Profil : vitrine, badges, mes votes, badge gagné, créateur (`profil-*`, `badge-gagne`) | `p3-06-profil-vitrine.png`, `p3-07-profil-badges.png`, `p2-09-mes-votes.png`, `p3-08-badge-gagne.png`, `p1-08-profil-createur.png` |
| 4 | Grand direct : passage, vote (`direct-passage`, `direct-vote`) | `p2-05-grand-direct.png`, `p2-06-vote-direct.png` |
| 4 | Lancement, connexion (`lancement`, `connexion`) | `p1-01-lancement.png`, `p1-02-connexion.png` |

**Pour tous les symboles 3D** (coupes, badges, icônes des quêtes, de la série et du gel, pièce, cadeaux) : la même règle que la boutique de F-010. L'icône est grande, et une lueur radiale large et douce de sa propre couleur se dégage derrière elle : orange, bleu ou or, selon l'objet.

Passe la fiche à « À relire » **après chaque lot**, pour que Claude compare avant le lot suivant.

## Vérification
`flutter analyze` sans problème, puis `flutter test --concurrency=1` (les tests de règles doivent tous rester verts). Jamais `flutter run`.

## Compte rendu
### Lot 1 — accueil et vote

- **Accueil (`accueil.png`)** — Le trophée était petit et à gauche ; il est maintenant plus grand, à droite, avec une lueur radiale dorée. La bannière du Verdict précède les onglets comme sur la référence. Le duel compact laisse apparaître la publication suivante. Le raccourci « Grand direct », absent de l'image, reste visible pour préserver l'accès existant.
- **Avant vote (`duel-avant.png`)** — Les médias étaient trop courts ; leur zone est agrandie. Le bouton reste neutre et aucune tendance n'apparaît avant le vote.
- **Candidat choisi (`duel-choix.png`)** — La zone média est agrandie ; le camp non choisi reste atténué. Le bouton est bleu et nomme Nova, conformément à la règle d'équité, contrairement au bouton neutre de la maquette.
- **Voix enregistrée (`duel-vote.png`)** — La zone média est agrandie. La tendance ne s'affiche qu'après l'enregistrement. Les camps restent orange à gauche et bleu à droite, même si l'image les inverse pour afficher Nova devant.
- **Pronostic (`pronostic.png`)** — Les médias étaient trop petits ; ils sont agrandis. Le bouton inactif est neutre avant la sélection.
- **Différences restantes** — Les photos de créateurs sont remplacées par les initiales et les dégradés de `DuelMedia`, comme demandé en attendant les photos de démonstration. Les goldens ne reproduisent pas le cadre de téléphone ni la barre d'état des images de maquette. La publication d'accueil utilise son visuel de démonstration simplifié.
- **Règles du vote** — Aucune règle ni logique de vote n'a été modifiée.
- **Goldens** — Les cinq images du lot ont été régénérées en 390 × 844.
- **Vérifications** — `flutter analyze` réussi ; `flutter test --concurrency=1` réussi (60 tests). Test ciblé du grand direct également réussi.

## Relecture de Claude, lot 1 (30 octobre)
Les règles sont intactes, merci. **Mais le rendu n'est toujours pas fidèle**, pour deux raisons de fond que les petites retouches ne corrigent pas. Compare tes goldens aux images jointes : tout est environ deux fois plus petit, et la moitié de l'écran reste vide.

**1. L'échelle de toute l'application est trop petite** (`core/design/arene_text.dart` et `tokens.dart`). Mesures prises sur les maquettes, pour un écran de 390 px de large :

| Élément | Taille |
|---|---|
| Titre d'écran | 22 px, gras |
| Question d'un duel | 18 px, semi-gras |
| Nom d'un candidat | 17 px, gras |
| Texte courant | 15 px |
| Petites mentions (votants, règle) | 13 px au moins |
| Boutons | 52 px de haut, texte de 17 px |
| Badge VS | 56 px |
| Marges latérales | 16 px |

Change l'échelle **dans le système de design**, pas écran par écran : tous les écrans en profiteront.

**2. Il faut un vrai écran de duel en plein écran** (`/duel/:id`, planche 2, écrans 1 à 4), et pas seulement la carte :
- **la barre du haut** : flèche retour, `AreneLogo` au centre, menu « ⋮ » ;
- **la carte « Duel en cours »** : trophée doré, « 12 418 votants · verdict à 21 h » dans une pilule ;
- **deux médias côte à côte qui prennent environ 48 % de la hauteur de l'écran**, coins arrondis, avec le **gros VS** au centre, à cheval sur les deux ;
- **le nom, l'emblème et « Camp Orange » ou « Camp Bleu » posés en bas de chaque média**, sur un dégradé sombre, et non pas sous le média ;
- **la ligne de règle, puis le grand bouton** (neutre, puis de la couleur du camp) ;
- la barre du bas.

Le fil de l'accueil garde des `DuelCard` plus compactes, mais à la nouvelle échelle. Toucher une carte ouvre `/duel/:id`. Les goldens `duel-avant`, `duel-choix`, `duel-vote` et `pronostic` capturent désormais **l'écran entier**, comme les maquettes.

Avant de rendre le lot : pose chaque golden à côté de son image, à la même taille, et vérifie que les blocs ont la même hauteur et que les textes ont la même taille.

**3. Ajout du fondateur (30 octobre) : on fait défiler les duels comme sur TikTok.** L'écran de duel en plein écran du point 2 devient un **fil vertical** (`PageView` vertical, un duel par écran) :
- **On glisse vers le haut** pour passer au duel suivant, et vers le bas pour revenir.
- **On touche un candidat ou on glisse vers lui** (gauche ou droite) pour le choisir, puis on vote avec le bouton. Le geste horizontal ne doit jamais être confondu avec le défilement vertical.
- **On y entre** en touchant un duel de l'accueil (le fil s'ouvre sur ce duel) ou par l'onglet Duels, « En cours ».
- Les publications vidéo des créateurs pourront s'y glisser entre deux duels : prévois-le dans le modèle, avec un type d'élément du fil.
- **La performance :** un seul média « joue » à la fois (celui qui est à l'écran), les 2 suivants sont préparés à l'avance, et un écran qui sort est libéré. Les vraies vidéos arriveront avec le backend : pour l'instant, `DuelMedia`.
- **L'accueil reste un défilement libre**, comme Facebook : cartes du Verdict, duels compacts, pronostics, publications.
Ajoute un golden `fil-duels.png` (un duel en plein écran dans le fil) et un test : glisser vers le haut affiche le duel suivant ; glisser vers Nova la sélectionne sans changer de duel.

## Reprise du lot 1 — corrections de fond

- **Échelle** — Titres 22 px, question 18 px, libellé important 17 px, texte 15 px, petites mentions 13 px ; bouton 52 px, badge VS 56 px et marges latérales 16 px. `space12` reste à 12 px pour ne pas modifier globalement les espacements.
- **Duel plein écran** — La carte ouvre `/duel/:id`. L’écran affiche la barre supérieure avec le logo réellement centré, le trophée et le nombre de votants avec « verdict à 21 h », les médias côte à côte sur environ 48 % de l’écran, noms et camps dans les médias, règle, bouton de vote et navigation basse. Le test vérifie le centrage du logo.
- **Pronostic plein écran** — La route `/pronostic/:id` conserve le logo à gauche, comme sur sa référence, et affiche les médias agrandis.
- **Débordement** — La ligne « En direct · Nova contre Kenza » du calendrier des saisons s’adapte à la largeur disponible, sans toucher aux règles du domaine.
- **Comparaison des cinq goldens à 390 × 844** — `accueil` : mise en page de l’accueil et visuels simplifiés diffèrent encore de la maquette. `duel-avant`, `duel-choix`, `duel-vote` et `pronostic` : mêmes grandes zones et hauteurs, mais les photos de référence sont remplacées par les initiales et dégradés de `DuelMedia` ; les captures ne comportent pas le cadre de téléphone ni la barre d’état. Le logo centré du duel suit la consigne de relecture, même si la maquette le place à gauche. Les boutons et la tendance respectent les règles d’équité d’Arène.
- **Goldens** — Les captures concernées ont été régénérées ; les cinq comparatifs côte à côte avec leurs références ont été vérifiés.
- **Vérifications** — `flutter analyze` sans problème ; `flutter test --concurrency=1` réussi (63 tests).
- **Règles du vote** — Aucune règle ni logique métier du vote n’a été modifiée.
- **Fil vertical — ajout au lot 1** — `/duel/:id` ouvre le duel correspondant dans un `PageView` vertical à un duel par page. Le glissement vers le haut affiche le duel suivant ; le choix horizontal dans la zone média choisit le camp correspondant sans faire défiler le fil. Le toucher du candidat reste actif. La zone de contenu ne capture pas le geste vertical du fil. Le cache prépare les deux pages suivantes ; seule la page active garde ses animations (`TickerMode`) et les pages hors fenêtre du cache sont libérées.
- **Éléments du fil** — Le modèle distingue `DuelFeedDuel` et `DuelFeedCreatorVideo` afin de permettre l’insertion ultérieure de publications vidéo. Le second affiche actuellement un emplacement de démonstration ; aucun lecteur vidéo n’est branché car les médias restent `DuelMedia`.
- **Accueil** — Inchangé : il garde son défilement libre et ses cartes compactes.
- **Golden** — `apps/mobile/test/goldens/fil-duels.png` ajouté en 390 × 844.
- **Tests demandés** — Le glissement vertical affiche le duel suivant ; le glissement horizontal vers Nova la sélectionne sans changer de duel. Le test de routage vérifie aussi que le fil s’ouvre sur le duel demandé.
- **Vérifications** — `flutter analyze` sans problème ; `flutter test --concurrency=1` réussi (65 tests). Aucun `flutter run`, hot reload/restart ni commande Git.
- **Vote** — Aucune règle ni logique métier du vote n’a été modifiée.

**Seconde relecture de Claude, lot 1 (30 octobre) :** validé. Les écrans de duel sont en plein écran, fidèles à la planche 2 : barre avec le logo, carte « Duel en cours », grands médias sur la moitié de l'écran, VS à cheval, noms posés sur les médias, grand bouton. Pour les lots suivants, vérifie encore la taille des textes : ils restent un peu plus petits que sur les maquettes.

**4. Le logo officiel (30 octobre).** Le fondateur a fourni le vrai logo, préparé par Claude dans `assets/images/logo/arene-logo.webp` (lettres blanches et couronne orange en 3D, fond transparent). `AreneLogo` doit **afficher cette image** à la place du logo dessiné en code, à la même taille, avec une légère lueur orange derrière la couronne en grand format (lancement, connexion). Déclare le dossier `assets/images/logo/` dans `pubspec.yaml`, ajoute le chemin à `AreneImages`, et régénère tous les goldens où le logo apparaît. À faire avec le lot 4 (lancement, connexion), ou dès le lot 2 si c'est plus simple.

### Lot 2 — Verdict et cérémonie

- **Différences repérées avant correction — Heure du Verdict :** en-tête logo/retour/options absent, trophée et bannière plus petits que la référence, titre du bandeau trop serré, bilan de flair isolé au bas de l’écran ; la maquette montre quatre duels alors que le dépôt simulé en fournit trois.
- **Corrections — Heure du Verdict :** ajout de l’en-tête, agrandissement du trophée et de la bannière, titre remis à 22 px, bilan replacé sous les duels. Les trois verdicts disponibles sont affichés, sans inventer un quatrième.
- **Différences repérées avant correction — Voix décisive :** en-tête absent ; le badge était seul, sans grand visuel du gagnant ; dimensions du badge et présence visuelle du vainqueur insuffisantes.
- **Corrections — Voix décisive :** ajout de l’en-tête, grande zone héro avec `DuelMedia` en attente des photos, badge agrandi et étiquette « Voix décisive ». L’action de partage reste présente.
- **Différences repérées avant correction — Cérémonie :** titre « La cérémonie » absent à l’étape des nominés, portraits de démonstration et avatars du Jury du Peuple trop petits, titre du gagnant trop discret et visuel du verdict trop court.
- **Corrections — Cérémonie :** ajout du retour et du titre sur l’écran des nominés, avatars du jury agrandis, titre de révélation et média renforcés. La hauteur du média s’adapte aux écrans plus courts pour éviter les débordements.
- **Taille des textes vérifiée par test :** titre 22 px, texte secondaire courant 15 px, libellé important 17 px, sous-titre 18 px, petite mention 13 px ; titre du moment de révélation 44 px.
- **Différences visuelles restantes :** les photos réelles sont remplacées par les initiales et dégradés de `DuelMedia`. La référence de l’Heure du Verdict comporte un duel de plus que les trois verdicts simulés. Pendant l’ombre, les deux cartes de finalistes restent visibles et assombries pour conserver le geste de maintien sur un candidat ; la maquette montre des silhouettes.
- **Goldens :** les cinq captures `verdict-heure.png`, `voix-decisive.png`, `ceremonie-nomines.png`, `ceremonie-ombre.png` et `ceremonie-boum.png` ont été régénérées en 390 × 844 et comparées à leurs références.
- **Vérifications :** `flutter analyze` réussi ; `flutter test --concurrency=1` réussi (73 tests). Aucun changement aux règles du vote ; aucun `flutter run` ni hot reload.

## Relecture de Claude, lot 2 (30 octobre)
Les corrections vont dans le bon sens, mais **la cérémonie n'a pas encore l'effet cinéma** des images jointes. C'est le moment le plus fort de l'application : il mérite des tailles de cinéma, pas des tailles d'interface.

1. **Dans l'ombre** (`p3-04-ceremonie-ombre.png`)
   - L'écran entier est une **scène noire**, plus des cartes.
   - Les deux candidats deviennent des **silhouettes** : leur `DuelMedia`, plein cadre, est assombri presque au noir (`ColorFilter`), avec seulement un fin liseré de lumière sur les contours.
   - Un **faisceau doré** descend d'en haut (un dégradé en cône, avec un peu de brume) sur le candidat que la `CeremonyTimeline` éclaire, et il se déplace avec elle.
   - Là où le doigt est posé, un **point de lumière dorée** pulse.
   - « Garde le doigt sur ton favori » en grand (26 px), au centre.
2. **Le boum** (`p3-05-ceremonie-verdict.png`)
   - Le média du gagnant **remplit tout l'écran**, avec un dégradé sombre en bas.
   - Par-dessus : l'éclair doré, puis le nom en **lettres d'or géantes (64 px) avec une lueur**, la pilule orange « Réaction en direct », puis « Il a manqué 214 voix à Zenith » en 20 px.
   - Des confettis dorés sur tout l'écran, et le bouton « Continuer » en bas.
3. **La voix décisive** (`p2-08-voix-decisive.png`)
   - En haut, la couronne `AreneImages` avec sa lueur or.
   - « Nova gagne » en 30 px (le nom en couleur de son camp), « avec 214 voix d'avance ! » en 22 px, puis « Ta voix a tenu. » en 18 px.
   - Une **grande carte média du gagnant** (environ 40 % de l'écran), avec le contour de son camp. Dessous, la pilule « Voix décisive » avec l'icône du badge.
   - Le bouton **vert** « Partager sur WhatsApp » (`AreneColors.success`), avec l'icône de partage.
4. **L'Heure du Verdict** (`p2-07-heure-du-verdict.png`)
   - Une bannière plus haute : trophée de 96 px et titre de 26 px.
   - Des lignes de duel plus hautes (64 px), avec l'avatar rond du gagnant (40 px) à gauche.
5. **Les nominés** (`p3-03-ceremonie-nomines.png`)
   - Des médias plus hauts, environ 50 % de l'écran, et des avatars du Jury du Peuple de 36 px.

Régénère les 5 goldens. Pose chacun à côté de son image, à la même hauteur, avant de rendre.
