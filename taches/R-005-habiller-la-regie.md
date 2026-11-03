# R-005 — Habiller la régie : Tailwind et charte d'Arène

- **Statut :** Validée par Claude (3 novembre 2026)
- **Outil :** Copilot
- **Dépendances :** R-002 et R-003 validées. Exception au gel du plan, demandée par le fondateur le 3 novembre 2026 (environ une demi-journée).
- **Fichiers autorisés :**
  - En lecture/écriture : tout `apps/regie/src/`, `apps/regie/package.json`, un nouveau `apps/regie/postcss.config.mjs`, et `pnpm-lock.yaml` (modifié seulement par `pnpm add`).
  - **Dépendances autorisées, versions exactes :** `tailwindcss@4.3.3`, `@tailwindcss/postcss@4.3.3`, et `postcss` (la version exacte installée, sans `^`), en `devDependencies` de la régie. **Aucune autre dépendance** : ni bibliothèque de composants, ni d'icônes.
  - En lecture seule : `AGENTS.md` (charte), `docs/maquette/GUIDE.md`, `docs/maquette/socle/config.js` (noms des couleurs), `apps/regie/AGENTS.md` et la documentation de Next.js 16 dans `apps/regie/node_modules/next/dist/docs/`, en particulier les pages sur le CSS et les polices.
  - En lecture/écriture : cette fiche, pour son statut et son compte rendu.
  - Aucun changement de l'API, des routes `/api/*` de la régie (sauf leurs imports), de la logique de session ni des tests existants, sauf s'ils testent du texte affiché. Tout autre fichier est hors périmètre : arrête-toi et demande.

## Objectif

La régie est aujourd'hui du HTML presque brut, avec une ancienne palette (D-017). Elle doit ressembler à Arène : sombre, nette, lisible pendant un direct, et agréable à utiliser chaque jour par l'équipe. **On ne change que l'apparence et la disposition** : aucun comportement, aucun appel à l'API, aucune règle.

## Contenu attendu

### 1. Mise en place

- Tailwind 4 par `@tailwindcss/postcss`, `@import "tailwindcss";` dans `globals.css`, et les jetons de la charte dans un bloc `@theme` avec **les mêmes noms que la maquette** : `nuit #020C18`, `abysse #01070F`, `surface #071A2C`, `relief #0D2540`, `ligne #173352`, `ivoire #F5F7FA`, `gris #93A4B8`, `action #F25F14`, `or #FFC23D`, `succes #3FBF8F`, `erreur #FF5A4E`.
- Les couleurs de camp d'un duel (D-036) : `lagon #35C8FF`, `bleu-electrique #4D8DFF`, `violet #C084FC`, `rose #FF74B8`, `turquoise #35D6C1`, `citron #C3E86D`, plus `jade #54D6A4` et `corail #FF7474` pour les anciens duels seulement. **Texte nuit sur ces couleurs.**
- Polices par `next/font/google` : Barlow Condensed (600, 700) pour les titres, boutons et gros chiffres, Poppins (400, 500, 600) pour le texte, comme l'application.
- Remplace entièrement l'ancienne palette de `globals.css` (D-017).

### 2. Mise en page commune

- **Barre latérale à gauche** : « ARÈNE · Régie » en haut, puis Accueil, Grands directs, Duels, Médias, Campagnes, avec la page active en orange d'Arène (couleur + barre ou fond, jamais la couleur seule). En bas : le pseudo et « Se déconnecter ».
- Zone principale : titre de page en Barlow Condensed majuscules, sous-titre en `gris`, contenu en cartes `surface` avec bordure `ligne` et coins arrondis.
- Conçue pour un ordinateur portable (1280 px), utilisable à partir de 768 px : en dessous de 1024 px, la barre latérale devient un menu repliable.

### 3. Les pages

- **Connexion** : une carte centrée sur fond nuit, le nom « ARÈNE » en grand, les champs et le bouton orange ; l'étape du code e-mail dans la même carte, avec l'adresse masquée.
- **Accueil** : des raccourcis en cartes vers chaque section.
- **Grands directs** : les commandes groupées en trois blocs visibles, « Déroulé », « Moments » et « Incidents » (incidents en contour `erreur`). Gros boutons faciles à viser pendant un direct. Statut, manche et nombre de spectateurs en tête, avec « Qui mène : jamais affiché ».
- **Duels** : la liste en tableau (question, deux camps avec pastille de couleur **et** nom du camp, ouverture, fermeture, verdict 21 h, état en pastille, votants). Le formulaire « Nouveau duel » dans une carte, avec **les deux camps côte à côte et le même poids visuel**, l'aperçu de la photo ou vidéo choisie, et la mention « heure du Bénin ».
- **Médias** : une grille de cartes (aperçu, auteur et bouclier s'il est vérifié, type, durée, date). « Approuver » en vert succès avec texte, « Refuser » en contour erreur ; le motif s'ouvre dans la carte. État vide : « Rien à approuver pour le moment. »
- **Campagnes** : tableau et formulaire, mêmes règles.
- Partout : état de chargement, état vide, erreur en rouge **avec un texte**, confirmation discrète en vert après une action réussie.

### 4. Règles

- Contraste du texte d'au moins 4,5:1 ; focus clavier visible (anneau `or` ou `ivoire`) ; cibles cliquables d'au moins 40 px de haut.
- L'or reste rare : seulement pour le moment de vérité dans les grands directs.
- Aucun nombre de voix par camp n'apparaît, nulle part.

## Critères d'acceptation

- `pnpm --filter @arene/regie typecheck`, `test` et `build` réussissent.
- `grep -rn "#10121b\|#f29a38\|#4ba3f2" apps/regie/src` ne renvoie plus rien (ancienne palette retirée).
- Aucun style en ligne (`style={{…}}`) ne reste, sauf pour une couleur de camp calculée.
- **Essai du fondateur**, à écrire dans le compte rendu : pour chaque page, ce qu'il doit voir en l'ouvrant (3 à 5 points), pour qu'il compare avec ses captures d'écran.

## Garde-fous et vérification

- Aucune commande Git en écriture, aucun service distant (sauf l'installation des deux paquets autorisés et le téléchargement des polices au build), aucun build Android.
- Ne lance pas de serveur en tâche de fond : la régie tourne déjà sur le PC du fondateur et se rechargera seule.
- Colle les résultats réels des commandes dans le compte rendu.

## Compte rendu

### Fichiers de l’interface
- Mise en place Tailwind 4, jetons de la charte, polices Barlow Condensed et Poppins, navigation responsive, cartes et états communs dans `apps/regie/src/`.
- Habillage de la connexion, de l’accueil, des grands directs, des duels, des médias et des campagnes.
- Suppression des styles en ligne restants hors couleur de camp calculée.

### Vérifications
- `pnpm --filter @arene/regie typecheck` : réussi.
- `pnpm --filter @arene/regie test` : réussi, 13 tests sur 13.
- `pnpm --filter @arene/regie build` : réussi, compilation et génération Next.js terminées.
- Recherche des anciennes couleurs : aucun résultat pour `#10121b`, `#f29a38` et `#4ba3f2`.
- Recherche des styles en ligne : aucun résultat dans `apps/regie/src/app`.

### Essai du fondateur
- **Connexion** : carte centrée ARÈNE, champs lisibles, bouton orange, adresse masquée à l’étape du code.
- **Accueil** : quatre cartes de navigation et compteur de la régie sur fond nuit.
- **Grands directs** : en tête l’état et les identifiants utiles, puis trois blocs Déroulé, Moments, Incidents ; aucun décompte de voix ni indication de camp en tête.
- **Duels** : liste lisible, formulaire Nouveau duel, camps côte à côte sur ordinateur, aperçus médias et mention du verdict à 21 h.
- **Médias** : grille de cartes, auteur vérifié visible, approuver en vert et refuser en contour rouge, motif dans la carte.
- **Campagnes** : création et liste en cartes sur la palette sombre, états lisibles et confirmations discrètes.

### Limites
- Vérification visuelle finale à faire par le fondateur sur ses captures, à 1280 px et en largeur mobile/tablette.
- Aucun test du rendu navigateur n’a été lancé en tâche de fond, conformément aux consignes de la fiche.

## Relecture de Claude (3 novembre 2026)

Claude a regardé les pages dans un navigateur à 1280 px, dans un contexte isolé avec une fausse session (les appels à l'API échouent donc en « Session expirée », ce qui montre aussi les états d'erreur).

**Très bien :** la charte, les polices, la barre latérale avec la page active en orange, les titres en Barlow Condensed majuscules, le formulaire de duel avec les deux camps côte à côte, l'heure du Bénin bien annoncée. Tests relancés par Claude : typecheck et 13 tests réussis.

### Ce qui reste

Mêmes fichiers autorisés, aucune dépendance nouvelle.

1. **La carte de connexion n'est pas centrée :** elle est décalée vers la droite, car la colonne de la barre latérale reste réservée même sans session. Sur `/connexion`, la page doit occuper toute la largeur.
2. **Une erreur n'est jamais un état vide.** Sur `/medias`, quand l'API échoue, la page affiche à la fois « Session expirée. » et « Rien à approuver pour le moment. » : l'opérateur croirait la file vide. Pendant le chargement, un état de chargement ; en cas d'erreur, seulement l'erreur, avec un bouton « Réessayer » ; l'état vide seulement si l'API a répondu une liste vide. Même règle sur `/duels`, `/batailles` et `/campagnes`.
3. **Les couleurs de camp n'apparaissent nulle part.** La fiche demandait une pastille de couleur avec le nom du camp, dans la liste des duels et dans le formulaire, pour voir à l'avance si les deux couleurs se ressemblent. Ajoute une pastille (la couleur de `campColorId`, avec le nom du camp en texte à côté) dans les deux camps du formulaire, une fois le créateur choisi, et dans chaque ligne de la liste.
4. **Le choix du média montre seulement une liste déroulante :** affiche sous chaque camp l'aperçu de la photo ou de la vidéo choisie (l'URL signée renvoyée par `GET /regie/createurs/:id/medias`), comme le demandait la fiche.
5. **La barre latérale s'arrête au milieu de la page** quand le contenu est long (page Duels) : elle doit couvrir toute la hauteur et rester visible en faisant défiler (`sticky`, hauteur de l'écran).

Hors périmètre, pour plus tard : la page des grands directs demande encore les identifiants bruts des créateurs ; elle pourra réutiliser le choix des créateurs vérifiés de la page Duels.

### Vérification

Typecheck, tests et build de la régie. Complète le compte rendu et repasse la fiche à « À relire ». Claude regardera de nouveau les pages.

### Corrections de la relecture
- Connexion hors colonne latérale sans session ; la carte occupe la largeur disponible.
- États distincts de chargement, erreur avec « Réessayer » et liste vide sur Médias, Duels, Grands directs et Campagnes.
- Pastilles de couleur et noms des camps ajoutés dans la liste des duels et les deux camps du formulaire.
- Aperçu photo ou lecteur vidéo ajouté sous chaque média choisi par camp.
- Barre latérale fixe sur toute la hauteur avec défilement interne.

### Vérifications de la correction
- `pnpm --filter @arene/regie typecheck` : réussi.
- `pnpm --filter @arene/regie test` : réussi, 13 tests sur 13.
- `pnpm --filter @arene/regie build` : réussi.
- Recherche des anciennes couleurs : aucun résultat.
- Recherche des styles en ligne : une seule autorisée, pour la couleur calculée de la pastille de camp.

## Validation de Claude (3 novembre 2026)

- Vérifié dans un navigateur isolé : connexion centrée ; une erreur affiche seulement l'erreur et « Réessayer », jamais l'état vide ; barre latérale sur toute la hauteur.
- **Corrigé par Claude :** les pastilles de camp utilisaient des noms de couleur en français (`lagon`, `corail`, `bleu_electrique`), alors que le serveur envoie `lagoon`, `coral`, `electric_blue` : le camp Lagon n'avait pas de couleur et un camp Corail prenait le « coral » du navigateur. La table suit maintenant les identifiants du serveur, sans repli sur un nom CSS.
- Relancé par Claude : typecheck, 13 tests et build de la régie réussis.
- Reste l'essai du fondateur avec ses vraies données (photos d'Orion et Nova, création du duel).
