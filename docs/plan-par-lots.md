# Plan par lots — toutes les fonctionnalités d'Arène

Décidé avec le fondateur le 4 novembre 2026 (fichier `remarque.txt`). On avance **molo-molo, par lots de 5 fonctionnalités**, dans l'ordre des priorités et des dépendances. On ne passe au lot suivant que lorsque les 5 fonctionnalités du lot marchent sur l'émulateur, avec de vrais comptes.

> Pour voir les vignettes des maquettes : ouvre ce fichier dans VS Code, puis « Ouvrir l'aperçu » (Ctrl+Maj+V).

## Comment on fait un lot

1. **Claude écrit la fiche du lot** dans `taches/` : les écrans de maquette à reproduire **à la lettre**, ce que le serveur doit fournir, et les règles décidées qui passent avant la maquette.
2. **Copilot code** le lot, avec ses tests.
3. **Claude compare** chaque écran de l'application avec sa maquette, côte à côte, et vérifie le serveur, avant de dire « à essayer ».
4. **Le fondateur teste** les 5 fonctionnalités avec ses vraies adresses e-mail. Il note ce qui ne va pas.
5. Corrections, puis lot suivant seulement quand les 5 sont vertes.
6. **Quand le fondateur valide le lot, Copilot met à jour le PDF « Ce qui fonctionne dans Arène »** (`docs/fonctionnalites/Arene-fonctionnalites.pdf`), comme indiqué dans la partie « Fin du lot » de chaque fiche.

**Les maquettes de référence** sont dans `__Maquette__/ecrans/`. La série **p** (p1, p2, p3) est la référence principale, déjà corrigée selon les règles d'Arène. La série **o** sert pour les écrans que la série p n'a pas.

**Les règles qui passent avant une maquette** (chaque fiche les rappelle) :
- la tendance (les pourcentages) reste cachée tant qu'on n'a pas voté, et dans un grand direct jusqu'au moment de vérité (o1-05 et o2-02 montrent des % : on ne les reprend pas) ;
- le flair n'est jamais promis à l'avance (p2-04 montre « +20 flair » : on écrit « le flair sera confirmé après le verdict ») ;
- jamais d'argent en jeu dans un pronostic ; les cadeaux ne changent jamais le résultat ;
- les deux candidats d'un duel ont toujours le même poids à l'écran ;
- jamais de duel sur le physique d'une personne, jamais pays, ethnie ni religion ;
- aucun message de développeur ni d'erreur permanente à l'écran (D-041).

**État aujourd'hui :** ✅ marche · 🟠 existe mais incomplet, pas testé, ou loin de la maquette · ⬜ absent ou pas branché au serveur

---

## Lot 0 — Le socle visuel (deux thèmes, D-042) · fiche [L-000](../taches/L-000-lot-0-socle-visuel.md)

Tes remarques 1 et 2 : l'interface doit ressembler aux maquettes, plus aérée. Tu as choisi le thème sombre « Nuit » (l'ambiance actuelle avec les cartes aérées) et un thème clair, au choix de chacun : voir [docs/maquette/themes-choisis.html](maquette/themes-choisis.html).

<img src="../__Maquette__/ecrans/p1-03-accueil.png" width="110"> <img src="../__Maquette__/ecrans/o2-01-accueil.png" width="110"> <img src="../__Maquette__/ecrans/o2-11-parametres.png" width="110">

| # | Fonctionnalité | Maquettes | Aujourd'hui |
|---|---|---|---|
| 0.1 | Deux thèmes : sombre « Nuit » par défaut et clair ; les moments de spectacle restent sombres | themes-choisis | ⬜ |
| 0.2 | Cartes aérées : plus de gros contours, photo en pleine largeur | p1-03, o2-01 | 🟠 cadres lourds |
| 0.3 | En-têtes et barre du bas comme les maquettes ; Tendances et Suivis annoncés « Bientôt » au toucher | p1-03, o2-01 | 🟠 |
| 0.4 | Textes humains : plus jamais « serveur », « Démo » ni message d'erreur technique à l'écran | — | 🟠 textes de développeur |
| 0.5 | Paramètres → Apparence (Sombre, Clair, Comme le téléphone) ; bouton Paramètres dans le profil | o2-11, p3-06 | 🟠 bouton ✅, Apparence à faire |

## Lot 1 — Entrer dans Arène · ✅ validé par le fondateur le 4 novembre 2026

<img src="../__Maquette__/ecrans/p1-01-lancement.png" width="110"> <img src="../__Maquette__/ecrans/p1-02-connexion.png" width="110"> <img src="../__Maquette__/ecrans/o1-02-connexion.png" width="110"> <img src="../__Maquette__/ecrans/o2-11-parametres.png" width="110">

| # | Fonctionnalité | Maquettes | Aujourd'hui |
|---|---|---|---|
| 1.1 | Écran de lancement : Commencer, Se connecter | p1-01 | ✅ |
| 1.2 | Inscription avec une vraie adresse e-mail et son code ; reprendre une inscription non terminée (fiche B-028) | o1-02 | ✅ |
| 1.3 | Connexion par e-mail ou téléphone, mot de passe oublié | p1-02 | ✅ |
| 1.4 | Continuer avec Google (Facebook reporté : la création de l'application Facebook demande un code WhatsApp qui n'arrive pas ; le bouton reste caché) | p1-02 | ✅ Google |
| 1.5 | Rester connecté ; Paramètres et Se déconnecter | o2-11 | ✅ |

## Lot 2 — Le fil · fiche [L-002](../taches/L-002-lot-2-le-fil.md)

Ta remarque 3 : une publication se présente comme sur la maquette.

<img src="../__Maquette__/ecrans/o2-01-accueil.png" width="110"> <img src="../__Maquette__/ecrans/o2-09-details-publication.png" width="110"> <img src="../__Maquette__/ecrans/o3-04-commentaires.png" width="110">

| # | Fonctionnalité | Maquettes | Aujourd'hui |
|---|---|---|---|
| 2.1 | Carte de publication : photo et nom de l'auteur, badge, heure, « Suivre », menu ⋮, texte, photo ou vidéo en pleine largeur, compteurs | o2-01 | 🟠 pas d'auteur (le serveur l'envoie déjà) |
| 2.2 | « Suivre » directement depuis le fil (le serveur doit dire si on suit déjà la personne) | o2-01 | ⬜ |
| 2.3 | J'aime, commenter, partager | o2-01, o3-04 | 🟠 pas testé |
| 2.4 | Détail d'une publication, plusieurs photos (1/3), enregistrer | o2-09 | 🟠 pas testé |
| 2.5 | Fil sans fin : chargement continu, tirer pour actualiser, « Tu as tout vu », fil vide expliqué | p1-03 | 🟠 pas de fin ni de fil vide |

## Lot 3 — Les duels · fiche [L-003](../taches/L-003-lot-3-les-duels.md)

Ta remarque 4 : une carte de duel moderne, un seul bouton, et savoir qui a lancé le duel.

<img src="../__Maquette__/ecrans/p1-03-accueil.png" width="110"> <img src="../__Maquette__/ecrans/p2-01-avant-vote.png" width="110"> <img src="../__Maquette__/ecrans/p2-02-candidat-choisi.png" width="110"> <img src="../__Maquette__/ecrans/p2-03-voix-enregistree.png" width="110"> <img src="../__Maquette__/ecrans/p1-06-detail-duel.png" width="110"> <img src="../__Maquette__/ecrans/p2-04-pronostic.png" width="110">

| # | Fonctionnalité | Maquettes | Aujourd'hui |
|---|---|---|---|
| 3.1 | Carte de duel dans le fil : deux photos bord à bord, VS, noms posés sur les photos, « 8 204 votants · Verdict à 21 h », **un seul bouton** ; image d'aperçu pour les vidéos | p1-03 | 🟠 trop de boutons, pas d'aperçu vidéo |
| 3.2 | Écran du duel : voir les médias en grand, choisir, « Voter pour… », reçu, tendance après le vote | p2-01, p2-02, p2-03 | ✅ photo ; 🟠 vidéo pas testée |
| 3.3 | Onglet Duels : liste, passer d'un duel à l'autre en glissant | p1-04, p1-07 | 🟠 pas testé |
| 3.4 | Pronostic « Qui va gagner ? » | p2-04 | 🟠 pas testé |
| 3.5 | Qui a lancé le duel ; partager un duel (WhatsApp, et dans le fil de sa tribu) | p1-03 | ⬜ |

## Lot 4 — Publier et mon profil · fiche [L-004](../taches/L-004-lot-4-publier-et-mon-profil.md)

<img src="../__Maquette__/ecrans/o2-03-creer-publication.png" width="110"> <img src="../__Maquette__/ecrans/p3-06-profil-vitrine.png" width="110"> <img src="../__Maquette__/ecrans/p2-09-mes-votes.png" width="110"> <img src="../__Maquette__/ecrans/p1-08-profil-createur.png" width="110"> <img src="../__Maquette__/ecrans/o3-06-abonnes.png" width="110">

| # | Fonctionnalité | Maquettes | Aujourd'hui |
|---|---|---|---|
| 4.1 | Créer une publication : photo, vidéo, plusieurs photos, qui peut la voir | o2-03 | 🟠 pas testé |
| 4.2 | Stories : publier, regarder, passer à la suivante | o2-01 | 🟠 pas testé |
| 4.3 | Validation par la régie, et notification « publiée » ou « refusée, voici pourquoi » | — | 🟠 page de la régie prête, notification pas testée |
| 4.4 | Mon profil : vitrine, mes publications, mes duels, mes votes ; photo de profil et de couverture (fiche B-020) | p3-06, p2-09 | 🟠 photo et couverture absentes |
| 4.5 | Profil d'un créateur, s'abonner, abonnés et abonnements | p1-08, o3-06 | 🟠 pas testé |
| 4.6 | **Ajout du fondateur :** des commentaires vivants. « Répondre » (réponses rangées sous le commentaire, « Voir 3 réponses », une réponse à une réponse commence par « @pseudo », pas d'escalier infini) ; cœur sur les commentaires avec son nombre ; « ❤ par Orion » quand l'auteur de la publication aime un commentaire ; épingler un commentaire ; notifications « a répondu à ton commentaire » et « a aimé ton commentaire ». Les règles de D-043 s'appliquent aux réponses | o3-04 | ⬜ le serveur ne connaît ni les réponses ni les cœurs |

## Lot 5 — Le soir du verdict · fiche [L-005](../taches/L-005-lot-5-le-soir-du-verdict.md)

<img src="../__Maquette__/ecrans/p2-07-heure-du-verdict.png" width="110"> <img src="../__Maquette__/ecrans/p3-03-ceremonie-nomines.png" width="110"> <img src="../__Maquette__/ecrans/p3-04-ceremonie-ombre.png" width="110"> <img src="../__Maquette__/ecrans/p3-05-ceremonie-verdict.png" width="110"> <img src="../__Maquette__/ecrans/p2-08-voix-decisive.png" width="110"> <img src="../__Maquette__/ecrans/p3-08-badge-gagne.png" width="110">

| # | Fonctionnalité | Maquettes | Aujourd'hui |
|---|---|---|---|
| 5.1 | L'Heure du Verdict à 21 h : tous les duels du jour | p2-07 | 🟠 pas testée en vrai |
| 5.2 | La cérémonie : nominés, ombre et doigt sur son favori, puis le boum, avec les vrais noms et photos | p3-03, p3-04, p3-05 | 🟠 « Camp A / Camp B » sans noms ni photos |
| 5.3 | La voix décisive et son partage sur WhatsApp | p2-08 | 🟠 jamais atteinte |
| 5.4 | Flair réel, badges gagnés | p3-08, p3-07 | 🟠 pas testé |
| 5.5 | Notification du verdict qui ouvre la cérémonie | p1-11 | ⬜ notifications sur téléphone pas vérifiées |

---

## Plus tard : la confiance du vote (reportée par le fondateur le 5 novembre 2026)

Ajouté le 5 novembre 2026, après la relecture de ChatGPT : « une voix par appareil » ne veut pas dire « une voix par personne ». À traiter avant le pilote, en lot court.

| # | Fonctionnalité | Aujourd'hui |
|---|---|---|
| C.1 | Numéro de téléphone vérifié par SMS **une seule fois**, au premier vote (comme WhatsApp), puis plus jamais : un numéro = une personne. Regarder ne demande rien | ⬜ vote dès que l'e-mail est vérifié (D-038) |
| C.2 | Jusqu'à deux comptes par téléphone, pour une famille qui partage un appareil, chacun avec sa propre voix | ⬜ une seule voix par appareil |
| C.3 | Détection des groupes de comptes suspects (même réseau, mêmes horaires de vote, comptes tout neufs) : leurs voix sont mises de côté et vérifiées par la régie | ⬜ |
| C.4 | Bilan de confiance après chaque verdict : nombre de voix comptées, nombre de voix écartées et pourquoi | ⬜ |

## Après le pilote : les lots suivants

### Lot 6 — Découvrir · fiche [L-006](../taches/L-006-lot-6-decouvrir.md)

<img src="../__Maquette__/ecrans/p1-11-notifications.png" width="110"> <img src="../__Maquette__/ecrans/p1-12-recherche.png" width="110"> <img src="../__Maquette__/ecrans/o3-01-decouverte.png" width="110">

| # | Fonctionnalité | Maquettes | Aujourd'hui |
|---|---|---|---|
| 6.1 | Boîte des notifications, filtres, tout marquer comme lu | p1-11, o2-10 | 🟠 pas testée |
| 6.2 | Notifications sur le téléphone | — | ⬜ pas vérifiées |
| 6.3 | Recherche : créateurs, publications, communautés | p1-12, o3-03 | ⬜ résultats écrits en dur |
| 6.4 | Onglet Tendances (« Ça buzz », créateurs populaires) | o3-01 | ⬜ |
| 6.5 | Onglet Suivis (seulement les personnes suivies) | p1-03 | ⬜ |
| 6.6 | **Ajout du fondateur :** un fil « Pour toi » composé, et non plus rangé par date. À chaque actualisation : 2 ou 3 nouveautés pas encore vues, puis un mélange (personnes suivies, publications qui plaisent, créateurs à découvrir). Ce qui a été vu descend ; jamais deux fois la même publication d'affilée. Le fil suit la journée d'Arène : avant 20 h 55, les duels pas encore votés remontent (« Il te reste 2 duels à voter ») ; après 21 h, les verdicts passent en premier | p1-03 | ⬜ |

### Lot 7 — Les défis · fiche [L-007](../taches/L-007-lot-7-les-defis.md)

<img src="../__Maquette__/ecrans/p3-01-defis.png" width="110"> <img src="../__Maquette__/ecrans/p3-02-defis-suite.png" width="110">

| # | Fonctionnalité | Maquettes | Aujourd'hui |
|---|---|---|---|
| 7.1 | Défi flash de 10 minutes, « Relever le défi » avec sa vidéo | p3-01 | 🟠 pas testé |
| 7.2 | Quêtes du jour (voter, pronostiquer, partager) | p3-01 | 🟠 pas testé |
| 7.3 | Série de jours et gel de série | p3-01 | 🟠 pas testé |
| 7.4 | Rendez-vous photo du dimanche | p3-02 | 🟠 pas testé |
| 7.5 | Choisis ton camp de la semaine | p3-02 | 🟠 pas testé |

### Lot 8 — Créateurs et communautés · fiche [L-008](../taches/L-008-lot-8-createurs-et-communautes.md)

<img src="../__Maquette__/ecrans/p1-08-profil-createur.png" width="110"> <img src="../__Maquette__/ecrans/o2-04-communautes.png" width="110">

| # | Fonctionnalité | Maquettes | Aujourd'hui |
|---|---|---|---|
| 8.1 | Devenir créateur vérifié (demande, et validation dans la régie : fiche R-004) | — | 🟠 |
| 8.2 | « Défier » un créateur (fiches B-029 et F-046) | p1-08, p1-03 | ⬜ |
| 8.3 | Personnaliser son camp : nom et couleur | — | 🟠 pas testé |
| 8.4 | Communautés et tribus : rejoindre, quitter | o2-04 | 🟠 pas testé |
| 8.5 | Signaler, bloquer | o3-07 | ⬜ |

### Lot 9 — Saisons et gloire · fiche [L-009](../taches/L-009-lot-9-saisons-et-gloire.md)

<img src="../__Maquette__/ecrans/p3-09-saisons.png" width="110"> <img src="../__Maquette__/ecrans/p1-09-classement.png" width="110"> <img src="../__Maquette__/ecrans/p3-07-profil-badges.png" width="110">

| # | Fonctionnalité | Maquettes | Aujourd'hui |
|---|---|---|---|
| 9.1 | Saison : tableau à élimination directe | p3-09 | 🟠 pas testé |
| 9.2 | Classements des créateurs et des tribus | p1-09, p3-09 | 🟠 pas testé |
| 9.3 | Jury du Peuple du samedi | p3-03 | ⬜ |
| 9.4 | Générique de fin de saison, avec le nom de chaque votant | — | 🟠 pas testé |
| 9.5 | Vitrine des coupes et des badges | p3-06, p3-07 | 🟠 pas testé |

### Lot 10 — Le grand direct · fiche [L-010](../taches/L-010-lot-10-le-grand-direct.md)

<img src="../__Maquette__/ecrans/p2-05-grand-direct.png" width="110"> <img src="../__Maquette__/ecrans/p2-06-vote-direct.png" width="110">

| # | Fonctionnalité | Maquettes | Aujourd'hui |
|---|---|---|---|
| 10.1 | Savoir qu'un direct a lieu et le rejoindre depuis l'accueil (fiche F-045) | p1-03 | ⬜ |
| 10.2 | Le créateur en plein écran (choix du fournisseur vidéo à faire) | p2-05 | ⬜ |
| 10.3 | Vote de manche, avec présence pendant les deux passages | p2-06 | ⬜ |
| 10.4 | Tambour, réactions, énergie des équipes | p2-05 | ⬜ |
| 10.5 | Cadeaux et leur cri | p2-05, p3-10 | ⬜ dépend du lot 11 |

### Lot 11 — L'argent · fiche [L-011](../taches/L-011-lot-11-l-argent.md)

<img src="../__Maquette__/ecrans/p1-10-portefeuille.png" width="110"> <img src="../__Maquette__/ecrans/p3-10-boutique.png" width="110">

| # | Fonctionnalité | Maquettes | Aujourd'hui |
|---|---|---|---|
| 11.1 | Portefeuille et plafond du jour | p1-10 | ⬜ simulation |
| 11.2 | Recharger (Google Play, Mobile Money) | p1-10 | ⬜ |
| 11.3 | Boutique des cadeaux | p3-10 | ⬜ simulation |
| 11.4 | Historique et reçus | p1-10 | ⬜ |
| 11.5 | Revenus des créateurs | o1-07 | ⬜ |

### Lot 12 — Mon compte et l'aide · fiche [L-012](../taches/L-012-lot-12-mon-compte-et-l-aide.md)

<img src="../__Maquette__/ecrans/o2-11-parametres.png" width="110"> <img src="../__Maquette__/ecrans/o3-07-centre-aide.png" width="110">

| # | Fonctionnalité | Maquettes | Aujourd'hui |
|---|---|---|---|
| 12.1 | Changer e-mail, téléphone, mot de passe | o2-11 | ⬜ écrans pas branchés |
| 12.2 | Double vérification, appareils connectés | o2-11 | ⬜ |
| 12.3 | Confidentialité, mode économie de données | o2-11 | ⬜ |
| 12.4 | Centre d'aide : questions, contacter, signaler | o3-07 | ⬜ rien n'est envoyé |
| 12.5 | Supprimer son compte | o2-11 | ⬜ |
| 12.6 | Continuer avec Facebook (reporté du lot 1) | p1-02 | ⬜ application Facebook à créer |


## Après le lot 12 (décidé par le fondateur le 6 novembre 2026)

1. **Le grand essai de tous les lots**, un par un, par le fondateur (fiches L-001 à L-012). Chaque défaut trouvé est corrigé avant la suite.
2. **La phase « Éclat » : rendre Arène irrésistible.** Une interface riche et moderne qui donne envie d'ouvrir l'application chaque jour, sans jamais casser ce qui est validé (« garder ce qu'il aime ») :
   - **les cris des cadeaux personnalisés** : chaque cadeau a son son, son animation et son cri dans l'arène ; le créateur peut choisir le cri de sa tribu ;
   - **des cadeaux de types variés** : petits, rares, légendaires en or, cadeaux de tribu, cadeau du sponsor ;
   - **des fonctionnalités complétées** là où les écrans sont encore simples ;
   - **une interface plus vivante** : animations, transitions, lumières, retours au toucher (vibrations).
   - **la navigation, demandée par le fondateur le 6 novembre** : les boutons de navigation en onglets en haut, qui défilent sur le côté, comme sur Facebook ;
   - **les stories en cartes**, comme sur Facebook (grande carte avec l'image de la story, la photo du créateur dans un rond en haut, son nom en bas, une carte « Créer une story » en premier), mais en plus moderne : le fondateur veut d'autres formes que le simple rond.
   Elle sera découpée en lots de 5, avec une fiche chacun, après le grand essai. Les idées de [idees-en-attente.md](idees-en-attente.md) y seront reprises.

---

## Et maintenant

1. **Le fondateur valide ce plan** (ordre des lots, contenu de chaque lot).
2. Claude prépare la **page de comparaison des palettes** (lot 0.1) : tu choisis en la regardant.
3. Claude écrit la **fiche du lot 0**, puis celle du **lot 1**. Copilot code, Claude compare aux maquettes, tu testes avec tes vraies adresses.

Les nouvelles idées attendent la fin des lots 0 à 10 dans [idees-en-attente.md](idees-en-attente.md).

La campagne d'essais E-001 est en pause : elle passait l'application en revue telle qu'elle est, alors qu'on la remet d'abord sur les maquettes. Ce qu'elle a trouvé reste valable et sera repris dans les lots.
