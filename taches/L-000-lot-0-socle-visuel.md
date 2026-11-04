# L-000 — Lot 0 : le socle visuel (deux thèmes)

- **Statut :** Prête (Claude, 4 novembre 2026)
- **Outil :** Copilot
- **Plan :** lot 0 de [docs/plan-par-lots.md](../docs/plan-par-lots.md). **Décision :** D-042 dans [docs/decisions.md](../docs/decisions.md). Rappel : D-041 (aucun message de développeur ni d'erreur permanente à l'écran).
- **Référence visuelle validée par le fondateur :** [docs/maquette/themes-choisis.html](../docs/maquette/themes-choisis.html) (ouvre-la dans le navigateur). Les maquettes `__Maquette__/ecrans/` restent la référence pour la disposition des écrans.
- **Fichiers autorisés :**
  - En lecture/écriture : `apps/mobile/lib/` (sauf les fichiers `*.g.dart` et `lib/core/network/generated/`), `apps/mobile/test/`.
  - Interdit : le serveur, la régie, `packages/contracts`, les règles du produit. S'il te faut un autre fichier, arrête-toi et demande.
- **À lire :** [AGENTS.md](../AGENTS.md), la charte de [CLAUDE.md](../CLAUDE.md), D-027, D-041 et D-042.

## Objectif

L'application a deux thèmes : **sombre « Nuit »** (par défaut) et **clair**. Chacun choisit dans Paramètres → Apparence. Les cartes sont aérées, sans gros contours. Aucun texte de développeur n'apparaît plus à l'écran.

Le travail se fait **en 4 étapes**. À la fin de chaque étape : `flutter analyze` sans erreur et `flutter test --concurrency=1` entièrement vert. Note dans le compte rendu ce que chaque étape a changé.

## Les couleurs des deux thèmes

Chaque couleur a un **rôle**. Les écrans n'utilisent plus que des rôles, jamais une couleur fixe de fond ou de texte.

| Rôle | Sombre « Nuit » | Clair |
|---|---|---|
| `fond` (fond de l'écran) | `#020C18` | `#F3F5F8` |
| `carte` (cartes, panneaux) | `#0A1D31`, **sans contour** | `#FFFFFF`, sans contour, ombre `0 4 14` à 8 % de `#0B1A2B` |
| `carteRelief` (élément dans une carte, champ de saisie) | `#0D2540` | `#EEF2F6` |
| `ligne` (séparateurs fins) | blanc à 7 % (`#12FFFFFF`) | `#E3E8EE` |
| `texte` | `#F5F7FA` | `#0B1A2B` |
| `texteSecondaire` | `#93A4B8` | `#5B6B7F` |
| `icone` (en-tête, barre du bas) | `#93A4B8` | `#0B1A2B` |
| `ongletActif` (fond / texte) | `#F25F14` / blanc | `#0B1A2B` / blanc |
| `boutonSuivre` (fond / texte) | `#F25F14` / blanc | `#F25F14` / blanc |
| `boutonSecondaire` (ex. « Choisis ton favori » sur une carte) | transparent, contour 1 px `#F25F14`, texte `#F5F7FA` | fond `#0B1A2B`, texte blanc |
| `actionTexte` (lien ou petit texte orange) | `#F25F14` | `#C2410C` (lisible sur blanc) |
| `barre` (barre du bas) | `#071A2C` | `#FFFFFF`, ligne du haut `#E3E8EE` |

**Ne changent pas selon le thème** (restent dans `AreneColors`) : l'orange d'Arène `#F25F14` des boutons d'action pleins et du bouton +, l'or `#FFC23D`, le succès `#3FBF8F`, l'erreur `#FF5A4E`, les couleurs de camp (`CampPalette`).

**Règles :**
- Un texte posé sur une couleur (bouton orange, photo, dégradé, pastille de camp) reste **blanc** ou **nuit**, quel que soit le thème. Seul le texte posé sur `fond` ou `carte` suit le rôle `texte`.
- En thème clair, une couleur de camp n'est **jamais** un texte sur fond blanc (trop pâle). Elle devient une pastille ou un liseré, avec le texte nuit dessus. Sur une photo, le nom du camp garde sa couleur (le dégradé sombre de la photo assure le contraste).
- Contraste d'au moins 4,5:1 entre `texte`, `texteSecondaire` et `actionTexte` et les fonds `fond`, `carte` et `carteRelief`, dans les deux thèmes.

## Étape 1 — Les fondations (aucun changement visible)

1. `lib/core/design/arene_palette.dart` : `class ArenePalette extends ThemeExtension<ArenePalette>` avec les rôles ci-dessus, `copyWith`, `lerp`, et deux constantes `ArenePalette.nuit` et `ArenePalette.clair`. Une extension `context.palette` pour la lire.
2. `lib/core/design/arene_theme.dart` : `areneTheme()` devient `areneTheme([ArenePalette palette = ArenePalette.nuit])` (sans argument, il reste sombre : les tests existants n'ont pas à changer), qui construit un `ThemeData` sombre ou clair (luminosité, `colorScheme`, champs de saisie, cartes, barre d'applications) avec l'extension. Garde la typographie actuelle. Prévois `areneThemeNuit()` et `areneThemeClair()`.
3. `lib/core/settings/theme_preference.dart` : le choix Sombre / Clair / Comme le téléphone, enregistré sur le téléphone avec `SharedPreferencesAsync`, sur le modèle de `gift_sounds_preference.dart`. Sombre par défaut.
4. `lib/app/app.dart` : `theme: areneThemeClair()`, `darkTheme: areneThemeNuit()`, `themeMode` lu dans la préférence.
5. `test/support/monde_essai.dart` : ajoute un faux magasin en mémoire pour cette préférence (sombre par défaut).
6. **Test de contraste** (`test/core/design/arene_palette_test.dart`) : calcule le rapport de contraste WCAG de chaque paire de la dernière règle, dans les deux thèmes, et exige au moins 4,5.

## Étape 2 — Les écrans passent aux rôles

1. Remplace dans tous les écrans les couleurs fixes de fond et de texte par les rôles :
   - `AreneColors.night` et `AreneColors.abyss` → `fond` ;
   - `surface` → `carte` ;
   - `raised` → `carteRelief` ;
   - `line` → `ligne` ;
   - `ivory` → `texte` (sauf sur une couleur ou une photo : voir les règles) ;
   - `muted` → `texteSecondaire`.

   Il y a environ 650 usages dans 45 fichiers : avance écran par écran.
2. Passe en revue les 36 couleurs écrites en dur (`Color(0x…)`) dans `lib/features` et `lib/core` : chacune devient un rôle, une constante de `AreneColors`, ou reste si c'est un dégradé de photo.
3. Supprime ensuite de `AreneColors` les constantes devenues inutiles. `grep -rn "AreneColors.night\|AreneColors.surface\|AreneColors.raised\|AreneColors.line\|AreneColors.muted" lib` ne doit plus rien renvoyer, sauf dans les écrans toujours sombres de l'étape 3, s'ils en ont besoin.

## Étape 3 — Les moments de spectacle restent sombres

Un petit composant `ToujoursNuit` (un `Theme` avec `areneThemeNuit()`) entoure ces écrans dans `lib/app/router.dart`, quel que soit le choix de la personne :

- le lancement, la connexion, l'inscription, la vérification de l'e-mail, la vérification en deux étapes, le mot de passe oublié (fond du stade) ;
- `/duel/:id` (plein écran des duels) et `/pronostic/:id` ;
- `/verdict`, `/ceremonie/:duelId`, `/voix-decisive/:duelId` ;
- `/direct/:id`.

La barre d'état d'Android suit (icônes claires sur ces écrans).

## Étape 4 — Cartes aérées, en-têtes, textes humains, Apparence

1. **Cartes (0.2) :** plus aucun contour autour des cartes du fil, des duels, du profil et des paramètres. Coins de 16, espace intérieur de 12. La photo d'une publication prend toute la largeur de la carte, coins de 12.
2. **En-tête et barre du bas (0.3), comme `p1-03-accueil.png` et `o2-01-accueil.png` :**
   - logo à gauche, loupe et cloche à droite ;
   - onglets « Pour toi / Tendances / Suivis » ;
   - barre du bas Accueil, Duels, +, Défis, Profil avec le + orange.
3. **Tendances et Suivis :** la phrase permanente « Tendances et Suivis ne sont pas encore disponibles. » disparaît. Toucher l'un de ces onglets affiche un message bref « Bientôt disponible », et l'on reste sur « Pour toi ».
4. **Textes humains (0.4) :** aucun texte à l'écran ne contient « serveur », « API », « Démo », « données » ou un message d'exception. Cherche-les avec `grep -rn "serveur\|Démo\|API" lib/features --include=*.dart`. Remplacements :

   | Aujourd'hui | Devient |
   |---|---|
   | Un élément du fil sans contenu (« Cérémonie indisponible… », « Publication indisponible : contenu du serveur absent », « Grand direct indisponible… ») | L'élément **n'est pas affiché** |
   | « La réponse officielle du serveur est incomplète. » | « Le résultat n'est pas encore prêt. Reviens dans un instant. » avec « Réessayer » |
   | « Connexion au serveur du direct… » | « Connexion au direct… » |
   | « Connexion au serveur du direct impossible : … » | « Impossible de rejoindre le direct. Vérifie ta connexion. » avec « Réessayer » |
   | « Le direct n'est pas (encore) connecté au serveur. » | « Aucun grand direct en ce moment. » |
   | « La saison est indisponible : le serveur ne fournit pas encore… » | « La saison n'a pas encore commencé. » |
   | « Le classement est indisponible : … » | « Le classement apparaîtra au début de la saison. » |
   | « La vitrine des coupes n'est pas disponible sur le serveur. » | « Tes coupes apparaîtront ici dès ta première victoire. » |
   | « Les badges / distinctions ne sont pas disponibles sur le serveur. » | « Tes badges apparaîtront ici. » |
   | « Le choix du titre n'est pas encore disponible sur le serveur. » | le bouton de choix du titre est masqué |
   | « Les communautés ne sont pas encore disponibles sur le serveur. » | « Les communautés arrivent bientôt. » |
   | « Démo : … » (Compte et sécurité, demande de vérification créateur) | la ligne qui ouvre cet écran affiche « Bientôt » et ne s'ouvre pas |
   | « Ouvre le duel pour lire la vidéo » | seulement l'icône ▶ (l'image d'aperçu viendra au lot 3) |
   | Toute erreur technique | « Une erreur est survenue. Réessaie. » ; le détail reste dans le journal |

   Les messages d'erreur des formulaires déjà humains (lot 1) ne changent pas.
5. **Apparence :** dans Paramètres, une ligne « Apparence » entre Notifications et Confidentialité. Elle ouvre un choix à trois options, Sombre, Clair, Comme le téléphone, appliqué tout de suite et gardé après fermeture de l'application.
6. **Paramètres :** « Se déconnecter » en rouge erreur (`#FF5A4E`), comme sur `o2-11-parametres.png`.

## Images de référence (goldens)

- Les goldens existants (thème sombre) vont changer, car les contours des cartes disparaissent : mets-les à jour et liste-les.
- Ajoute des goldens en **thème clair** pour l'accueil, la carte de duel, Mon profil, les Paramètres et l'onglet Défis (noms en `-clair.png`).
- Une image de référence ne doit jamais montrer de texte de développeur ni d'erreur.

## Critères d'acceptation

- `flutter analyze` : aucune erreur ni avertissement nouveaux.
- `flutter test --concurrency=1` : tout vert, avec le test de contraste et les tests de la préférence de thème (défaut sombre, choix gardé, « comme le téléphone »).
- Le `grep` de l'étape 4.4 ne renvoie plus de texte affiché à l'écran.
- Aucune couleur de camp en texte sur fond blanc en thème clair.

## Essai du fondateur

1. Construire et installer : `scripts/construire-apk.sh`.
2. Parcourir Accueil, Duels, Défis, Profil et Paramètres en **sombre** : plus de gros contours, l'ambiance d'Arène.
3. Paramètres → Apparence → **Clair** : tous ces écrans passent au clair, tout reste lisible.
4. En clair, ouvrir un duel en plein écran, puis l'Heure du Verdict : ces écrans restent sombres.
5. Fermer et rouvrir l'application : le thème choisi est gardé.
6. « Comme le téléphone », puis dans l'émulateur Paramètres Android → Affichage → Thème sombre, aller-retour : l'application suit.
7. Aucun texte bizarre (« serveur », « Démo »…) sur aucun écran.

## Fin du lot : le PDF

Quand le fondateur dit « lot 0 validé », suis la partie « Fin du lot » de la fiche L-001, avec les numéros `0-1` à `0-5`. Capture chaque écran parlant **dans les deux thèmes** (par exemple `0-1` en sombre et `0-1b` en clair) ; décris le lot dans `docs/fonctionnalites/validees.json` avec `numero: 0`.

## Compte rendu

_À remplir par Copilot : ce que chaque étape a changé, fichiers modifiés, tests et résultats, images de référence changées ou ajoutées, questions._
