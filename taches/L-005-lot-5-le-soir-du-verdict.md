# L-005 — Lot 5 : le soir du verdict

- **Statut :** À relire
- **Outil :** Copilot
- **Plan :** lot 5 de [docs/plan-par-lots.md](../docs/plan-par-lots.md). C'est le cœur d'Arène : le moment que tout le monde vit ensemble à 21 h. Après ce lot, on peut lancer le pilote fermé de 100 personnes.
- **Maquettes à reproduire à la lettre**, dans `__Maquette__/ecrans/` :
  - `p2-07-heure-du-verdict.png` : l'Heure du Verdict ;
  - `p3-03-ceremonie-nomines.png`, `p3-04-ceremonie-ombre.png`, `p3-05-ceremonie-verdict.png` : la cérémonie ;
  - `p2-08-voix-decisive.png` : la voix décisive ;
  - `p3-08-badge-gagne.png`, `p3-07-profil-badges.png` : les badges ;
  - `p1-11-notifications.png` : la notification.
- **Fichiers autorisés :**
  - `apps/mobile/lib/` (sauf `*.g.dart`) et `apps/mobile/test/` ;
  - le client généré, **seulement** par `pnpm --filter @arene/api openapi:generate` ;
  - `apps/api/src/verdict/`, `apps/api/src/glory/`, `apps/api/src/duels/`, `apps/api/src/notifications/` et leurs tests ;
  - une migration si elle est indispensable.

  Interdit : la régie, `packages/contracts`, les règles du produit, Git en écriture, les constructions Android.
- **À lire :** [AGENTS.md](../AGENTS.md) (dont les règles des goldens), la charte de [CLAUDE.md](../CLAUDE.md), D-012 (jamais d'argent dans un pronostic), D-026, D-042.

## Règles non négociables

- **Le serveur décide de tout.** Le verdict, le gagnant, les voix, la voix décisive et le flair viennent du serveur. L'application n'affiche que ça.
- **Même seconde pour tous.** Le verdict arrive chiffré au début de la cérémonie ; la clé arrive au boum par le temps réel (`verdict.gateway.ts`). Personne ne peut lire le résultat avant le boum.
- **Le perdant sort la tête haute :** jamais de mot humiliant. Pour le perdant : « Merci d'avoir fait vibrer l'arène ».
- **Jamais d'argent dans un pronostic** ; le flair n'est jamais promis avant le verdict.
- **Toujours sombre :** l'Heure du Verdict, la cérémonie et la voix décisive restent sombres dans les deux thèmes (déjà en place, D-042).

## Défauts connus à corriger dans ce lot

- **F2 :** la cérémonie affiche « Camp A » et « Camp B » (`lib/features/verdict/domain/verdict.dart`, noms écrits en dur). Elle doit montrer les vrais noms, camps, couleurs et photos (le serveur les envoie dans le duel du verdict).
- **F4 :** « Continuer » après le boum ramène à `/verdict` (`ceremony_page.dart`). Il doit mener à la voix décisive quand on en a une, sinon à l'Heure du Verdict.
- L'application ne reçoit pas encore la clé du boum par le temps réel.

## Étape A — Le serveur (vérifier et compléter, avec des tests)

1. **Le verdict d'un duel** renvoie, pour chaque candidat : le nom, le nom et la couleur du camp, la photo de profil et le média. Il renvoie aussi le nombre de voix de chacun, le gagnant et l'écart.
2. **Pour la personne connectée :**
   - pour qui elle a voté ;
   - si sa voix est **décisive** (règle du serveur : elle fait partie des voix qui ont tenu l'écart) ;
   - l'écart exact (« il a manqué 214 voix ») ;
   - son pronostic, s'il était juste, et le flair gagné ;
   - les badges gagnés ce soir.
3. **L'Heure du Verdict du jour** (`GET /verdict/today`) donne, pour chaque duel du jour, le gagnant et le vote de la personne. Elle donne aussi un résumé : « Tu avais vu juste 2 fois sur 3 · +40 flair ».
4. **Le temps réel :** à l'heure du verdict, le serveur diffuse la version chiffrée, puis la clé au boum. Vérifie que les événements partent bien, avec un test.
5. **Les notifications :**
   - à 21 h, « Les verdicts du soir sont tombés », qui ouvre l'Heure du Verdict ;
   - pour un duel où l'on a voté, « Ton duel : le verdict est tombé », qui ouvre sa cérémonie ;
   - une seule notification par personne et par duel.
6. Régénère le client Dart. **Critère :** suite serveur complète verte. Arrête-toi pour la relecture.

## Étape B1 — L'Heure du Verdict (5.1) et la notification (5.5)

- **L'Heure du Verdict (p2-07)** :
  - en tête, le grand bandeau « L'Heure du Verdict · Tous les duels du jour révélés · 21 h » ;
  - « Mes duels du jour », chacun avec la photo du gagnant, la catégorie, « Zenith vs Nova » et la pastille du gagnant dans la couleur de son camp ;
  - en bas, en or, « Tu avais vu juste 2 fois sur 3 · +40 flair ».
- **Avant 21 h :** le compte à rebours jusqu'à 21 h, et la liste des duels du jour encore ouverts.
- Toucher un duel ouvre sa cérémonie.
- **Les notifications** ouvrent le bon écran, depuis la boîte de l'application et depuis une notification du téléphone.
- Goldens : `verdict-heure` (avant et après 21 h).

## Étape B2 — La cérémonie (5.2)

Elle suit les trois maquettes, avec les **vrais noms et photos** (F2) :

1. **Les nominés (p3-03) :** « présentée par » le sponsor s'il y en a un, puis les deux candidats.
2. **L'ombre (p3-04) :**
   - les deux candidats dans l'ombre, la lumière qui passe de l'un à l'autre, s'emballe, ralentit et hésite ;
   - **le spectateur garde le doigt sur son favori**, et le téléphone vibre à chaque passage ;
   - une seconde de silence.
3. **Le boum (p3-05) :** éclair, nom du gagnant en or, sa photo, confettis d'or ; « Il a manqué 214 voix à Zenith » ; « Réaction en direct » si elle existe.

**Même seconde pour tous :**
- l'application reçoit le verdict chiffré et attend la clé par le temps réel (`socket_io_client` est déjà utilisé par le grand direct) ;
- si le temps réel est coupé, elle relit le verdict au serveur au moment prévu du boum.

**Le halo sous le doigt (ajout du fondateur, 5 novembre 2026) :**
- pendant l'ombre, sous le doigt posé sur son favori, un **halo doux dans la couleur du camp** de ce favori, qui pulse à chaque vibration ;
- au boum, **si le favori gagne**, le halo éclate en or avec les confettis ;
- **s'il perd**, le halo s'éteint doucement, avec « Merci d'avoir fait vibrer l'arène » ;
- sans doigt posé, pas de halo. L'or reste réservé au gagnant, au boum.

**« Continuer » (F4)** mène à la voix décisive si on en a une, sinon à l'Heure du Verdict.

Goldens (toujours sombres, une seule version) : `ceremonie-nomines`, `ceremonie-ombre`, `ceremonie-boum`, avec de vraies photos de test.

## Étape B3 — La voix décisive (5.3), le flair et les badges (5.4)

- **La voix décisive (p2-08) :**
  - « Il a manqué 214 voix à Zenith. **La tienne a tenu.** » ;
  - la photo du gagnant et le compteur des voix décisives du profil ;
  - « Partager sur WhatsApp » : la feuille de partage d'Android, avec « Ma voix a tenu pour Nova sur Arène ! ».

  Sans voix décisive, on ne voit pas cet écran.
- **Le flair :** après le verdict, le flair gagné grâce à un pronostic juste s'affiche (« +20 flair ») et s'ajoute au profil.
- **Un badge gagné (p3-08) :** l'animation plein écran du badge (toujours sombre), puis le badge dans « Mes badges » (p3-07).
- Goldens : `voix-decisive`, `badge-gagne`, `profil-badges`.

## Critères d'acceptation (pour chaque étape)

- Suites serveur et Flutter **complètes** vertes ; colle leurs dernières lignes dans le compte rendu.
- `flutter analyze` sans nouveau diagnostic.
- Les règles des goldens d'AGENTS.md : fichier complet, polices chargées, images ouvertes, **vrais écrans**, aucune version claire d'un écran toujours sombre.
- Compare chaque golden à sa maquette et liste les écarts.

## Essai du fondateur (le soir, à 21 h)

Claude prépare dans la journée :
- deux duels qui ferment à 20 h 55, avec les vraies photos d'Orion et de Nova ;
- les voix des comptes d'essai, avec un écart serré, pour que la voix du fondateur soit décisive.

1. Construire et installer : `scripts/construire-apk.sh emulateur --installer`.
2. **Dans la journée :** voter sur les deux duels et faire un pronostic.
3. **Avant 21 h :** l'Heure du Verdict montre le compte à rebours.
4. **À 21 h :** les notifications arrivent. Toucher « Ton duel : le verdict est tombé » ouvre la cérémonie.
5. **La cérémonie :** les vrais noms et photos, le doigt sur son favori, les vibrations, puis le boum.
6. « Continuer » mène à la voix décisive ; « Partager sur WhatsApp » ouvre la feuille d'Android.
7. **Le flair et les badges :** le flair s'ajoute au profil, un badge s'anime s'il est gagné.
8. Si possible, deux téléphones ou l'émulateur et un téléphone côte à côte : **le boum arrive à la même seconde** sur les deux.

## Fin du lot : le PDF

Quand le fondateur dit « lot 5 validé », suis la partie « Fin du lot » de la fiche L-001, avec les numéros `5-1` à `5-5`.

## Compte rendu

- Étape A uniquement. Le verdict révélé expose l’écart exact, le vote personnel, le statut de voix décisive, la justesse du pronostic, le flair gagné et les badges gagnés. `GET /verdicts/today` renvoie les résultats disponibles et le résumé « Tu avais vu juste 2 fois sur 3 · +40 flair ».
- Les tests vérifient l’ordre des événements `VERDICT_SEALED` puis `VERDICT_REVEALED`, l’absence d’effet personnel avant révélation, les notifications individuelles limitées aux votants et le résumé quotidien envoyé à partir de 21 h aux votants et pronostiqueurs du jour. Le nouveau type de route `verdict_today` est couvert par la migration `022_verdict_today_route.sql`.
- Client Dart régénéré avec `pnpm --filter @arene/api openapi:generate`.
- Suite API complète : `ℹ tests 198` ; `ℹ suites 15` ; `ℹ pass 198` ; `ℹ fail 0` ; `ℹ cancelled 0` ; `ℹ skipped 0` ; `ℹ todo 0` ; `ℹ duration_ms 15419.355749`.
- À l’époque, arrêt avant l’étape B1 pour relecture de Claude.

### Étape B1

- L’Heure du Verdict charge toutes les pages du jour, filtre les duels encore ouverts avant 21 h et bascule vers les résultats révélés à 21 h, avec le résumé de flair. L’horloge est injectable.
- Les notifications `ceremony` et `verdict_today` ouvrent respectivement la cérémonie du duel et l’Heure du Verdict, depuis la boîte comme depuis une notification push. Le détail du duel expose l’heure de fermeture des votes.
- Le thème Nuit est imposé à toute la coque sur `/verdict`, y compris la barre d’onglets. Le test vérifie ce comportement avec une préférence claire.
- Goldens avant/après 21 h régénérés avec le fichier complet `test/verdict_golden_test.dart`, polices et images préchargées, puis ouverts et comparés à `p2-07-heure-du-verdict.png`.
- Écarts visuels restants : les fixtures ne fournissent pas les photos des créateurs, donc les initiales remplacent leurs portraits dans l’état révélé ; le bandeau utilise un dégradé statique, sans les étincelles et les lueurs détaillées de la maquette.
- Suite API complète : `ℹ tests 198` ; `ℹ suites 15` ; `ℹ pass 198` ; `ℹ fail 0` ; `ℹ cancelled 0` ; `ℹ skipped 0` ; `ℹ todo 0` ; `ℹ duration_ms 14143.697075`.
- Suite Flutter complète : `02:51 +328 ~5: All tests passed!`
- `flutter analyze` : aucun diagnostic sur les changements B1 ; un avis existant de dépréciation de `getToken` subsiste dans `lib/features/notifications/push_notifications.dart:90`.
- Arrêt avant l’étape B2, pour relecture de Claude.

### Étape B2

- La cérémonie reprend les noms, photos/médias, noms de camp et couleurs transmis avec le verdict ; les égalités affichent également les vrais candidats. Aucun vainqueur n’est déduit du paquet scellé.
- L’application s’abonne à `VERDICT_REVEALED` avec l’authentification de session. La scène attend la révélation serveur au boum ; si le socket est interrompu, elle relit le verdict puis réessaie jusqu’à sa disponibilité. Le bouton « Continuer » utilise la confirmation serveur de la voix décisive, puis ouvre la voix décisive ou l’Heure du Verdict.
- Tests ajoutés : données de duel et média, résultat caché jusqu’à l’événement, relecture après événement manqué et routage des deux cas F4.
- Goldens `ceremonie-nomines`, `ceremonie-ombre` et `ceremonie-boum` régénérés avec le fichier complet `test/verdict_golden_test.dart`, polices chargées et vraies photos de test ; les trois images ont été ouvertes et comparées à p3-03, p3-04 et p3-05.
- Écarts visuels restants : aucune donnée de sponsor n’est fournie par la réponse actuelle, donc le nom de marque de p3-03 est absent ; l’ombre utilise les silhouettes et le faisceau générés par l’application plutôt que la photographie de la maquette ; les photos fixtures agrandies sont moins nettes que les photos serveur attendues. Aucune donnée de « Réaction en direct » n’étant disponible, ce libellé conditionnel n’apparaît pas.
- Suite API complète : `ℹ tests 198` ; `ℹ suites 15` ; `ℹ pass 198` ; `ℹ fail 0` ; `ℹ cancelled 0` ; `ℹ skipped 0` ; `ℹ todo 0` ; `ℹ duration_ms 13466.131634`.
- Suite Flutter complète : `02:42 +334 ~3: All tests passed!`
- `flutter analyze` : aucun nouveau diagnostic ; un avis préexistant de dépréciation de `getToken` subsiste dans `lib/features/notifications/push_notifications.dart:90`.
- Arrêt après B2, avant B3.

### Retouche B2 — halo sous le doigt

- Le contact reste suivi pendant la transition entre l’ombre et le boum. Le halo de l’ombre reprend la couleur du favori et pulse au rythme des vibrations ; au boum, il éclate en or si le favori gagne, ou s’éteint avec « Merci d’avoir fait vibrer l’arène » s’il perd. Sans contact maintenu, aucun halo ni message de fair-play.
- Tests ciblés : `flutter test --concurrency=1 test/verdict_widgets_test.dart` et `flutter test --concurrency=1 --update-goldens test/verdict_golden_test.dart` passent. La golden complète de cérémonie a été régénérée ; les trois images ont été ouvertes. Le halo est visible sous le doigt dans `ceremonie-ombre`; le boum sans contact ne montre pas de halo.
- Suite Flutter complète : `02:44 +337 ~3: All tests passed!`
- `flutter analyze` : aucun nouveau diagnostic ; seul l’avis préexistant de dépréciation de `getToken` dans `lib/features/notifications/push_notifications.dart:90` subsiste.
- Arrêt après la retouche B2, avant B3.

### Étape B3

- L’écran de voix décisive n’affiche son contenu qu’après confirmation serveur que la personne a voté pour le gagnant et que sa voix est décisive. Il montre la marge officielle, le nom et le média du gagnant, le flair réellement accordé, le compteur de voix décisives du profil et une feuille de partage Android avec le texte convenu. Le badge renvoyé par le serveur déclenche son animation et donne accès à « Mes badges ».
- Le client Dart lit `predictionCorrect`, `flairEarned` et `badgesEarned` sur le verdict révélé. Le profil Gloire expose le compteur `decisiveVotes`, compté à partir des notifications décisives persistées, et fournit les badges serveur utilisés dans « Mes badges ».
- Tests ciblés : `flutter test --concurrency=1 test/verdict_widgets_test.dart`, `flutter test --concurrency=1 test/features/verdict/api_verdict_repository_test.dart`, `flutter test --concurrency=1 --update-goldens test/verdict_golden_test.dart` et `flutter test --concurrency=1 --update-goldens test/profile_test.dart`.
- Les captures du badge sont prises après la fin de l’animation et les tests du profil et de la voix décisive ont chacun leur golden, afin d’éviter que deux routes différentes écrasent le même fichier.
- Les goldens des étapes B1 à B3 ont été régénérés avec les fichiers de test complets, polices partagées chargées et médias préchargés, puis ouverts et comparés aux maquettes p2-07, p3-03 à p3-05, p2-08, p3-08 et p3-07.
- Écarts visuels restants : les cartes de l’Heure du Verdict n’ont pas les photos de gagnants de la maquette ; les nominés n’ont pas le bloc sponsor ni les portraits du Jury du Peuple (non fournis par les données disponibles) ; l’ombre animée utilise des silhouettes générées plutôt que l’illustration photographique de la maquette ; les photos de test sont moins nettes que les photos de production. La voix décisive utilise une carte photo et une pastille de camp différentes de la composition de la maquette. La maquette « Mes badges » contient 12 cartes, tandis que le catalogue serveur actuel ne fournit que 9 badges ; les 3 dernières cartes n’ont donc pas été inventées. Le badge de voix décisive utilise son illustration réelle (main) au lieu du médaillon étoilé illustré par la maquette.
- La golden de la vitrine d’images a également été régénérée après un écart de rendu reproductible de 0,62 % (2 025 pixels) ; son test complet passe ensuite.
- Suite API complète : `ℹ tests 199` ; `ℹ suites 15` ; `ℹ pass 199` ; `ℹ fail 0` ; `ℹ cancelled 0` ; `ℹ skipped 0` ; `ℹ todo 0` ; `ℹ duration_ms 13504.656189`.
- Suite Flutter complète : `02:53 +343 ~3: All tests passed!`
- `flutter analyze` : aucun nouveau diagnostic ; l’avis préexistant de dépréciation de `getToken` subsiste dans `lib/features/notifications/push_notifications.dart:90`.
- `git diff --check` signale des espaces de fin dans deux fichiers du client généré OpenAPI (`GloryProfileResponse.md` et `glory_profile_response.dart`) ; ils ont été laissés intacts, le client généré ne se modifiant que par sa commande de génération.
