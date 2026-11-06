# L-007 — Lot 7 : les défis

- **Statut :** Retouches de l'essai relues par Claude (6 novembre 2026), nouvel essai du fondateur.
- **Outil :** Copilot
- **Plan :** lot 7 de [docs/plan-par-lots.md](../docs/plan-par-lots.md). Les défis donnent une raison de revenir chaque jour, et **chaque défi finit en vote**.
- **Maquettes à reproduire à la lettre :** `__Maquette__/ecrans/p3-01-defis.png` et `p3-02-defis-suite.png`, dans les deux thèmes (D-042).
- **Fichiers autorisés :**
  - `apps/mobile/lib/` (sauf `*.g.dart`) et `apps/mobile/test/` ;
  - le client généré, **seulement** par `pnpm --filter @arene/api openapi:generate` ;
  - `apps/api/src/challenges/`, `apps/api/src/notifications/` et leurs tests ;
  - une migration si elle est indispensable.

  Interdit : la régie, `packages/contracts`, les règles du produit, Git en écriture, les constructions Android.
- **À lire d'abord :** [REPRISE.md](../REPRISE.md) (section 8, les pièges), [AGENTS.md](../AGENTS.md) (règles des goldens), D-013, D-026, D-033 (camps de la semaine : orange et bleu), D-041.

## Ce qui existe déjà côté serveur

`GET /challenges/daily` (quêtes du jour), `GET /challenges/active`, `POST /challenges/:id/submissions` (relever un défi), `POST /challenges/:id/votes`, `GET /challenges/:id/winners`, `GET /challenges/camps/:weekStart` et `POST …/join` (choisis ton camp), `POST /challenges/shares`, et la création par la régie (défis `flash` et `sunday_photo`, camps de la semaine). Vérifie chaque route, complète ce qui manque, et ajoute un test pour chaque règle ci-dessous.

## 7.1 — Le défi flash de 10 minutes (p3-01)

- La grande carte « Défi flash · 7 min », avec la question (« Ta meilleure danse sur Gbê ») et le compte à rebours réel.
- **« Relever le défi » :** filmer ou choisir sa vidéo, avec la progression de l'envoi, puis « Ta réponse est envoyée ».
- **À la fin des 10 minutes :** les meilleures réponses passent au vote du public (« Les 3 meilleures réponses passent au vote… »). Le vote suit les règles des duels : gratuit, une voix, verdict par le serveur.
- Les gagnants s'affichent (`/winners`), avec une notification pour ceux qui ont participé.

## 7.2 — Les quêtes du jour (p3-01)

- Voter, Pronostiquer, Partager : chaque quête a sa barre de progression réelle (« 1/2 ») et sa coche verte une fois faite.
- Les trois quêtes faites rapportent **« +flair et 1 gel de série »**, en or.
- Les quêtes se remettent à zéro chaque jour à minuit, heure du Bénin.

## 7.3 — La série et le gel (p3-01)

- « Série : 12 jours » avec la flamme, et les 7 jours de la semaine (L M M J V S D) : faits, aujourd'hui, à venir.
- **Le gel de série :** « 2 gels » ; un gel protège un jour d'absence (« Un gel protège ta série un jour d'absence »). Le serveur l'utilise tout seul quand un jour manque.
- Une notification le soir, si la série est en danger : « Ta série de 12 jours t'attend : un vote suffit. »

## 7.4 — Le rendez-vous photo du dimanche (p3-02)

- La carte du défi du dimanche (« Ton plus beau coucher de soleil »), pour publier sa photo pendant la journée.
- Le vote du public le dimanche soir, et les gagnants au verdict de 21 h.

## 7.5 — Choisis ton camp de la semaine (p3-02)

- Les deux camps de la semaine, **orange et bleu** (D-033), avec leur nom (« Team Afrobeats » contre « Team Zinli ») et le nombre réel de membres.
- **Rejoindre un camp :** un seul par semaine, sans changer d'avis. Les votes de la semaine comptent pour son camp (« Tes votes de la semaine comptent pour ton camp »).
- Le camp gagnant de la semaine est annoncé le dimanche.
- **Garde-fou D-013 :** jamais de camp sur un pays, une ethnie ou une religion. La régie choisit des thèmes de goût (musique, plat, style).

## Critères d'acceptation (à la fin du lot)

- Suites serveur et Flutter **complètes** vertes ; colle leurs dernières lignes dans le compte rendu.
- `flutter analyze` sans diagnostic.
- Plus aucune donnée écrite en dur sur l'onglet Défis.
- Goldens, dans les deux thèmes, selon les règles d'AGENTS.md :
  - `defis` ;
  - `defis-suite` ;
  - `defi-flash-relever` ;
  - `defi-vote`.
- Compare chaque golden à sa maquette et liste les écarts. Propose la mise à jour de l'« État actuel » de [REPRISE.md](../REPRISE.md).

## Essai du fondateur

Claude crée, par la régie, un défi flash, un défi du dimanche et les camps de la semaine.

1. Construire et installer : `scripts/construire-apk.sh emulateur --installer`.
2. **Défi flash :** le relever avec une vidéo avant la fin des 10 minutes, puis voter parmi les meilleures réponses.
3. **Quêtes :** voter sur un duel, faire un pronostic, partager. Les trois quêtes se cochent, et le flair et le gel arrivent.
4. **Série :** le compteur et les jours de la semaine sont justes.
5. **Dimanche :** publier sa photo dans le défi.
6. **Camps :** rejoindre un camp ; ses votes comptent pour lui.

## Fin du lot : le PDF

Quand le fondateur dit « lot 7 validé », suis la partie « Fin du lot » de la fiche L-001, avec les numéros `7-1` à `7-5`.

## Compte rendu

### Réalisé

- Défis, votes, résultats, quêtes, série, camps et notifications reliés au serveur ; reprise possible après la vérification d’un média sans le téléverser une seconde fois.
- Cartes flash et dimanche : médias facultatifs, dégradés de secours, titre flash sur deux lignes et rendez-vous du dimanche affiché à 18 h.
- Camps en aplats orange et bleu coupés en biais, avec icônes et « VS » ; le camp rejoint reste marqué « Ton camp ». Texte nuit conservé conformément à D-036.
- Lien de partage construit depuis l’origine configurée du serveur.
- Police Poppins chargée pour les goldens ; titres des écrans Défis explicitement liés au style du thème.
- Goldens des deux thèmes régénérés et ouverts : `defis`, `defis-suite`, `defi-flash-relever` et `defi-vote`.
- Retouches D-044 : médias publiés après traitement, textes filtrés maintenus en attente, masquage au 3ᵉ signalement distinct ; actualisation des Défis, notifications aux étapes flash et parcours fermé avec aperçu vidéo ajoutés.
- Les goldens `defi-flash-relever` ont été régénérés dans les deux thèmes et ouverts après ces retouches.

### Écarts visuels restants

- `defis` (nuit et clair) : la photo de danse de p3-01 reste remplacée par le dégradé, car aucun média n’est fourni par les données actuelles ; le titre est maintenant sur deux lignes.
- `defis-suite` (nuit et clair) : la photo du coucher de soleil de p3-02 reste remplacée par le dégradé de secours. La capture montre aussi une partie de la série et ne cadre pas entièrement la carte des camps comme la maquette.
- `defi-flash-relever` et `defi-vote` n’ont pas de maquette dédiée dans p3-01/p3-02 ; leurs goldens ont été vérifiés et leurs titres s’affichent correctement.

### Vérifications

- API : `ℹ tests 223` · `ℹ pass 223` · `ℹ fail 0` · `ℹ skipped 0`.
- Flutter : `03:03 +366 ~3: All tests passed!` (3 tests ignorés).
- Analyse : `No issues found! (ran in 15.1s)`.

### Reprise

Proposer dans `REPRISE.md`, section « État actuel » : lot 7 et ses retouches D-044 implémentés et testés, en attente de relecture ; les photos de couverture et le cadrage complet de la carte des camps restent à valider avant l’essai du fondateur.

### À confirmer

- Aucun point bloquant. Le vote du dimanche ouvre à 18 h, heure du Bénin, et le lien de partage utilise l’origine publique configurée.

## Retouches de l'essai (6 novembre 2026)

1. **D-044, publier librement** (lis la décision) : publications, stories, réponses aux défis, photos de profil et de couverture sont publiées sans validation de la régie. Le filtre de mots interdits s'applique aux textes ; au 3ᵉ signalement de personnes différentes, le contenu est caché jusqu'à la décision de la régie. Mets à jour les tests, les états de l'application (« En attente de validation » seulement pour un texte filtré) et `scripts/essai/donnees.mjs` si besoin. Fichiers autorisés en plus : `apps/api/src/media/`, `apps/api/src/moderation/`, `apps/api/src/posts/`, `apps/api/src/profiles/`.
2. **Onglet Défis toujours à jour :** tirer vers le bas pour actualiser, et rechargement à chaque ouverture de l'onglet et au retour de l'application au premier plan (aujourd'hui, il ne charge qu'une fois).
3. **Notification au lancement d'un défi flash**, à tous ceux qui acceptent les notifications de défis : « ⚡ Défi flash : Ta meilleure danse sur Gbê. 10 minutes, c'est parti ! ». La toucher ouvre le défi. Même chose pour l'ouverture du vote : « Le vote est ouvert : choisis la meilleure réponse ».
4. **« Relever le défi » :** jamais le nom du fichier à l'écran (D-041), un aperçu de la vidéo à la place. Une fois l'envoi fermé, plus de « Réessayer l'envoi » : « Les réponses sont fermées » et le bouton « Aller voter ».
5. Tests serveur avec la base (`skipped 0`), Flutter et analyze verts ; goldens touchés régénérés ; statut « À relire ».
