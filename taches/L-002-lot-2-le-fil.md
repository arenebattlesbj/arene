# L-002 — Lot 2 : le fil

- **Statut :** Prêt pour l'essai du fondateur (relu par Claude, 4 novembre 2026)
- **Outil :** Copilot
- **Plan :** lot 2 de [docs/plan-par-lots.md](../docs/plan-par-lots.md). Remarque 3 du fondateur : « une publication se présente comme sur la maquette ».
- **Maquettes à reproduire à la lettre :** `__Maquette__/ecrans/o2-01-accueil.png` (carte de publication), `o2-09-details-publication.png` (détail), `o3-04-commentaires.png` (commentaires). Couleurs : les deux thèmes du lot 0 (`docs/maquette/themes-choisis.html`, D-042).
- **Fichiers autorisés :**
  - `apps/mobile/lib/` (sauf `*.g.dart`), `apps/mobile/test/` ;
  - `apps/mobile/lib/core/network/generated/` **seulement** par `pnpm --filter @arene/api openapi:generate`, jamais à la main ;
  - `apps/api/src/posts/`, `apps/api/src/profiles/` (lecture seule de l'abonnement) et leurs tests ; une migration SQL seulement si elle est indispensable (dis-le dans le compte rendu).
  - Interdit : la régie, `packages/contracts`, les règles du produit, Git en écriture, les constructions Android.
- **À lire :** [AGENTS.md](../AGENTS.md), la charte de [CLAUDE.md](../CLAUDE.md), D-040, D-041 et D-042.

## Objectif

Le fil d'accueil montre de **vraies publications** de vrais comptes, présentées comme dans `o2-01`. On peut suivre l'auteur, aimer, commenter, partager, ouvrir le détail, et le fil se charge sans fin, avec une vraie fin et un vrai fil vide.

Pas de donnée inventée : aucune tribu, aucun hashtag, aucun chiffre qui ne vient pas du serveur.

## Ce que le serveur envoie déjà

`GET /posts` et le fil renvoient pour chaque publication : `ownerId`, `ownerName` (pseudo), `ownerAvatarUrl` (toujours `null` pour l'instant), `isMine`, `body`, `createdAt`, `mediaIds`, `likeCount`, `commentCount`, `liked`, `saved`.

Routes existantes : `POST/DELETE /posts/:id/like`, `POST/DELETE /posts/:id/save`, `GET/POST /posts/:id/comments`, `DELETE /posts/comments/:id`, `DELETE /posts/:id`, `POST/DELETE /profiles/:id/follow`, `POST /moderation/reports`.

## Ce que le serveur doit ajouter (étape 1)

1. Dans chaque publication :
   - `ownerFollowed` : vrai si la personne connectée suit déjà l'auteur (le service a déjà `followingIds`) ;
   - `ownerVerified` : vrai si l'auteur est un créateur vérifié (rôle `createur_verifie`).
2. Dans chaque commentaire : `authorName` (pseudo de l'auteur) et `isMine`.
3. Tests du serveur pour ces champs, y compris une publication de quelqu'un qu'on ne suit pas, et un commentaire de quelqu'un d'autre.
4. Régénère le client Dart : `pnpm --filter @arene/api openapi:generate`.

## 2.1 — La carte de publication (o2-01)

De haut en bas, comme sur `o2-01` :

- **En-tête :** rond avec l'initiale de l'auteur (fond de la couleur d'action, en attendant les photos de profil), pseudo en gras, badge bleu ✔ si `ownerVerified`, l'heure en dessous (« il y a 2 h », « hier », « 3 nov. »), puis le bouton « Suivre » et le menu ⋮ à droite.
- **Texte** de la publication. Les mots qui commencent par `#` sont tirés du texte et s'affichent en orange d'action (`actionText`) ; c'est un écart voulu avec la maquette, où ils sont bleus, car le bleu est une couleur de camp.
- **Média** en pleine largeur dans la carte, coins arrondis (`radius` 12) ; une vidéo montre une image d'aperçu avec ▶ ; plusieurs photos : un petit « 1/3 » en haut à droite.
- **Ligne d'actions :** ♡ et le nombre de j'aime, 💬 et le nombre de commentaires, ↗ « Partager ». Nombres compacts : « 2,4 k » (virgule française).
- **À retirer :** les valeurs par défaut inventées du modèle `Post` (`tribeName: 'Tribu Zenith'`, `tribeSupporters: 12418`, `tags: ['mode', 'style', 'afrique']`) et le texte « Suivi indisponible ». Si une donnée manque, on ne l'affiche pas.
- **Défaut E1 :** aujourd'hui, le nom de l'auteur n'apparaît pas dans le fil. Trouve pourquoi (lecture du fil ou correspondance avec `ownerName`) et corrige.

## 2.2 — Suivre depuis le fil

- « Suivre » : bouton orange plein (`followButtonBackground`). Une fois suivi : « Suivi », bouton à contour, couleur du texte.
- Pas de bouton sur ses propres publications (`isMine`).
- Le changement est immédiat à l'écran, puis confirmé par le serveur. S'il échoue, le bouton revient en arrière, avec un message court : « Impossible de suivre pour l'instant. Réessaie. »
- Toutes les cartes du même auteur se mettent à jour ensemble.

## 2.3 — J'aime, commenter, partager

- **♡ :** même comportement que « Suivre » : immédiat, confirmé par le serveur, retour en arrière en cas d'échec. Cœur rouge plein quand on aime.
- **💬 :** ouvre le détail de la publication, avec le champ de commentaire.
- **Partager :** ouvre la feuille de partage d'Android (paquet `share_plus`) avec le texte « {pseudo} sur Arène : « {début du texte} » ». Pas encore de lien : la page web d'un contenu viendra plus tard. Retire la fausse feuille « Partager sur WhatsApp — bientôt ».
- **Menu ⋮ :**
  - sur sa propre publication : « Supprimer » (avec confirmation) ;
  - sur celle d'un autre : « Enregistrer » ou « Retirer des enregistrements », et « Signaler » (`POST /moderation/reports`, puis « Merci, la modération va regarder. »).

## 2.4 — Le détail d'une publication (o2-09 et o3-04)

- **Média en haut :** les photos défilent d'un glissement, avec le compteur « 1/3 » ; une vidéo se lit ; flèche ← pour revenir.
- **Sous le média :** ♡ et son nombre, 💬 et son nombre, ↗, puis le signet « Enregistrer » à droite (plein si enregistré).
- **Auteur :** initiale, pseudo, badge ✔, heure ; puis le texte avec ses hashtags.
- **« Commentaires (312) » :** chaque commentaire montre l'initiale, le pseudo (`authorName`), l'heure et le texte. Sur son propre commentaire, un ⋮ permet « Supprimer ».
- **En bas :** le champ « Écrire un commentaire… » avec le bouton rond orange d'envoi. Le commentaire envoyé apparaît tout de suite en haut de la liste ; s'il attend la modération, il porte la mention « En attente de validation ».
- **Pas dans ce lot** (le serveur ne le sait pas encore) : le cœur des commentaires et « Répondre ». Ne les affiche pas.

## 2.5 — Fil sans fin

- **Chargement continu :** la page suivante se charge avant d'arriver en bas (curseur du serveur), avec un petit indicateur.
- **Tirer pour actualiser :** recharge le fil depuis le début.
- **En bout de fil :** « Tu as tout vu. Reviens plus tard ! » (défaut B3).
- **Fil vide** (défaut B4) : un message clair, « Rien à voir pour l'instant. Suis des créateurs ou publie ta première photo. », avec un bouton « Publier » vers `/publier`.
- **Sans réseau :** le message humain du lot 0, avec « Réessayer ». Jamais de texte technique.

## Ce qui ne change pas

- La carte de duel du fil : elle change au lot 3.
- Les onglets « Tendances » et « Suivis » restent « Bientôt ».
- L'Heure du Verdict en tête et la rangée des stories.

## Critères d'acceptation

- Tests du serveur au vert : `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test`.
- `flutter analyze` sans nouveau diagnostic ; `flutter test --concurrency=1` tout vert.
- Tests Flutter pour :
  - Suivre (réussite et échec) ;
  - J'aime (réussite et échec) ;
  - un commentaire envoyé ;
  - la fin du fil ;
  - le fil vide ;
  - l'absence de toute valeur inventée.
- Goldens, **dans les deux thèmes** : `publication-fil`, `publication-detail`, `commentaires`, `fil-fin`, `fil-vide` (versions `-clair.png` comprises). Compare-les toi-même aux trois maquettes et dis ce qui diffère encore.
- Le `grep` des valeurs inventées (`Tribu Zenith`, `12418`, `'mode', 'style'`, `Suivi indisponible`) ne renvoie plus rien dans `lib/` hors des données de démonstration.

## Essai du fondateur (avec les vrais comptes)

Claude prépare les données : serveur lancé, `node scripts/essai/comptes.mjs`, puis `node scripts/essai/donnees.mjs` (publications approuvées d'Orion et de Nova).

1. Construire et installer : `scripts/construire-apk.sh emulateur --installer`.
2. Connecté en Votant_Essai : le fil montre les publications avec le nom de l'auteur, l'heure, le texte, la photo et les compteurs.
3. « Suivre » sur une publication d'Orion : le bouton passe à « Suivi » sur toutes ses cartes ; il reste « Suivi » après avoir fermé et rouvert l'application.
4. ♡ sur une publication : le nombre monte de 1 ; un second toucher l'annule.
5. 💬 : écrire un commentaire, l'envoyer ; il apparaît avec ton pseudo.
6. Ouvrir une publication à plusieurs photos : glisser, voir « 2/3 » ; l'enregistrer avec le signet.
7. « Partager » : la feuille d'Android s'ouvre (WhatsApp y figure).
8. Descendre tout en bas : « Tu as tout vu » ; tirer vers le bas pour actualiser.
9. Refaire 2 à 6 en thème clair.

## Fin du lot : le PDF

Quand le fondateur dit « lot 2 validé », suis la partie « Fin du lot » de la fiche L-001, avec les numéros `2-1` à `2-5` ; décris le lot dans `docs/fonctionnalites/validees.json` avec `numero: 2`.

## Compte rendu

### Réalisé

- L'API des publications fournit `ownerFollowed` et `ownerVerified` ; les commentaires fournissent `authorName` et `isMine`. Les tests d'intégration couvrent ces champs, notamment une publication non suivie et un commentaire d'un autre compte. Client Dart régénéré par la commande OpenAPI ; aucune migration nécessaire.
- Le fil Flutter affiche les publications réelles, les états de suivi/J'aime, les commentaires, le partage Android et les menus d'actions. Les valeurs inventées et le faux message « Suivi indisponible » ont été retirés. Les états de chargement, de fin et de fil vide sont couverts.
- Le compteur de tribu fictif par défaut du modèle de profil a été supprimé ; les dépôts de démonstration conservent leurs données explicites.
- Tests et goldens du fil, du détail et des commentaires ajoutés ou actualisés pour Nuit et Clair. Aucun écran de vote ou règle métier modifié.

### Vérifications

- Tests API : 184 tests réussis.
- `flutter test --concurrency=1 --update-goldens test/posts_test.dart` : réussi.
- `flutter test --concurrency=1` : 285 tests réussis, 5 ignorés.
- `flutter analyze` : aucun nouveau diagnostic ; une information préexistante demeure dans `lib/features/notifications/push_notifications.dart:90` (`getToken` déprécié). La commande retourne un code non nul à cause de cette information.
- Recherche des valeurs inventées : les correspondances restantes sont uniquement dans les dépôts `fake_*` de démonstration ; aucune dans le code de production du fil.
- Pas de construction Android.

### Écarts visuels restants

- **o2-01 :** la hiérarchie de la carte et ses actions sont présentes. Les goldens de widget ne montrent que la carte, pas l'en-tête complet du fil. Les photos réelles ne sont pas disponibles dans les données de test : l'avatar est une initiale et le média utilise un fond de remplacement.
- **o2-09 :** les photos d'auteur et le média de la maquette manquent également dans les données ; le golden montre les remplacements. Le libellé de camp de la maquette n'est pas affiché, car il n'est pas fourni par l'API pour ces publications.
- **o3-04 :** les commentaires, le champ de saisie et l'envoi sont présents. Les photos sont remplacées par des initiales. Le cœur et « Répondre » ne sont pas affichés, conformément à cette fiche, car le serveur ne les prend pas en charge. Quelques emojis des fixtures sont rendus comme glyphes manquants dans les goldens.

### Question

- Aucune.

## Relecture de Claude (4 novembre 2026)

Le lot est bon : auteur, badge, « Suivre », hashtags, commentaires avec pseudo, fil vide et « Tu as tout vu » sont conformes à la fiche. Claude a corrigé lui-même trois points :

- **Compteur « 1/3 » sur les photos :** invisible en clair (texte foncé sur une pastille foncée). Il est maintenant en texte blanc dans les deux thèmes, car il est toujours posé sur une photo.
- **« Suivre » et « Publier » :** texte foncé sur l'orange. Ils passent en texte blanc (`followButtonForeground`), comme dans `themes-choisis.html` et la charte (boutons d'action : texte blanc en gras). L'initiale orange de l'avatar garde son texte foncé.
- **Recherche, hors lot :** « Suivi » et « Membre » étaient blancs sur gris clair en thème clair. Ils passent en `palette.text`, avec un test.

**PDF des fonctionnalités :** le script affiche maintenant deux captures côte à côte quand `captureClair` est renseigné (lot 0 en sombre et en clair), et un lot de 5 tient sur une page.
