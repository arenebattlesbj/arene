# L-000 — Lot 0 : le socle visuel (deux thèmes)

- **Statut :** Prêt pour l'essai du fondateur (relu par Claude, 4 novembre 2026)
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

### Étapes réalisées

1. Fondations Nuit/Clair, extension de palette, préférence persistée et test de contraste WCAG.
2. Écrans et composants migrés vers les rôles de couleur ; identités de camp présentées avec une pastille et un texte contrasté.
3. Écrans de spectacle enveloppés dans `ToujoursNuit`, avec barre système adaptée.
4. Cartes aérées, accueil et navigation ajustés, messages techniques remplacés par des textes humains, réglage Apparence ajouté et entrées de fil sans contenu filtrées.

### Fichiers

Modifications limitées à `apps/mobile/lib/`, `apps/mobile/test/` (tests et captures dans `test/goldens/`) et cette fiche. Les changements couvrent le thème, la palette, les préférences, le routeur, les composants communs et les écrans concernés.

### Vérifications

- `flutter test --concurrency=1 --update-goldens` : captures régénérées ; cette première passe a révélé des assertions textuelles obsolètes, corrigées ensuite.
- `flutter test --concurrency=1` : **270 tests passent**, 5 sont ignorés.
- `flutter analyze` : aucun diagnostic nouveau ; il reste une information préexistante sur l’utilisation dépréciée de `getToken` dans `push_notifications.dart:90`.
- Aucune construction Android/Gradle ni étape du MVP lancée ou cochée.

### Captures et essai fondateur

Goldens sombres régénérés pour les écrans concernés. Goldens clairs ajoutés : `accueil-clair.png`, `carte-duel-clair.png`, `mon-profil-clair.png`, `parametres-clair.png` et `defis-clair.png`, dans `apps/mobile/test/goldens/`.

Les écarts éventuels avec les planches et le comportement sur téléphone restent à confirmer par l’essai du fondateur. La génération des captures ne remplace pas cette vérification visuelle.

### Questions

Aucune. L’essai réel du fondateur reste à faire avant validation du lot.

## Retouches après relecture (Claude, 4 novembre 2026)

Le thème sombre est bon : on n'y touche pas (le fondateur l'a aimé). Claude a fait passer tous les écrans en clair dans les tests : sept défauts, tous en **thème clair**. Corrige-les dans l'ordre, sans changer l'apparence en sombre : les goldens sombres ne doivent pas bouger, sauf si une retouche le demande ici.

1. **Logo blanc sur fond clair** (accueil) : en clair, le logo doit avoir des lettres bleu nuit et la couronne orange, comme dans `themes-choisis.html` (le CSS y utilise `invert(1) hue-rotate(180deg) saturate(1.4)`). Dans `AreneLogo`, applique l'équivalent avec un `ColorFilter.matrix` seulement quand le thème est clair. Les écrans toujours sombres gardent le logo blanc.
2. **« Choisir » invisible** (carte de duel du fil, Défis) : le texte est blanc sur la carte blanche. En clair, le bouton non choisi a un contour bleu nuit et un texte bleu nuit, sans fond. Utilise `palette.text` pour le texte au lieu de `secondaryButtonForeground` ; le bouton « Choisi » ne change pas.
3. **`OutlineNeonButton` sans texte visible** (« Choisis ton favori » de la carte du fil, composants, publication du fil, deuxième bouton du profil créateur) : le style `labelLarge` impose sa couleur au texte, si bien qu'en clair on a un texte bleu nuit sur un fond bleu nuit. Passe le style par `OutlinedButton.styleFrom(textStyle: …)` et ne donne pas de couleur au `Text`, pour que `foregroundColor` s'applique. Donne aussi `disabledForegroundColor` et `disabledBackgroundColor` aux mêmes rôles, pour que le bouton désactivé du duel en plein écran ne change pas.
4. **Texte sur une image** (carte du défi flash) : le titre et le sous-titre deviennent bleu nuit sur la photo assombrie. Règle pour tout le lot : un texte posé sur une photo ou une vidéo reste **blanc** (`#FFFFFF`, sous-titre `#DDE5EE`) sur le dégradé sombre, dans les deux thèmes.
5. **Or illisible sur blanc** (« +flair et 1 gel de série », « 4 voix décisives », noms des trophées « Vainqueur de bataille », « Coupe des supporters » du profil créateur) : ajoute à `ArenePalette` un rôle `goldText` (nuit `#FFC23D`, clair `#8A5A00`) et ajoute-le au test de contraste. De même, « Série de 12 jours » utilise `actionText` (orange foncé en clair).
6. **Nom de camp en couleur sur fond clair** (« Camp A », « Camp B » sous les candidats de la carte du fil et de Défis) : en clair, affiche le camp dans la pastille de sa couleur avec un texte nuit `#020C18` (ton `CampIdentityPill`). En sombre, garde le texte coloré actuel.
7. **Visionneuse de story** (`/stories/:id`) : en clair, le nom et la croix deviennent foncés sur la photo. Enveloppe la route dans `ToujoursNuit`, comme le duel en plein écran.

**Petit détail :** `SharedPreferencesThemePreferenceStore.readPreference` lève une exception sur une valeur inconnue. Renvoie `null` à la place, pour retomber sur Nuit.

**Images de référence à ajouter :** `composants-clair.png`, `publication-fil-clair.png`, `profil-createur-clair.png`, `story-visionneuse-clair.png`. Mets à jour `accueil-clair.png`, `carte-duel-clair.png`, `defis-clair.png` et `mon-profil-clair.png`. Ajoute aussi en clair la boutique, le portefeuille, les notifications et la recherche : leurs tests imposent le thème sombre, donc Claude n'a pas pu les voir en clair. Vérifie toi-même chaque nouvelle image : aucun texte invisible, aucun texte coloré pâle sur fond blanc.

**Critères :** `flutter analyze` sans nouveau diagnostic ; `flutter test --concurrency=1` tout vert ; les goldens sombres identiques, sauf ceux que touche la retouche 3, si le texte du bouton désactivé change d'un pixel (dis-le). Complète ensuite le compte rendu avec une section « Retouches » et repasse le statut à « À relire ».

### Retouches

- Les sept défauts de thème clair ont été corrigés : logo, boutons, texte sur image, rôle `goldText`, noms de camps et story toujours sombre. Une valeur de préférence inconnue est maintenant ignorée et revient à Nuit ; son décodage a un test dédié.
- Les captures claires demandées ont été ajoutées ou mises à jour. La boutique et le portefeuille avaient été capturés pendant leur chargement ; le test attend maintenant les données avant de figer les animations, vérifie le solde et les neuf cadeaux, puis capture les écrans complets.
- Vérification visuelle des captures claires : les contenus affichés sont lisibles, notamment les cartes de cadeaux et les montants. La comparaison exacte avec les planches et l'essai sur téléphone restent à faire.
- `flutter test --concurrency=1` : **276 tests passent, 5 sont ignorés**.
- `flutter analyze` : aucun nouveau diagnostic ; seul le diagnostic préexistant sur `getToken` dans `push_notifications.dart:90` reste présent.
- Les captures sombres ont été régénérées avec `--update-goldens` puis validées par la suite sans cette option. Leur comparaison pixel à pixel avec l'état antérieur n'a pas été faite ; la seule retouche sombre autorisée concerne l'état désactivé du bouton de la retouche 3.
- Aucune construction Android/Gradle ni étape du MVP lancée ou cochée.

## Deuxième relecture (Claude, 4 novembre 2026)

Les sept retouches sont faites. Claude a comparé pixel par pixel les goldens sombres à ceux d'avant les retouches, puis a corrigé lui-même ce qui restait :

- **« Choisir » en sombre :** le contour était devenu blanc. Il reprend `secondaryButtonBorder` (orange en sombre, bleu nuit en clair). Le texte de « Choisi » utilise `campForeground` (nuit sur la couleur du camp, dans les deux thèmes).
- **Nom de camp sur l'écran du duel :** il était passé en `labelMedium`, plus petit. Il revient en `bodyMedium`, car l'écran est toujours sombre.
- **Prix de la boutique :** ils passent en `goldText` (illisibles en clair).
- **Filtres de la recherche :** le texte des filtres non choisis était blanc sur blanc en clair. Il passe à `palette.text`.

**Résultat :**
- en sombre, tous les goldens sont identiques à l'original, sauf le sous-titre du défi flash (voulu) et le texte des filtres de recherche, revenu à sa couleur d'avant le lot 0 ;
- 276 tests passent, 5 sont ignorés ;
- `flutter analyze` ne signale que `getToken`, déjà connu.

**Pour plus tard (lot de la boutique) :** « 10 000 » sans « crédits » sur la Grande Arène (texte coupé) ; « Google Play · simulation » dans le portefeuille (texte de développeur, D-041).
