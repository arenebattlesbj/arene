# L-006 — Lot 6 : découvrir

- **Statut :** ✅ Validé par le fondateur (5 novembre 2026)
- **Outil :** Copilot
- **Plan :** lot 6 de [docs/plan-par-lots.md](../docs/plan-par-lots.md), avec l'ajout 6.6 du fondateur. Le lot « confiance du vote » est reporté à plus tard (choix du fondateur, 5 novembre 2026).
- **Maquettes à reproduire à la lettre**, dans `__Maquette__/ecrans/` :
  - `p1-11-notifications.png`, `o2-10-notifications.png` : les notifications ;
  - `p1-12-recherche.png`, `o3-03-recherche.png` : la recherche ;
  - `o3-01-decouverte.png` : l'onglet Tendances ;
  - `p1-03-accueil.png` : les onglets du fil.

  Couleurs : les deux thèmes (D-042).
- **Fichiers autorisés :**
  - `apps/mobile/lib/` (sauf `*.g.dart`) et `apps/mobile/test/` ;
  - le client généré, **seulement** par `pnpm --filter @arene/api openapi:generate` ;
  - `apps/api/src/feed/`, `apps/api/src/posts/`, `apps/api/src/profiles/`, `apps/api/src/notifications/`, un nouveau module `apps/api/src/search/`, et leurs tests ;
  - une migration si elle est indispensable (index de recherche, par exemple).

  Interdit : la régie, `packages/contracts`, les règles du produit, Git en écriture, les constructions Android.
- **À lire d'abord :** [REPRISE.md](../REPRISE.md) (section 8, les pièges), [AGENTS.md](../AGENTS.md) (règles des goldens), D-013, D-041, D-042.

## Ce qui existe déjà

- **Notifications :**
  - `GET /notifications`, `POST /notifications/:id/read`, `POST /notifications/read-all` ;
  - les préférences ;
  - `POST` et `DELETE /notifications/tokens` ;
  - l'envoi sur le téléphone par Firebase (`notifications/push-sender.ts`).
- **Pas de route de recherche** : la page Recherche de l'application affiche des résultats écrits en dur.
- **Le fil (`GET /feed`) n'a pas de mode** : il est rangé par date, du plus récent au plus ancien. Les onglets « Tendances » et « Suivis » affichent « Bientôt ».

## 6.1 — La boîte des notifications (p1-11, o2-10)

- La liste réelle, chaque notification avec :
  - l'icône ou la photo de son auteur ;
  - le texte, et l'heure (« il y a 5 min ») ;
  - un point orange tant qu'elle n'est pas lue.
- **Filtres :** Toutes, Duels, Communautés, Système, comme aujourd'hui, branchés sur le serveur.
- **« Tout marquer comme lu »** ; toucher une notification la marque comme lue et ouvre le bon écran (duel, cérémonie, publication, profil, page du refus…).
- **Le nombre de notifications non lues** est affiché sur la cloche de l'accueil, comme le compteur du bouton Accueil.
- Chargement continu en faisant défiler, et un état vide humain : « Rien de neuf pour l'instant. »

## 6.2 — Les notifications sur le téléphone

- À la connexion, l'application demande la permission (Android 13 et plus), puis enregistre son jeton (`POST /notifications/tokens`). À la déconnexion, elle le retire.
- **Remplace `getToken` déprécié** par l'API recommandée : l'avertissement de `flutter analyze` doit disparaître.
- Toucher une notification du téléphone ouvre le bon écran, que l'application soit fermée, en arrière-plan ou ouverte.
- Les préférences de notifications sont respectées.
- **Serveur :** vérifie que les notifications du verdict (lot 5) et des publications (lot 4) partent bien sur le téléphone, avec un test de l'envoi (expéditeur Firebase simulé).

## 6.3 — La recherche (p1-12, o3-03)

- **Serveur :** un nouveau `GET /search?q=…&type=all|creators|posts|communities&cursor=…`.
  - Il cherche les créateurs (par pseudo), les publications validées (dans le texte et les hashtags) et les communautés, si elles existent.
  - Recherche sans accents ni majuscules, à partir de 2 caractères.
  - Les comptes bloqués et les contenus non visibles sont exclus. Résultats par pages.
  - Tests.
- **Application :**
  - les résultats réels, à la place des données écrites en dur, avec les filtres Tout, Créateurs, Publications et Communautés ;
  - « Suivre » ou « Rejoindre » sur chaque ligne ;
  - les recherches récentes (gardées sur le téléphone) ;
  - un état vide : « Aucun résultat pour “…” ».

## 6.4 — L'onglet Tendances (o3-01)

- **Serveur :** `GET /feed?mode=tendances` :
  - « Ça buzz » : les publications et les duels les plus aimés, commentés et votés des dernières 48 heures ;
  - les créateurs les plus suivis cette semaine ;
  - les hashtags du moment.
- **Application :** l'onglet « Tendances » du fil, comme `o3-01`. Il remplace le « Bientôt ».

## 6.5 — L'onglet Suivis

- **Serveur :** `GET /feed?mode=suivis` : seulement les publications, stories et duels des personnes suivies.
- **Application :** l'onglet « Suivis » du fil. Il remplace le « Bientôt ». Sans abonnement : « Suis des créateurs pour voir leurs publications ici », avec des suggestions.

## 6.6 — Le fil « Pour toi » composé (ajout du fondateur)

- **Serveur :** `GET /feed` (mode « pour toi », celui par défaut) ne range plus seulement par date. À chaque actualisation :
  1. d'abord, 2 ou 3 nouveautés pas encore vues ;
  2. puis un mélange de publications des personnes suivies, de publications qui plaisent et de créateurs à découvrir ;
  3. ce qui a déjà été vu descend, et jamais deux fois la même publication d'affilée.
- **Le fil suit la journée d'Arène :**
  - avant 20 h 55, les duels **pas encore votés** par la personne remontent, avec « Il te reste 2 duels à voter » ;
  - après 21 h, les verdicts du soir passent en premier.
- Ce qui a été vu : l'application signale au serveur les publications réellement affichées (au moins une seconde à l'écran), par lots, sans ralentir le fil.
- Tests du serveur pour chaque règle.

## Critères d'acceptation (à la fin du lot)

- Suites serveur et Flutter **complètes** vertes ; colle leurs dernières lignes dans le compte rendu.
- `flutter analyze` sans **aucun** diagnostic (l'avertissement `getToken` a disparu).
- Plus aucun résultat écrit en dur dans la recherche, ni « Bientôt » sur Tendances et Suivis.
- Goldens, dans les deux thèmes, en suivant les règles d'AGENTS.md :
  - `notifications` ;
  - `recherche` ;
  - `fil-tendances` ;
  - `fil-suivis` (avec et sans abonnements).
- Compare chaque golden à sa maquette et liste les écarts.
- Propose la mise à jour de l'« État actuel » de [REPRISE.md](../REPRISE.md).

## Essai du fondateur

1. Construire et installer : `scripts/construire-apk.sh emulateur --installer`.
2. **Notifications :** la cloche affiche le nombre de notifications non lues ; filtrer ; « Tout marquer comme lu » ; toucher une notification ouvre le bon écran.
3. **Sur le téléphone :** application fermée, Claude publie un commentaire sous ta publication. La notification arrive, et la toucher ouvre la publication.
4. **Recherche :** chercher « orion », « nova », « #danse » ; s'abonner depuis un résultat.
5. **Tendances et Suivis :** le contenu change selon l'onglet.
6. **Pour toi :** actualiser plusieurs fois. Les nouveautés passent en tête, et les duels pas encore votés remontent avant 20 h 55.

## Fin du lot : le PDF

Quand le fondateur dit « lot 6 validé », suis la partie « Fin du lot » de la fiche L-001, avec les numéros `6-1` à `6-6`.

## Compte rendu

### Réalisé

- Lot 6.1 à 6.6 : notifications (filtres, lecture, préférences et push), recherche serveur et mobile, Tendances, Suivis et composition du fil « Pour toi ».
- Ajout du classement et de la pagination du fil, des duels à voter et des verdicts disponibles selon l'heure serveur, des suggestions de créateurs et du signalement des publications effectivement vues.
- Client Dart régénéré avec `pnpm --filter @arene/api openapi:generate`.
- Correction du test du fil : le test fait défiler le `Scrollable` plutôt que le widget `ListView`.
- Aucun APK construit. Aucune commande Git en écriture.

### Vérifications

- API : `pnpm --filter @arene/api test` — `ℹ tests 126`, `ℹ pass 124`, `ℹ fail 0`, `ℹ skipped 2`, `ℹ duration_ms 6110.021161`. Les tests PostgreSQL sont ignorés faute de `DATABASE_URL_TEST`.
- Flutter : `cd apps/mobile && flutter test --concurrency=1` — `03:04 +352 ~3: All tests passed!`
- Analyse Flutter : `cd apps/mobile && flutter analyze` — `No issues found! (ran in 16.2s)`.

### Goldens et écarts visuels observés

Goldens ouverts et comparés aux maquettes du lot en Nuit et Clair :

- Notifications (`p1-11`, `o2-10`) : filtres, cartes et navigation sont présents ; la carte « Préférences de notifications » ajoute un élément absent des maquettes. Les avatars illustrés sont remplacés par des icônes, et plusieurs textes/exemples diffèrent.
- Recherche (`p1-12`, `o3-03`) : l'écran fonctionne dans les deux thèmes, mais le titre remplace l'entête/logo de la maquette ; « Résultats » et « Voir tout » manquent ; les portraits sont des icônes génériques et les exemples ne reproduisent pas les photos de la maquette.
- Tendances (`o3-01`) : onglet, duel, hashtags et créateurs sont visibles ; le duel utilise des visuels de remplacement au lieu des portraits, et la carte des créateurs populaires est partiellement hors écran.
- Suivis avec contenus (`p1-03`) : bannière du verdict, stories et duel sont présents, mais les médias sont des dégradés/initiales au lieu des photos de la maquette. La navigation basse est absente des goldens qui rendent `HomePage` seule.
- Suivis sans abonnements : le message et les suggestions sont présents ; cet état n'a pas de maquette dédiée. La bannière et les stories restent cohérentes avec `p1-03`, mais la navigation basse n'apparaît pas.
- Aucun bandeau DEBUG n'est visible.

### Proposition pour `REPRISE.md`

Dans « État actuel », remplacer « 6 à 12 — Pas commencés » par : « Lot 6 — Code terminé, suites complètes passées, analyse Flutter sans diagnostic ; à relire par Claude, puis essai du fondateur. Les écarts visuels sont consignés dans la fiche L-006. » Ne pas cocher d'étape MVP avant validation.

### Relecture de Claude (5 novembre 2026)

- Suite serveur **avec la base** : 3 échecs que Copilot n'avait pas vus (il l'avait lancée sans `DATABASE_URL_TEST`).
  - `GET /feed` répondait 500 pour tout le monde : tri sur `feed_rank` dans un `case` (refusé par PostgreSQL) dans les duels et les publications, et curseur initial `Number.MAX_SAFE_INTEGER` trop grand pour un `integer`. Corrigé.
  - `POST /profiles/:id/tribe-membership` répondait 201 au lieu de 200. Corrigé.
- Après correction : serveur 211/211, Flutter 352 (+3 ignorés), `flutter analyze` sans diagnostic. Fil, Tendances et recherche vérifiés sur le serveur réel.
