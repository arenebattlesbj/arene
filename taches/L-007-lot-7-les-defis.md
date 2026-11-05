# L-007 — Lot 7 : les défis

- **Statut :** En cours (Copilot), lot 6 validé le 5 novembre 2026. Fais tout le lot d'un coup ; Claude vérifie tout à la fin.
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

_À remplir par Copilot à la fin du lot._
