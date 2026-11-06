# L-010 — Lot 10 : le grand direct

- **Statut :** À faire (Copilot). Fais tout le lot d'un coup ; Claude vérifie tout à la fin.
- **Outil :** Copilot
- **Plan :** lot 10 de [docs/plan-par-lots.md](../docs/plan-par-lots.md). Le but : un vrai grand direct entre deux créateurs, le créateur en plein écran, l'arène en cadre, le public qui vote à chaque manche (D-022, D-024).
- **Maquettes à reproduire à la lettre**, dans `__Maquette__/ecrans/` : `p1-03-accueil.png` (le direct annoncé sur l'accueil), `p2-05-grand-direct.png` (le direct), `p2-06-vote-direct.png` (le vote de manche). **Le direct reste toujours sombre** (`ToujoursNuit`).
- **Service vidéo : Agora** (D-004). Le serveur l'utilise déjà (`battle/agora-video-provider.ts`, `POST /battles/:id/video-token`), et les clés sont dans `.env` (ne jamais les afficher ni les copier). Dans l'application : le paquet officiel `agora_rtc_engine`. Pourquoi Agora : déjà branché côté serveur, présent en Afrique de l'Ouest, amélioration automatique des images sombres et du grain (architecture, « Qualité vidéo »), et un forfait gratuit pour les essais.
- **Fichiers autorisés :**
  - `apps/mobile/` (dont `pubspec.yaml` pour `agora_rtc_engine`, et les permissions caméra et micro d'Android) ; sauf `*.g.dart` ;
  - le client généré, **seulement** par `pnpm --filter @arene/api openapi:generate` ;
  - `apps/api/src/battle/`, `apps/api/src/notifications/` et leurs tests ;
  - **la régie, seulement** la page `apps/regie/src/app/batailles/` (conduire le direct) ;
  - une migration si elle est indispensable.

  Interdit : `packages/contracts` (sauf accord de Claude), les règles du produit, Git en écriture, les constructions Android, toute clé ou secret dans le code.
- **À lire d'abord :** [docs/regles-bataille.md](../docs/regles-bataille.md) (le règlement officiel d'une bataille), D-019, D-022, D-024, D-025, D-041, les fiches B-011, B-015 et B-018, et les règles des goldens d'[AGENTS.md](../AGENTS.md).
- **Règles non négociables (CLAUDE.md) :** le serveur décide de tout ; score officiel, énergie et cadeaux sont **trois systèmes séparés** ; pas de vote payant ; événements officiels numérotés (`seq`) et resynchronisation si un client voit un trou ; les ticks d'énergie sont éphémères.
- **Tests serveur toujours avec la base** (`skipped 0` attendu) :
  `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test`

## Ce qui existe déjà

- **Serveur :** les batailles et leur moteur (`battle/`) : création, préparation, départ, manches, passages, ouverture du vote, révélation, pause, reprise, fin (`POST /battles/:id/...`, réservé à la régie) ; `GET /battles/live` ; `POST /battles/:id/video-token` ; `GET /battles/:id/events` ; le temps réel Socket.IO (`battle:join`, `battle:leave`, `battle:watching`, `battle:vote`, `battle:drum`, `battle:reaction`).
- **Régie :** une page `batailles`.
- **Application :** `features/live/` (un écran de direct, sans vidéo réelle).

Vérifie chaque partie, complète ce qui manque, et ajoute un test pour chaque règle ci-dessous.

## 10.1 — Savoir qu'un direct a lieu, et le rejoindre (p1-03)

- Sur l'accueil, le bandeau « En direct » avec les deux créateurs, leur photo réelle, et le nombre de spectateurs ; le toucher ouvre le direct.
- Une notification aux abonnés des deux créateurs et aux membres de leurs tribus : au lancement (« Orion contre Nova : c'est parti, en direct ») et 15 minutes avant si le direct est programmé.
- Un direct à venir s'affiche avec « Me le rappeler », qui envoie la notification au départ.

## 10.2 — Le créateur en plein écran (p2-05)

- **Créateur :** l'application demande la caméra et le micro, puis diffuse par Agora avec le jeton du serveur. Avant de passer : l'aperçu de sa caméra et « Je suis prêt ».
- **Spectateur :** le créateur qui passe occupe **tout l'écran**, comme sur TikTok ; l'arène est le cadre autour (liseré lumineux de la couleur de son camp, D-036, noms et photos des deux créateurs, manche en cours, minuterie du serveur).
- Changement de créateur au passage suivant, piloté par les événements du serveur.
- **Réseau faible :** la qualité baisse toute seule, sans couper ; si la vidéo se coupe, « Connexion faible, on te reconnecte… », puis reprise.
- Amélioration automatique de l'image chez le créateur (images sombres, grain), jamais chez le spectateur ; jamais d'éclaircissement de la peau (architecture, « Qualité vidéo »).

## 10.3 — Le vote de manche (p2-06)

- À la fin des deux passages, la régie ouvre le vote ; tout le monde reçoit l'écran de vote au même moment.
- **Équité au moment du vote (charte) :** les deux créateurs ont le même poids visuel ; le bouton reste neutre (« Choisis ton favori ») tant qu'on n'a pas choisi, puis prend la couleur du camp choisi et le nomme (« Voter pour Les Lions »).
- **Présence obligatoire :** seuls ceux qui ont regardé les deux passages peuvent voter (le serveur le vérifie grâce à `battle:watching`). Les autres voient : « Regarde les deux passages pour voter à la prochaine manche ».
- Une voix par manche et par personne (`unique(battle_id, round, user_id)`), gratuite, fenêtre contrôlée par l'horloge du serveur. Le score officiel vient du vote seul.
- La révélation de la manche, puis le verdict final, selon le règlement.

## 10.4 — Le tambour, les réactions et l'énergie (p2-05)

- Le bouton tambour et les réactions (emojis qui montent), envoyés au serveur, limités pour éviter le spam.
- **L'énergie des deux équipes**, une jauge qui bouge en direct ; les ticks sont éphémères (sans `seq`).
- **L'énergie ne change jamais le score officiel**, et l'écran ne laisse jamais croire le contraire.

## 10.5 — Les cadeaux et leur cri (p2-05, p3-10), partie gratuite

- Les cadeaux payants viennent au lot 11 (l'argent). Dans ce lot : **l'affichage** d'un cadeau reçu (animation et cri dans l'arène, nom de celui qui l'envoie) et **le cadeau gratuit du sponsor**, s'il y en a un.
- Un cadeau ne change jamais le score officiel.

## Régie

- La page `batailles` permet de conduire un direct de bout en bout : créer, préparer, lancer, passer d'un créateur à l'autre, ouvrir le vote, révéler la manche, pause, reprise, fin. Chaque bouton n'apparaît que quand il est permis par le règlement.

## Critères d'acceptation (à la fin du lot)

- Suites serveur (avec la base, `skipped 0`) et Flutter **complètes** vertes ; `flutter analyze` sans diagnostic ; `pnpm --filter @arene/regie build` réussi.
- Taille de l'application : note la taille de l'APK avant et après l'ajout d'Agora (cible : moins de 40 Mo, CLAUDE.md). Si elle dépasse, propose une solution (par exemple les modules Agora strictement nécessaires).
- Goldens (toujours sombres) selon les règles d'AGENTS.md :
  - `direct-annonce` (accueil) ;
  - `direct-plein-ecran` ;
  - `direct-vote-manche` (avant et après le choix) ;
  - `direct-pas-de-vote` (sans présence) ;
  - `direct-reconnexion`.

  La vidéo est remplacée par une image fixe dans les goldens.
- Compare chaque golden à sa maquette et liste les écarts. Compte rendu court dans cette fiche, statut « À relire ».

## Essai du fondateur

Deux téléphones ou l'émulateur et un téléphone : un créateur et un spectateur. Claude conduit le direct depuis la régie.

1. Construire et installer : `scripts/construire-apk.sh emulateur --installer` (et `telephone`).
2. **Annonce :** le direct apparaît sur l'accueil et la notification arrive.
3. **Plein écran :** le créateur se voit en aperçu, puis apparaît en plein écran chez le spectateur.
4. **Vote :** après les deux passages, le vote s'ouvre ; voter ; la manche est révélée.
5. **Sans présence :** un spectateur qui arrive en retard ne peut pas voter.
6. **Ambiance :** tambour, réactions et jauge d'énergie bougent ; le score ne bouge pas avec eux.
7. **Réseau faible :** couper le Wi-Fi quelques secondes : message de reconnexion, puis reprise.
