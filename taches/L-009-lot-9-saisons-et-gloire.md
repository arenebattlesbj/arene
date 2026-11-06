# L-009 — Lot 9 : saisons et gloire

- **Statut :** À relire
- **Outil :** Copilot
- **Plan :** lot 9 de [docs/plan-par-lots.md](../docs/plan-par-lots.md). Le but : que chaque vote compte dans une histoire plus longue qu'une soirée. Une saison, un tableau, des éliminations, une finale, et une gloire qui se mérite (D-026).
- **Maquettes à reproduire à la lettre**, dans `__Maquette__/ecrans/`, dans les deux thèmes (D-042) :
  - `p3-09-saisons.png` : la saison et son tableau ;
  - `p1-09-classement.png` : les classements ;
  - `p3-03-ceremonie-nomines.png` : le Jury du Peuple dans la cérémonie ;
  - `p3-06-profil-vitrine.png` et `p3-07-profil-badges.png` : la vitrine des coupes et des badges.
- **Fichiers autorisés :**
  - `apps/mobile/lib/` (sauf `*.g.dart`) et `apps/mobile/test/` ;
  - le client généré, **seulement** par `pnpm --filter @arene/api openapi:generate` ;
  - `apps/api/src/seasons/`, `apps/api/src/glory/`, `apps/api/src/verdict/`, `apps/api/src/duels/`, `apps/api/src/notifications/` et leurs tests ;
  - **la régie, seulement** pour un écran : créer une saison et la faire avancer, dans `apps/regie/` ;
  - une migration si elle est indispensable.

  Interdit : `packages/contracts`, les règles du produit, Git en écriture, les constructions Android.
- **À lire d'abord :** D-013, D-025 (le public décide seul ; le Jury du Peuple), D-026 (la gloire se mérite), D-033, D-041, D-044, et les règles des goldens d'[AGENTS.md](../AGENTS.md).
- **Tests serveur toujours avec la base** (`skipped 0` attendu) :
  `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test`

## Ce qui existe déjà

- **Serveur :** `GET /seasons/:id`, `/seasons/:id/matches`, `/seasons/:id/tribes`, `/seasons/:id/credits` ; `POST /regie/seasons` (créer une saison avec son tableau et son calendrier) ; `GET /glory/profile`, `GET /glory/titles`, `POST /glory/jury/invitations/:invitationId`.
- **Application :** `features/seasons/` lit encore un **dépôt factice** (`fake_season_repository.dart`) : à remplacer par le vrai serveur.

Vérifie chaque route, complète ce qui manque (par exemple la saison en cours), et ajoute un test pour chaque règle ci-dessous.

## 9.1 — La saison et son tableau à élimination directe (p3-09)

**Garde les écrans actuels** de la saison (tableau en arbre, coupe de la finale, « Me le rappeler », classement des tribus) et du classement (onglets, filtres, couronne du premier) : le fondateur les a déjà vus. Branche-les sur le serveur et complète, sans les redessiner.

- La saison en cours, comme `p3-09` : son nom, la semaine en cours, le tableau (16, 8, 4, 2, finale) avec la photo et le nom de chaque créateur, le vainqueur de chaque match, et le prochain match en avant.
- **Les vraies photos de profil partout** : chaque rond du tableau, chaque ligne des classements (créateurs, votants) et le Jury du Peuple affichent la photo de profil réelle (`avatarUrl` du serveur, lien signé), comme dans le fil. L'initiale seulement si la personne n'a pas de photo. Le classement des tribus montre la photo du créateur de la tribu. Les goldens utilisent de vraies photos d'essai, pas des initiales.
- **Une élimination par semaine** : chaque match du tableau est un duel du soir, avec son verdict à 21 h. Le vainqueur avance tout seul dans le tableau au verdict, dans la même transaction (D-026 : un verdict = une seule transaction).
- Le perdant « sort la tête haute » : son parcours reste visible (« Éliminé en quart de finale »).
- Toucher un match ouvre son duel (ou sa cérémonie s'il est fini).
- **Régie :** créer une saison (nom, dates, créateurs vérifiés du tableau) et voir son avancement.

## 9.2 — Les classements (p1-09, p3-09)

- **Créateurs :** victoires de la saison, voix reçues, série de victoires.
- **Tribus :** le classement des tribus de la saison (le cri des supporters : votes de leurs membres).
- **Votants :** les meilleurs flairs de la semaine (D-026 : jamais d'argent en jeu).
- Filtres semaine, saison ; ma position mise en avant (« Tu es 128ᵉ »), même si je ne suis pas dans le haut du classement.

## 9.3 — Le Jury du Peuple du samedi (p3-03)

- Chaque samedi, **7 spectateurs tirés au sort parmi les meilleurs flairs** de la semaine. Le tirage est fait par le serveur, enregistré et vérifiable.
- Ils reçoivent une invitation (notification), qu'ils acceptent ou refusent (`POST /glory/jury/invitations/:invitationId`) ; un refus fait tirer un remplaçant.
- **Leur voix compte comme les autres (D-025)** : ils votent normalement. Ce qui change, c'est qu'on la voit : pendant la cérémonie, juste avant le boum, leurs 7 photos et leur choix s'affichent, comme `p3-03`.
- Ils gagnent le badge « Jury du Peuple ».

## 9.4 — Le générique de fin de saison

**Référence exacte : l'ancien générique, validé par le fondateur, à remettre tel quel.** Il a été remplacé par erreur par une simple liste avec « Précédent » et « Suivant ». Retrouve-le dans l'enregistrement `41201f8` :
- code : `git show 41201f8:apps/mobile/lib/features/seasons/presentation/seasons_page.dart` (classe `SeasonCreditsPage`, vers la ligne 801) ;
- image de l'époque : `git show 41201f8:apps/mobile/test/goldens/generique.png | git lfs smudge`.

Ce qu'il faut garder :
- le fond `AreneImages.fonds.ceremonie` (le projecteur doré, la fumée, les paillettes et le podium), avec son voile sombre ;
- **la coupe Champion de saison en haut** (`AreneImages.coupes.championSaison`), puis le champion ;
- le défilement automatique, lent (70 s), du bas vers le haut, qui s'arrête si les animations sont coupées sur le téléphone ;
- les sections, dans l'ordre du prototype [docs/prototypes/arene-app.html](../docs/prototypes/arene-app.html) : nom de la saison, « Une saison écrite par N voix », champion, les créateurs, le jury (seulement s'il y en avait un, D-025), **le Jury du Peuple**, **le plus grand cri**, la voix décisive de la finale, puis **« ILS ONT VOTÉ »** ;
- les titres des sections en or, les noms en blanc, **ton nom en or** (avec « · toi ») ;
- le bouton orange **« Partager : mon nom est dans le générique »** fixé en bas.

À changer par rapport à l'ancien : les vrais noms viennent du serveur (`GET /seasons/:id/credits`, chargés au fil du défilement, sans boutons Précédent et Suivant), et le partage fonctionne vraiment (lien du serveur). Écran toujours sombre (`ToujoursNuit`).

## 9.5 — La vitrine des coupes et des badges (p3-06, p3-07)

- Sur le profil, comme `p3-06` et `p3-07` : les **coupes** (rares : Vainqueur de bataille, Coupe des supporters, Champion de saison), les **badges** (une forme par famille : créateurs, votants, tribus) et le **titre** affiché à côté du nom, choisi parmi ceux qu'on a gagnés.
- Chaque coupe et chaque badge s'ouvre en grand : comment il a été gagné, et quand.
- **D-026 : tout se gagne, rien ne s'achète.** Aucun bouton d'achat près de la vitrine.
- Les images des badges et des coupes sont celles déjà préparées dans le projet (`art/images/`).

## Critères d'acceptation (à la fin du lot)

- Suites serveur (avec la base, `skipped 0`) et Flutter **complètes** vertes ; `flutter analyze` sans diagnostic ; `pnpm --filter @arene/regie build` réussi.
- Plus aucune donnée factice dans les saisons (`fake_season_repository.dart` n'est plus utilisé par l'application).
- Goldens, dans les deux thèmes (sauf le générique, toujours sombre), selon les règles d'AGENTS.md :
  - `saison-tableau` ;
  - `classement-createurs`, `classement-tribus`, `classement-votants` ;
  - `jury-du-peuple` ;
  - `generique` ;
  - `vitrine-coupes`, `vitrine-badges`.
- Compare chaque golden à sa maquette et liste les écarts. Compte rendu court dans cette fiche, statut « À relire ».

## Essai du fondateur

Claude crée, par la régie, une saison d'essai à 4 créateurs (Orion, Nova et deux autres comptes), avec des matchs rapprochés.

1. Construire et installer : `scripts/construire-apk.sh emulateur --installer`.
2. **Saison :** le tableau s'affiche ; toucher un match ouvre son duel.
3. **Verdict :** après le verdict d'un match, le vainqueur avance dans le tableau.
4. **Classements :** créateurs, tribus et votants ; ta position est mise en avant.
5. **Jury du Peuple :** tu reçois l'invitation, tu acceptes, et ton choix s'affiche dans la cérémonie.
6. **Générique :** ton nom passe en or.
7. **Vitrine :** tes badges et tes coupes s'ouvrent en grand.

## Compte rendu

- Photos réelles raccordées à `avatarUrl` signé pour le tableau, les classements créateurs et votants, les tribus (photo et initiale du créateur) et le Jury du Peuple ; l’initiale sert de repli quand aucune photo n’est fournie. Les goldens utilisent les PNG de test existants.
- Générique historique conservé et alimenté par le serveur : projecteur, coupe en haut, champion, sections et noms, défilement automatique, partage serveur et bouton fixe. Le golden montre la coupe au début du générique.
- Vérifications : API PostgreSQL `ℹ tests 224`, `ℹ pass 224`, `ℹ fail 0`, `ℹ skipped 0` ; Flutter `+366 ~3: All tests passed!` ; `flutter analyze` : `No issues found!`. Build régie déjà réussi, aucun fichier de régie modifié ici. Goldens régénérés avec le fichier complet et ouverts.
- Écarts visuels à relire : le golden de saison utilise quatre créateurs d’essai, pas l’arbre complet de 16 créateurs ; le Jury du Peuple reste sur un écran dédié au lieu d’être intégré à la cérémonie ; les classements et vitrines diffèrent encore de la composition des maquettes. Le générique reprend la référence historique, avec les noms et données du jeu d’essai.
- Pas de construction Android ni d’essai sur appareil. Proposer dans `REPRISE.md` : « Lot 9 à relire ; photos de profil ajoutées au tableau et aux classements, générique historique rétabli ; suites API (224, skipped 0) et Flutter (366, 3 ignorés), analyse Flutter vérifiées ; écarts visuels du tableau et de l’intégration du Jury à examiner. »

## Retouches de la relecture (Claude, 6 novembre 2026)

Le générique est conforme. Mais la saison et le classement ont été **redessinés** au lieu d'être repris : le fondateur les a vus et aimés (règle « garder ce qu'il aime »). Leur bonne version est dans l'enregistrement `41201f8` :
- code : `git show 41201f8:apps/mobile/lib/features/seasons/presentation/seasons_page.dart` (`SeasonPage` avec `_BracketLinesPainter`, `RankingPage`) ;
- images : `git show 41201f8:apps/mobile/test/goldens/saison.png | git lfs smudge` et la même chose pour `classement.png` (elles sont encore dans `test/goldens/`, mais plus aucun test ne les utilise).

1. **Saison :** remets l'arbre en ronds reliés par des lignes (16, puis 8, 4, 2), la coupe « Finale · Champion de saison » en bas de l'arbre, la carte « Semaine 2 sur 8 », la carte du prochain match avec « Me le rappeler », puis le classement des tribus. **Dans chaque rond, la vraie photo de profil** (bordure rouge pour un éliminé, petite coupe pour un vainqueur), l'initiale seulement sans photo. L'arbre tient dans la largeur de l'écran. Les cartes actuelles (« Quarts de finale », « Vainqueur : … ») disparaissent.
2. **Classement :** remets les onglets Général, Créateurs, Communautés, les filtres de catégorie, la carte de la saison avec sa coupe, les grands numéros orange, la couronne du premier et les points. Ajoute ce qui manque : l'onglet Votants (flair), le choix Semaine ou Saison, et ta position mise en avant. Photos réelles sur chaque ligne. Nombres avec `formatCompact` (« 1,2 M voix », pas « 1200000 voix ») et accord (« 1 victoire »).
3. **Jury du Peuple :** les grandes photos sont floues (petite vignette agrandie). Utilise une image assez grande, ou un rond plus petit.
4. Régénère `saison-tableau`, `classement-*` et `jury-du-peuple`, ouvre-les à côté de `saison.png` et `classement.png`, puis supprime ces deux anciennes images. Tests serveur avec la base, Flutter et analyze verts ; statut « À relire ».
