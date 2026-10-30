# F-013 — Les publications (D-031) et les profils avec photo de couverture

- **Statut :** À faire (après F-011)
- **Outil :** Copilot
- **Fichiers autorisés :**
  - `apps/mobile/lib/features/posts/` (à créer) ;
  - `apps/mobile/lib/features/profile/presentation/` ;
  - `apps/mobile/lib/features/publishing/` (le bouton +) ;
  - `apps/mobile/lib/features/home/presentation/` (la carte de publication du fil) ;
  - `apps/mobile/lib/core/widgets/` (nouveaux composants seulement) ;
  - `apps/mobile/lib/app/router.dart` (ajout des routes) ;
  - `apps/mobile/test/`.
- **Images à joindre dans la discussion :** `__Maquette__/ecrans/o1-03-accueil.png`, `o1-04-profil-createur.png`, `o2-03-creer-publication.png`, `o2-09-details-publication.png`, `o3-04-commentaires.png`, `o2-12-createur-detail.png`. Reproduis-les **à la lettre**, avec les règles d'Arène.
- **À lire :** AGENTS.md, et D-031 dans `docs/decisions.md` (les publications libres).

## Objectif
Les créateurs parlent à leurs fans comme sur Facebook : une vidéo, une photo ou un texte, avec J'aime, Commentaires et Partager (« Ce n'est pas encore fini, on prépare du lourd ! »). Les profils ont une **grande photo de couverture**, comme sur les maquettes. Les données sont simulées (`FakePostRepository`).

## Contenu attendu

**1. La carte de publication** dans le fil (`o1-03-accueil.png`)
- **En haut :** l'avatar, le nom, l'emblème d'Arène, « il y a 2 h » et le menu « ⋮ ».
- **Le texte**, puis le média en grand, aux coins arrondis.
- **En bas :** J'aime (le compteur grandit au toucher, le cœur se remplit), Commentaires (avec le nombre) et Partager.
- **Pour un créateur**, le bouton « Rejoindre sa tribu », et « Défier » dans le menu « ⋮ ».

**2. Le détail d'une publication et les commentaires** (`o2-09-details-publication.png`, `o3-04-commentaires.png`)
- Le média en grand, le texte et les mots-clés (« #mode #style »).
- La liste des commentaires : l'avatar, le nom, l'heure, le texte, J'aime et « Répondre ».
- En bas, le champ « Écrire un commentaire… » avec le bouton d'envoi orange.
- Le menu d'un commentaire permet de le signaler.

**3. Créer une publication** : le bouton + (`o2-03-creer-publication.png`)
- **En haut, trois choix :** Publication · Duel · Répondre à un défi (D-031). Cette fiche fait **Publication**. Duel garde l'écran existant.
- **Les onglets** Photo · Vidéo · Plusieurs.
- **Le champ** « Qu'est-ce que tu veux partager ? » (500 caractères au plus, avec le compteur), et l'aperçu du média choisi. Le choix est simulé.
- **Les options :** « Ajouter une position », les mots-clés en puces, et « Qui peut voir cette publication ? » (Tout le monde, Mes abonnés, Ma tribu).
- **Le bouton orange « Publier »** affiche « Envoyée en vérification : elle sera en ligne dans quelques minutes ». La modération passe avant la mise en ligne.

**4. Les profils avec photo de couverture** (`o1-04-profil-createur.png`, `o2-12-createur-detail.png`)
- **Une grande couverture** sur toute la largeur, d'environ 160 px de haut, avec un dégradé sombre en bas. Pour l'instant, c'est un `DuelMedia` large.
- **L'avatar rond**, grand, entouré d'un anneau, qui chevauche le bas de la couverture.
- **Le nom avec l'emblème d'Arène, à la place de la coche bleue**, puis la catégorie (« Créateur de contenu · Musique »).
  - **N'écris pas « Camp Orange »** sur un profil : la question des camps permanents n'est pas tranchée.
- **Les chiffres :** abonnés, duels et saisons.
- **Les actions :** « S'abonner » (bouton plein, qui devient « Abonné »), puis « + » ou « Défier ». La présentation, avec ses emojis.
- **Les onglets** Publications · Duels · À propos, et une grille de médias avec le nombre de vues (« ▷ 124 k »).
- **« Mon profil »** reçoit la même couverture, avec un bouton « Modifier ». Il garde ses onglets de vitrine, badges et votes (F-007).

## Vérification
- `flutter analyze` sans problème, puis `flutter test --concurrency=1`. Jamais `flutter run`.
- **Tests :**
  - J'aime et retirer son J'aime ;
  - un commentaire ajouté apparaît ;
  - « Publier » est impossible sans texte ni média ;
  - « S'abonner » devient « Abonné ».
- **Goldens à 390 × 844**, dans `test/goldens/` : `publication-fil.png`, `publication-detail.png`, `publier.png`, `profil-createur.png` (à régénérer) et `mon-profil.png`.

## Compte rendu
_(À remplir par Copilot, avec les différences qui restent avec les images.)_
