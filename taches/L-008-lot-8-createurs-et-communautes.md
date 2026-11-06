# L-008 — Lot 8 : créateurs et communautés

- **Statut :** Relu par Claude (6 novembre 2026), essai du fondateur.
- **Outil :** Copilot
- **Plan :** lot 8 de [docs/plan-par-lots.md](../docs/plan-par-lots.md). Le but : que n'importe qui puisse devenir créateur, défier un autre créateur et rassembler sa tribu, **pour qu'il y ait toujours de nouveaux duels à voter**.
- **Maquettes à reproduire à la lettre**, dans `__Maquette__/ecrans/`, dans les deux thèmes (D-042) :
  - `p1-08-profil-createur.png` : le profil d'un créateur, avec « Défier » et « Rejoindre sa tribu » ;
  - `o2-04-communautes.png` : les communautés (tribus et camps de la semaine) ;
  - `o3-07-centre-aide.png` : le centre d'aide, avec signaler et bloquer.
- **Fichiers autorisés :**
  - `apps/mobile/lib/` (sauf `*.g.dart`) et `apps/mobile/test/` ;
  - le client généré, **seulement** par `pnpm --filter @arene/api openapi:generate` ;
  - `apps/api/src/profiles/`, `apps/api/src/duels/`, `apps/api/src/moderation/`, `apps/api/src/notifications/` et leurs tests ;
  - **la régie, seulement** pour deux écrans : les demandes de créateur (8.1) et les défis acceptés (8.2), dans `apps/regie/` ;
  - une migration si elle est indispensable.

  Interdit : `packages/contracts`, les règles du produit, Git en écriture, les constructions Android.
- **À lire d'abord :** D-013, D-025, D-026, D-033, D-035, D-036, D-041 et les règles des goldens d'[AGENTS.md](../AGENTS.md).
- **Tests serveur toujours avec la base** (`skipped 0` attendu) :
  `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test`

## Ce qui existe déjà côté serveur

- **Profils :** `PATCH /profiles/me` (avec `campName` et `campColorId`), `POST` et `DELETE /profiles/:id/follow`, `POST` et `DELETE /profiles/:id/tribe-membership`, `GET /profiles/:id/followers` et `/following`.
- **Blocage et signalement :** `GET /profiles/blocks`, `POST /profiles/blocks/:userId`, `POST /profiles/blocks/:userId/unblock`, `POST /moderation/reports`, et côté régie `GET /moderation/reports` et `POST /moderation/reports/:id/decision`.
- **Régie :** `GET /regie/createurs` (créateurs vérifiés), `POST /duels` (la régie crée un duel).
- **Manquent :** la demande pour devenir créateur, et la route « Défier ».

Vérifie chaque route, complète ce qui manque, et ajoute un test pour chaque règle ci-dessous.

## 8.1 — Devenir créateur vérifié

- **Application :** dans le profil, « Devenir créateur ». Un court formulaire : pseudo de créateur, catégorie (danse, musique, humour, mode, cuisine…), une vidéo ou photo de présentation, et l'acceptation des règles (jamais sur le physique d'une personne, jamais pays, ethnie ni religion).
- États visibles : « Demande envoyée », « Acceptée » (badge vérifié), « Refusée », avec la raison dans un texte humain.
- **Serveur :** une demande par personne à la fois ; la régie accepte ou refuse avec une raison ; l'acceptation donne le rôle `createur_verifie`, crée sa tribu et envoie une notification.
- **Régie :** la liste des demandes, avec le média de présentation, « Accepter » et « Refuser (raison) ».

## 8.2 — « Défier » un créateur (p1-08)

- **Application :** sur le profil d'un créateur vérifié, le bouton « Défier » (seulement si on est soi-même créateur vérifié). On choisit le thème (« Meilleure danse sur… ») et son média.
- Le créateur défié reçoit une notification : « Orion te défie : Meilleure danse ». Il **accepte** avec son média, ou **refuse** poliment (« Pas cette fois »). Sans réponse en 48 h, le défi expire.
- **Un défi accepté va dans la régie**, qui le programme comme duel du jour (le serveur crée le duel avec les deux médias validés, selon les règles des duels : fermeture à 20 h 55 au plus tard, verdict à 21 h, couleurs D-036).
- **Serveur :** interdits : se défier soi-même, défier un créateur qui nous a bloqués, plus de 3 défis en attente à la fois. Les médias passent par la modération.
- Les deux créateurs voient l'état du défi dans leur profil : « En attente », « Accepté », « Programmé le … », « Refusé », « Expiré ».

## 8.3 — Personnaliser son camp

- **Application :** dans les paramètres du profil créateur, le nom de camp (« Les Lions ») et la couleur, parmi les couleurs de camp de la charte (Lagon, Bleu électrique, Violet, Rose, Turquoise, Citron), avec un aperçu du bouton « Voter pour Les Lions ».
- **Serveur :** déjà en place (`campName`, `campColorId`) ; vérifie les règles : longueur du nom, mots interdits, couleur dans la liste, et le tirage au sort quand deux adversaires ont la même couleur (D-036).

## 8.4 — Communautés et tribus (o2-04)

- **L'écran des communautés**, comme `o2-04` : « Mes tribus » (celles que j'ai rejointes), « Tribus à découvrir » (les plus actives), et le camp de la semaine (lot 7).
- **Rejoindre** et **quitter** une tribu depuis cet écran et depuis le profil du créateur (« Rejoindre sa tribu »), avec le nombre réel de membres.
- La page d'une tribu : le créateur, le nombre de membres, ses prochains duels et ses dernières publications.
- **Pas de création de communauté libre** par les utilisateurs : choix du fondateur (5 novembre 2026). Une tribu = un créateur vérifié.

## 8.5 — Signaler et bloquer (o3-07)

- **Signaler :** sur une publication, un commentaire, un profil, un duel ou un défi, le menu ⋮ propose « Signaler », avec des raisons simples (contenu choquant, harcèlement, arnaque, se moque du physique, pays, ethnie ou religion, autre). Confirmation : « Merci, notre équipe va regarder. »
- **Bloquer :** depuis un profil, « Bloquer ». La personne bloquée disparaît du fil, de la recherche, des commentaires et des notifications ; elle ne peut plus te défier ni te suivre. La liste des comptes bloqués est dans les paramètres, avec « Débloquer ».
- **Centre d'aide** comme `o3-07`.
- **Serveur :** vérifie que le blocage est respecté partout (fil, recherche, commentaires, notifications, défis), avec un test pour chacun.

## Critères d'acceptation (à la fin du lot)

- Suites serveur (avec la base, `skipped 0`) et Flutter **complètes** vertes ; `flutter analyze` sans diagnostic ; `pnpm --filter @arene/regie build` réussi.
- Goldens, dans les deux thèmes, selon les règles d'AGENTS.md :
  - `devenir-createur` ;
  - `profil-createur-defier` ;
  - `defi-recu` ;
  - `personnaliser-camp` ;
  - `communautes` ;
  - `tribu` ;
  - `signaler` ;
  - `comptes-bloques`.
- Compare chaque golden à sa maquette et liste les écarts. Compte rendu court dans cette fiche, statut « À relire ».

## Essai du fondateur

1. Construire et installer : `scripts/construire-apk.sh emulateur --installer`.
2. **Devenir créateur** avec ton compte ; Claude accepte la demande dans la régie ; le badge vérifié apparaît.
3. **Défier Orion** ; Claude, avec le compte d'Orion, accepte ; le défi apparaît dans la régie, puis devient un duel.
4. **Ton camp** : nom et couleur, puis l'aperçu du bouton de vote.
5. **Tribus :** rejoindre et quitter la tribu de Nova ; le nombre de membres change.
6. **Bloquer** Votant_Essai : il disparaît de ton fil et de la recherche ; **signaler** une publication.

## Compte rendu

- Lot 8 terminé : parcours créateur, défis, personnalisation du camp, communautés, signalement et blocage ; régie limitée aux demandes de créateur et aux défis acceptés.
- Goldens vérifiés dans les deux thèmes. Écarts restants : le profil créateur utilise un dégradé et un avatar initial à la place des photos de la maquette ; les compositions du profil diffèrent aussi. Communautés affiche un camp de la semaine et une tribu, au lieu de plusieurs communautés illustrées. Le golden `signaler` montre la feuille des motifs, pas le centre d’aide complet ; ce dernier est couvert par `centre-aide`. Aucune maquette séparée identifiée pour les autres écrans.
- API avec PostgreSQL : `ℹ tests 220`, `ℹ pass 220`, `ℹ fail 0`, `ℹ skipped 0`.
- Flutter : `03:11 +365 ~3: All tests passed!` ; `flutter analyze` : `No issues found!`. Build de la régie réussi.
- Proposition pour « État actuel » de REPRISE.md : lot 7 validé ; lot 8 terminé, en attente de relecture ; prochaine action, relire le lot 8. REPRISE.md n’a pas été modifié.
