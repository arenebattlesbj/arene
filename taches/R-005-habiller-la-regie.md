# R-005 — Habiller la régie : Tailwind et charte d'Arène

- **Statut :** À faire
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

À compléter à la fin de la tâche.
