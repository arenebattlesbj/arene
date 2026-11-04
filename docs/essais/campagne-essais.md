# Campagne d'essais réels — application Arène

But : vérifier, fonction par fonction, sur l'émulateur et contre le vrai serveur du PC, que l'application et le serveur se parlent bien. Quand tout ce qui est branché est vert, on ajoute des fonctions et on améliore.

## Comment on travaille

1. **Le fondateur fait les essais**, dans l'ordre des parcours (A, B, C…), une ligne à la fois.
2. **Copilot le guide** avec la fiche [E-001](../../taches/E-001-campagne-essais-guidee.md) : il annonce chaque ligne, et quand ce que tu vois n'est pas ce qui est écrit dans « Ce que tu dois voir », tu lui donnes **le numéro de la ligne, une capture, et ce que tu attendais** (exemple : « C4 : la vidéo ne se lance pas »).
3. Copilot cherche la cause (application, serveur, base de données), corrige ce qui est dans son périmètre, te donne les commandes pour reconstruire l'application, et tu refais la ligne. Ce qui sort de son périmètre est noté « Pour Claude ».
4. Copilot met à jour la colonne « État » et tient le [compte rendu](compte-rendu.md).
5. À la fin, Claude relit le compte rendu et toutes les modifications, puis les enregistre.

**États :** ⬜ à tester · ✅ fonctionne · ❌ défaut (fiche indiquée) · ⏸ pas encore branché au serveur : à tester quand sa fiche sera faite

## Avant de commencer

- Le serveur du PC tourne : `scripts/arene-pc.sh etat` (sinon `scripts/arene-pc.sh demarrer`).
- L'émulateur est déverrouillé.
- Les données du jour sont prêtes : un duel photo et un duel vidéo (Orion contre Nova, vote jusqu'à 20 h 55), et au moins 25 publications. Pour les recréer un autre jour : `node scripts/essai/comptes.mjs`, puis `scripts/essai/medias.sh --emulateur`, puis `node scripts/essai/donnees.mjs`.
- Les photos et vidéos d'essai sont dans la galerie de l'émulateur, album « Arene-essai ».
- Les mots de passe des comptes d'essai sont dans `.local/comptes-essai.txt`, sur le PC uniquement.

## Les types de comptes

| Type | Compte | À quoi il sert |
|---|---|---|
| Nouveau compte par e-mail | celui que tu crées (ta vraie adresse) | Inscription complète, code reçu par e-mail |
| Google | ton compte Google | Connexion en un clic |
| Facebook | ton compte Facebook | Connexion en un clic (bloqué, voir A7) |
| Téléphone | Votant_Essai, numéro `+2290190000001` | Connexion par numéro |
| Spectateur | Votant_Essai | Voter, commenter, suivre |
| Compte non vérifié | une inscription où tu ne saisis pas le code | Vérifier ce qui reste interdit (voter) |
| Créateur vérifié | Orion, Nova | Voir son propre duel (sans pouvoir voter dessus), publier ; code par e-mail à la première connexion sur un téléphone (A11) |
| Régie | Carrache_Regie, sur http://localhost:3001 | Approuver, refuser, composer les duels |

**Règle à connaître :** une seule voix par duel et par téléphone. Si tu as voté sur un duel avec un compte, un autre compte sur le même émulateur ne peut plus voter sur ce duel : c'est voulu (ligne C8).

---

## A. Compte

| # | Ce que tu fais | Ce que tu dois voir | Compte | État |
|---|---|---|---|---|
| A1 | « Commencer », remplir pseudo, e-mail, mot de passe | L'écran « Vérifier ton e-mail » ; un code arrive dans ta boîte | Nouveau | ⬜ |
| A2 | Saisir le code reçu | L'accueil, connecté | Nouveau | ⬜ |
| A3 | Se connecter par e-mail et mot de passe | L'accueil | Spectateur | ✅ 3 nov. |
| A4 | Se connecter avec le numéro `+2290190000001` | L'accueil | Téléphone | ⬜ |
| A5 | Se tromper de mot de passe | Un message clair ; aucun accès | Spectateur | ⬜ |
| A6 | « Continuer avec Google » | L'accueil | Google | ✅ 3 nov. |
| A7 | « Continuer avec Facebook » | L'accueil | Facebook | ❌ erreur du module Facebook au démarrage |
| A8 | « Mot de passe oublié » : code par e-mail, nouveau mot de passe | Connexion possible avec le nouveau mot de passe | Nouveau | ⬜ |
| A9 | Fermer l'application et la rouvrir | L'accueil directement, toujours connecté | Tous | ✅ 4 nov. |
| A10 | Profil → Paramètres → Se déconnecter, puis rouvrir l'appli | L'écran de lancement ; pas de reconnexion automatique | Tous | ❌ accès ajouté, nouvel essai requis |
| A11 | Se connecter en créateur sur l'émulateur | Un code demandé, envoyé par e-mail | Créateur | ⬜ |
| A12 | Compte non vérifié : essayer de voter | Un message qui demande de vérifier son e-mail | Non vérifié | ⬜ |

## B. Accueil et fil sans fin

| # | Ce que tu fais | Ce que tu dois voir | Compte | État |
|---|---|---|---|---|
| B1 | Ouvrir l'accueil | Bandeau Heure du Verdict, stories, duels et publications | Tous | ✅ 4 nov. |
| B2 | Faire défiler jusqu'en bas | Les publications suivantes arrivent seules, sans doublon ni saut (au moins 25) | Tous | ⬜ |
| B3 | Arriver au vrai bout du fil | Un message de fin (« Tu as tout vu ») | Tous | ❌ aucun message |
| B4 | Fil sans aucun contenu | Un message qui explique, pas un écran vide | Tous | ❌ écran vide |
| B5 | Tirer le fil vers le bas | Le fil recommence depuis le plus récent | Tous | ⬜ |
| B6 | Couper le Wi-Fi de l'émulateur, puis défiler | « Impossible de charger la suite » et « Réessayer », qui marche une fois le Wi-Fi revenu | Tous | ⬜ |
| B7 | Duel sponsorisé dans le fil | « Sponsorisé » et le nom de la marque | Tous | ⏸ aucune campagne active |
| B8 | Onglets « Tendances » et « Suivis » | — | — | ⏸ pas encore construits |
| B9 | Loupe → recherche | — | — | ⏸ résultats écrits en dur |
| B10 | Cloche | Les notifications (parcours J) | Tous | ⬜ |

## C. Duels et vote

| # | Ce que tu fais | Ce que tu dois voir | Compte | État |
|---|---|---|---|---|
| C1 | Onglet Duels | Les deux duels du jour | Spectateur | ⬜ |
| C2 | Toucher la photo d'un candidat | La photo en grand, zoom possible ; aucun vote | Spectateur | ✅ 4 nov. |
| C3 | Toucher la vidéo d'un candidat (duel « pas de danse ») | La vidéo en grand, avec le son ; aucun vote | Spectateur | ⬜ |
| C4 | Sur l'écran du duel, la vidéo du candidat | Elle se lit sur place, une seule à la fois | Spectateur | ⬜ |
| C5 | « Choisir » un candidat | « Choisi », bouton « Voter pour [nom] » à sa couleur ; aucun vote | Spectateur | ✅ 4 nov. |
| C6 | « Voter pour [nom] » | Reçu (heure, numéro), tendance, « Tu as voté », compteur +1 | Spectateur | ✅ 4 nov. |
| C7 | Revenir sur un duel déjà voté | « Tu as voté », plus de bouton | Spectateur | ⬜ |
| C8 | Autre compte, même émulateur, même duel | Vote refusé avec un message clair | Google | ⬜ |
| C9 | Glisser vers le haut sur l'écran d'un duel | Le duel suivant | Spectateur | ⬜ |
| C10 | « Qui va gagner ? » (pronostic) | Pronostic enregistré ; impossible après avoir voté | Nouveau | ⬜ |
| C11 | Créateur Orion sur son propre duel | Ni vote ni pronostic possibles | Créateur | ⬜ |
| C12 | Après 20 h 55 | Vote fermé, message clair | Tous | ⬜ |
| C13 | Menu ⋮ → Signaler le duel | — | — | ⏸ rien n'est envoyé |

## D. Publier

| # | Ce que tu fais | Ce que tu dois voir | Compte | État |
|---|---|---|---|---|
| D1 | « + » → publication avec du texte seul | « En attente de validation » | Spectateur | ⬜ |
| D2 | Publication avec 1 photo de l'album Arene-essai | Envoi, puis « En attente de validation » | Spectateur | ⬜ |
| D3 | Publication avec plusieurs photos | Toutes envoyées, dans l'ordre | Spectateur | ⬜ |
| D4 | Publication avec la vidéo `defi-flash` | Envoi, traitement, puis attente de validation | Spectateur | ⬜ |
| D5 | Publication avec la vidéo `longue-75s` | Acceptée, ou refus clair si elle est trop longue | Spectateur | ⬜ |
| D6 | Publication avec la photo `tres-lourde` (17 Mo) | Envoi réussi ou message clair | Spectateur | ⬜ |
| D7 | Story avec une photo, puis une avec une vidéo | En attente, puis dans la bande des stories après validation | Spectateur | ⬜ |
| D8 | Régie → Publications → « Publier » | La publication apparaît dans le fil et sur ton profil | Régie | ⬜ |
| D9 | Régie → « Refuser » avec un motif | L'auteur reçoit le motif | Régie | ⬜ |
| D10 | Publication « Abonnés seulement » | Invisible pour un compte qui ne te suit pas | 2 comptes | ⬜ |
| D11 | Photo de profil et de couverture | — | — | ⏸ B-020 à faire |

## E. Réagir aux publications

| # | Ce que tu fais | Ce que tu dois voir | Compte | État |
|---|---|---|---|---|
| E1 | Regarder une publication dans le fil | Le nom et la photo de l'auteur, le texte, les médias | Tous | ❌ pas de nom d'auteur |
| E2 | J'aime, puis ne plus aimer | Compteur juste, gardé après avoir rouvert l'appli | Spectateur | ⬜ |
| E3 | Commenter | Commentaire en attente, visible après validation dans la régie | Spectateur | ⬜ |
| E4 | Enregistrer, puis Profil → Mes enregistrements | La publication y est | Spectateur | ⬜ |
| E5 | Partager | La feuille de partage d'Android avec un lien | Spectateur | ⬜ |
| E6 | Ouvrir une publication en grand | Médias, commentaires, actions | Spectateur | ⬜ |
| E7 | Ouvrir une story, passer à la suivante, fermer | Progression, vidéo lue, fermeture propre | Spectateur | ⬜ |
| E8 | Signaler une publication | — | — | ⏸ R-004 à faire |

## F. Verdict (le soir, à partir de 21 h)

| # | Ce que tu fais | Ce que tu dois voir | Compte | État |
|---|---|---|---|---|
| F1 | 21 h : « Voir les détails » de l'Heure du Verdict | Les duels du jour, avec le gagnant de chacun | Spectateur | ⬜ |
| F2 | Ouvrir la cérémonie d'un duel | Noms, photos et camps des deux candidats, suspense, puis le « boum » | Spectateur | ❌ « Camp A / Camp B » sans noms ni photos |
| F3 | Garder le doigt sur son favori pendant le suspense | Lumière sous le doigt, vibration | Spectateur | ⬜ |
| F4 | « Continuer » | La voix décisive si tu as voté pour le gagnant, sinon l'Heure du Verdict | Spectateur | ❌ toujours l'Heure du Verdict |
| F5 | Flair affiché | Ton flair réel | Spectateur | ⬜ |
| F6 | Même seconde sur deux écrans | — | — | ⏸ F-040 à faire |

## G. Défis

| # | Ce que tu fais | Ce que tu dois voir | Compte | État |
|---|---|---|---|---|
| G1 | Onglet Défis | Défi flash, quêtes du jour, série, rendez-vous du dimanche, camp de la semaine | Spectateur | ⬜ |
| G2 | « Relever le défi » avec la vidéo `defi-flash` | Participation envoyée | Spectateur | ⬜ |
| G3 | Voter, pronostiquer, partager, puis revenir sur Défis | Les quêtes avancent | Spectateur | ⬜ |
| G4 | Série et gel de série | Les jours justes | Spectateur | ⬜ |
| G5 | « Choisis ton camp » | Camp rejoint, compteur +1, plus de changement possible | Spectateur | ⬜ |

## H. Profils

| # | Ce que tu fais | Ce que tu dois voir | Compte | État |
|---|---|---|---|---|
| H1 | Onglet Profil | Pseudo, flair, badges, coupes, tes vraies publications | Tous | ⬜ |
| H2 | Chaque onglet du profil | Le vrai contenu de chaque onglet | Tous | ⬜ |
| H3 | Toucher le nom d'Orion ou de Nova | Son profil créateur, avec ses publications et duels | Spectateur | ⬜ |
| H4 | S'abonner, puis se désabonner | « Abonné », puis « S'abonner » ; compteurs justes | Spectateur | ⬜ |
| H5 | Abonnés et abonnements | Les vraies personnes | Spectateur | ⬜ |
| H6 | « Personnaliser mon camp » (nom, couleur) | Le choix est gardé et se voit dans tes duels | Créateur | ⬜ |
| H7 | Demander la vérification créateur | Demande envoyée, visible dans la régie | Nouveau | ⬜ |
| H8 | « Défier » un créateur | — | — | ⏸ B-029 et F-046 à faire |

## I. Communautés

| # | Ce que tu fais | Ce que tu dois voir | Compte | État |
|---|---|---|---|---|
| I1 | Ouvrir les communautés | Les vraies communautés | Spectateur | ⬜ |
| I2 | Rejoindre, puis quitter | Gardé après avoir rouvert l'appli | Spectateur | ⬜ |

## J. Notifications

| # | Ce que tu fais | Ce que tu dois voir | Compte | État |
|---|---|---|---|---|
| J1 | Cloche | Tes notifications ; filtres Toutes, Duels, Communautés, Système | Tous | ⬜ |
| J2 | Toucher une notification | La bonne page s'ouvre ; la notification passe en lue | Tous | ⬜ |
| J3 | « Tout marquer comme lu » | Plus aucune pastille | Tous | ⬜ |
| J4 | Préférences par catégorie | Gardées après avoir rouvert l'appli | Tous | ⬜ |
| J5 | Autoriser les notifications à la demande d'Android | Aucune erreur affichée | Tous | ⬜ |
| J6 | Faire approuver ta publication dans la régie, appli fermée | Une notification arrive sur l'émulateur et ouvre la bonne page | Spectateur | ⬜ |

## K. Saison

| # | Ce que tu fais | Ce que tu dois voir | Compte | État |
|---|---|---|---|---|
| K1 | Saison : le tableau | La saison en cours | Tous | ⬜ |
| K2 | Classement des tribus | Les tribus et leurs scores | Tous | ⬜ |
| K3 | Générique de fin de saison | Les noms des votants | Tous | ⬜ |

## L. Grand direct

| # | Ce que tu fais | Ce que tu dois voir | Compte | État |
|---|---|---|---|---|
| L1 à L6 | Rejoindre, créateurs, vote de manche, tambour, cadeaux, cérémonie | — | — | ⏸ flux vidéo pas branché, F-045 à faire |

## M. Portefeuille et boutique

| # | Ce que tu fais | Ce que tu dois voir | Compte | État |
|---|---|---|---|---|
| M1 à M4 | Solde, recharge, achats, historique | — | — | ⏸ simulation, paiements à brancher |

## N. Paramètres, sécurité, aide

| # | Ce que tu fais | Ce que tu dois voir | Compte | État |
|---|---|---|---|---|
| N1 | Paramètres : couper les cris des cadeaux | Gardé après avoir rouvert l'appli | Tous | ⬜ |
| N2 | Compte et sécurité : changer e-mail, téléphone, mot de passe | — | — | ⏸ écrans pas branchés |
| N3 | Aide : lire les rubriques | Lisibles, sans erreur | Tous | ⬜ |
| N4 | Aide : signaler, contacter | — | — | ⏸ rien n'est envoyé |

## O. Studio caméra

| # | Ce que tu fais | Ce que tu dois voir | Compte | État |
|---|---|---|---|---|
| O1 | Ouvrir le studio (webcam du PC) | L'image de la caméra, le coach lumière et cadrage | Créateur | ⬜ |
| O2 | Détourage et scène virtuelle | La personne détourée, le liseré du camp | Créateur, vrai téléphone | ⬜ |

## P. Régie

| # | Ce que tu fais | Ce que tu dois voir | Compte | État |
|---|---|---|---|---|
| P1 | Médias à approuver → Approuver | Le média disparaît de la file et devient utilisable | Régie | ⬜ |
| P2 | Duels → composer et publier un duel | Il apparaît dans l'application à son heure d'ouverture | Régie | ⬜ |
| P3 | Publications → Publier, Refuser | Voir D8 et D9 | Régie | ⬜ |
| P4 | Campagnes : activer un duel sponsorisé | Il apparaît dans le fil avec « Sponsorisé » | Régie | ⬜ |

---

## Défauts ouverts

| Ligne | Défaut | Fiche |
|---|---|---|
| A7 | Erreur du module Facebook au démarrage | à écrire |
| A10 | Paramètres non accessibles depuis le profil ; raccourci ajouté, à vérifier sur l'émulateur | nouvel essai |
| B3, B4 | Aucun message en bout de fil ni pour un fil vide | à écrire |
| E1 | Une publication du fil n'affiche pas son auteur | à écrire |
| F2 | Cérémonie sans noms ni photos (« Camp A / Camp B ») | à écrire |
| F4 | « Continuer » ne mène jamais à la voix décisive | à écrire |
| B8 | Texte permanent « Tendances et Suivis ne sont pas encore disponibles » | à décider |
