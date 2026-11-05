# Campagne d'essais réels — application Arène

But : vérifier, fonction par fonction, sur l'émulateur et contre le vrai serveur du PC, que l'application et le serveur se parlent correctement. Quand tout ce qui est branché est vert, on ajoute des fonctions.

## Comment on travaille

1. On teste dans l'ordre des parcours (A, B, C…), une ligne à la fois.
2. **Qui :** « Claude » = Claude pilote l'émulateur, prend la capture et vérifie la base de données ; « Fondateur » = ce qui demande ton vrai compte Google ou Facebook, ta boîte mail, ton ressenti, ou un vrai téléphone.
3. Si une ligne échoue, Claude écrit une fiche dans `taches/` (ce qui se passe, ce qui est attendu, où chercher). Copilot corrige. Claude relit, reconstruit l'application, puis on refait la ligne.
4. Une ligne n'est verte qu'après un essai sur l'émulateur **et** une vérification côté serveur (base de données, journal ou régie).

**États :** ⬜ à tester · ✅ fonctionne · ❌ défaut (fiche indiquée) · ⏸ pas encore branché au serveur (on le teste quand sa fiche est faite)

**Médias d'essai :** vidéos et photos générées par Claude, dans la galerie de l'émulateur, album « Arene-essai » (voir la fin de ce document).

---

## A. Compte

| # | Action | Résultat attendu | Côté serveur | Qui | État |
|---|---|---|---|---|---|
| A1 | « Commencer », créer un compte (pseudo, e-mail, mot de passe) | Écran « Vérifier ton e-mail », un code arrive par e-mail | Utilisateur créé, non vérifié | Fondateur (boîte mail) | ⬜ |

| A2 | Saisir le code reçu | Accueil, connecté | `email_verified_at` rempli | Fondateur | ⬜ |

| A3 | Se connecter par e-mail et mot de passe | Accueil | Session créée | Claude | ✅ 3 nov. |

| A4 | Se connecter par numéro de téléphone et mot de passe | Accueil | Session créée | Claude | ⬜ |

| A5 | Mauvais mot de passe | Message clair, pas d'accès | Tentative refusée | Claude | ⬜ |

| A6 | « Continuer avec Google » | Accueil, compte créé ou retrouvé | Identité Google liée | Fondateur | ✅ 3 nov. |

| A7 | « Continuer avec Facebook » | Accueil | Identité Facebook liée | Fondateur | ❌ erreur du module Facebook au démarrage |

| A8 | Mot de passe oublié : demander le code, le saisir, nouveau mot de passe | Connexion possible avec le nouveau | Code utilisé une seule fois | Fondateur (boîte mail) | ⬜ |

| A9 | Fermer et rouvrir l'application | Accueil directement, toujours connecté | — | Claude | ✅ 4 nov. |

| A10 | Paramètres → Se déconnecter | Retour au lancement ; rouvrir l'appli ne reconnecte pas | Session révoquée | Claude | ⬜ |

| A11 | Vérification en deux étapes (si activée) | Code demandé à la connexion | Défi de connexion | Fondateur | ⏸ réglage local (Sécurité) |

## B. Accueil et fil sans fin

| # | Action | Résultat attendu | Côté serveur | Qui | État |
|---|---|---|---|---|---|
| B1 | Ouvrir l'accueil | Bandeau Heure du Verdict, stories, duels et publications du serveur | `GET /feed` | Claude | ✅ 4 nov. |
| B2 | Faire défiler jusqu'en bas (25 contenus d'essai) | Les contenus suivants arrivent seuls, sans doublon ni saut | Pages de 10 avec curseur | Claude | ⬜ |
| B3 | Arriver au vrai bout du fil | Un message de fin (« Tu as tout vu ») | `nextCursor` vide | Claude | ❌ aucun message |

| B4 | Fil vide (aucun duel ouvert, aucune publication) | Un message qui explique, pas un écran vide | — | Claude | ❌ écran vide |

| B5 | Tirer vers le bas | Le fil recommence depuis le plus récent | Nouvelle première page | Claude | ⬜|

| B6 | Un duel sponsorisé dans le fil | « Sponsorisé » et le nom de la marque, au plus 1 sur 6 | Composition du fil | Claude | ⬜ |

| B7 | Couper le réseau puis faire défiler | « Impossible de charger la suite » + « Réessayer » qui marche | — | Claude | ⬜ |

| B8 | Onglets « Tendances » et « Suivis » | — | — | — | ⏸ pas encore construits (le texte permanent est à revoir) |

| B9 | Loupe → recherche | Résultats du serveur | — | — | ⏸ résultats écrits en dur |

| B10 | Cloche → notifications | Voir parcours J | — | Claude | ⬜ |

## C. Duels et vote

| # | Action | Résultat attendu | Côté serveur | Qui | État |
|---|---|---|---|---|---|
| C1 | Onglet Duels | Liste des duels ouverts | `GET /duels` | Claude | ⬜ |

| C2 | « Charger la suite » (plus de 10 duels) | Les suivants s'ajoutent | Curseur | Claude | ⬜ |

| C3 | Toucher la photo d'un candidat | Photo en grand, zoom possible ; aucun vote | Aucune voix | Claude | ✅ 4 nov. |

| C4 | Toucher la vidéo d'un candidat | Vidéo en grand avec le son ; aucun vote | Aucune voix | Claude | ⬜ |

| C5 | « Choisir » un candidat | « Choisi », bouton « Voter pour [nom] » aux couleurs du camp ; aucun vote | Aucune voix | Claude | ✅ 4 nov. |

| C6 | « Voter pour [nom] » | Reçu (heure, numéro), tendance, « Tu as voté », compteur +1 | 1 ligne dans `duel_votes` | Claude | ✅ 4 nov. |

| C7 | Revenir sur un duel déjà voté | Verrouillé, « Tu as voté », pas de second vote | Toujours 1 voix | Claude | ⬜ |

| C8 | Second compte sur le même téléphone | Vote refusé avec un message clair | Contrainte « 1 voix par téléphone » | Claude | ⬜ |

| C9 | Vote après 20 h 55 | Vote fermé, message clair | Refus par l'horloge du serveur | Claude | ⬜ |
| C10 | Glisser vers le haut sur l'écran plein écran | Duel suivant | — | Claude | ⬜ |

| C11 | Pronostic « Qui va gagner ? » | Pronostic enregistré, fermé après son propre vote | `duel_pronostics` | Claude | ⬜ |

| C12 | Menu ⋮ → Signaler le duel | Signalement envoyé | Signalement en base | Claude | ⏸ pas de traitement |

| C13 | Le créateur sur son propre duel | Ni vote ni pronostic | Refus serveur | Claude | ⬜ |

## D. Publier

| # | Action | Résultat attendu | Côté serveur | Qui | État |
|---|---|---|---|---|---|
| D1 | « + » → publication texte seule | « En attente de validation » | `posts` en `pending_moderation` | Claude | ⬜ |

| D2 | Publication avec 1 photo | Téléversement, puis attente de validation | Média traité, puis en attente | Claude | ⬜ |

| D3 | Publication avec plusieurs photos (jusqu'à 10) | Toutes envoyées dans l'ordre | N médias | Claude | ⬜ |

| D4 | Publication avec 1 vidéo | Téléversement, traitement, attente | Variantes 360p/720p créées | Claude | ⬜ |

| D5 | Publier une story (photo puis vidéo) | En attente, puis visible dans la bande des stories | `stories` | Claude | ⬜ |

| D6 | Régie → Publications → « Publier » | La publication apparaît dans le fil et sur le profil | Statut `published` | Claude | ⬜ |

| D7 | Régie → « Refuser » avec motif | L'auteur reçoit le motif | Statut `rejected` + notification | Claude | ⬜ |

| D8 | Visibilité « abonnés » | Invisible pour un non-abonné | Filtre du fil | Claude | ⬜ |

| D9 | Photo de profil et de couverture | Changement visible partout | — | — | ⏸ B-020 à faire |


## E. Réagir aux publications

| # | Action | Résultat attendu | Côté serveur | Qui | État |
|---|---|---|---|---|---|
| E1 | Publication dans le fil | Nom et photo de l'auteur, texte, médias | — | Claude | ❌ pas de nom d'auteur |

| E2 | J'aime / ne plus aimer | Compteur juste, gardé après relancement | Réaction en base | Claude | ⬜ |

| E3 | Commenter | Commentaire en attente, puis visible après validation | `comments` | Claude | ⬜ |

| E4 | Enregistrer → Mes enregistrements | La publication y figure | Favori en base | Claude | ⬜ |
| E5 | Partager | Feuille de partage Android avec le lien | — | Claude | ⬜ |

| E6 | Ouvrir le détail d'une publication | Médias, commentaires, actions | `GET /posts/:id` | Claude | ⬜ |

| E7 | Ouvrir une story, passer à la suivante, fermer | Progression, vidéo lue, fermeture propre | Vue enregistrée | Claude | ⬜ |

| E8 | Signaler une publication | Signalement reçu par la régie | — | — | ⏸ R-004 à faire |

## F. Verdict

| # | Action | Résultat attendu | Côté serveur | Qui | État |
|---|---|---|---|---|---|
| F1 | 21 h : Heure du Verdict | Tous les duels du jour révélés, gagnant de chacun | Verdicts calculés | Claude | ⬜ |

| F2 | Cérémonie d'un duel | Noms, photos et camps des deux candidats, suspense, « boum » | Verdict officiel | Claude | ❌ « Camp A / Camp B » sans noms ni photos |

| F3 | Garder le doigt sur son favori | Lumière sous le doigt, vibration | — | Fondateur (ressenti) | ⬜ |

| F4 | « Continuer » | Voix décisive si on a voté pour le gagnant, sinon Heure du Verdict | — | Claude | ❌ toujours l'Heure du Verdict |

| F5 | Flair affiché | Le flair réel du serveur | `GET` flair | Claude | ⬜ |

| F6 | Même seconde sur deux écrans | Le « boum » au même moment | — | — | ⏸ F-040 à faire |

## G. Défis

| # | Action | Résultat attendu | Côté serveur | Qui | État |
|---|---|---|---|---|---|
| G1 | Onglet Défis | Défi flash, quêtes, série, rendez-vous du dimanche, camp de la semaine | Données du serveur | Claude | ⬜ |

| G2 | « Relever le défi » → envoyer une vidéo | Participation enregistrée | `challenge_submissions` | Claude | ⬜ |

| G3 | Quêtes : voter, pronostiquer, partager | La progression avance | `daily_quest_progress` | Claude | ⬜ |

| G4 | Série et gel de série | Jours justes, gel utilisé en cas d'absence | — | Claude | ⬜ |

| G5 | « Choisis ton camp » | Camp rejoint, compteur +1, pas de changement possible | Appartenance en base | Claude | ⬜ |

## H. Profils

| # | Action | Résultat attendu | Côté serveur | Qui | État |
|---|---|---|---|---|---|
| H1 | Mon profil | Pseudo, flair, badges, coupes, publications réelles | `GET /profiles/me` | Claude | ⬜ |

| H2 | Onglets du profil | Contenus réels de chaque onglet | — | Claude | ⬜ |

| H3 | Profil d'un créateur | Ses publications, duels, saisons | — | Claude | ⬜ |

| H4 | S'abonner / se désabonner | « Abonné », compteurs justes | `follows` | Claude | ⬜ |

| H5 | Liste des abonnés et abonnements | Vraies personnes | — | Claude | ⬜ |

| H6 | Personnaliser mon camp (nom, couleur) | Choix gardé et visible dans les duels | `camp_name`, `camp_color_id` | Claude | ⬜ |

| H7 | Demande de vérification créateur | Demande reçue par la régie | Demande en base | Claude | ⬜ |

| H8 | « Défier » un créateur | — | — | — | ⏸ B-029 et F-046 à faire |

## I. Communautés

| # | Action | Résultat attendu | Côté serveur | Qui | État |
|---|---|---|---|---|---|
| I1 | Ouvrir Communautés | Vraies communautés | — | Claude | ⬜ |

| I2 | Rejoindre / quitter | Gardé après relancement | Appartenance en base | Claude | ⬜ |

## J. Notifications

| # | Action | Résultat attendu | Côté serveur | Qui | État |
|---|---|---|---|---|---|
| J1 | Ouvrir les notifications | Liste réelle, filtres Toutes / Duels / Communautés / Système | `GET /notifications` | Claude | ⬜ |

| J2 | Toucher une notification | Ouvre la bonne page, marquée lue | Lecture en base | Claude | ⬜ |
| J3 | « Tout marquer comme lu » | Plus de pastille | — | Claude | ⬜ |

| J4 | Préférences par catégorie | Gardées | Préférences en base | Claude | ⬜ |

| J5 | Autoriser les notifications | Jeton du téléphone enregistré | `push_tokens` | Claude | ⬜ |

| J6 | Recevoir une notification (verdict, publication validée) | Elle arrive sur l'émulateur et ouvre la bonne page | Envoi Firebase | Claude | ⬜ |

## K. Saison

| # | Action | Résultat attendu | Côté serveur | Qui | État |
|---|---|---|---|---|---|
| K1 | Saison : tableau à élimination | Données réelles de la saison | — | Claude | ⬜ |

| K2 | Classement des tribus | Données réelles | — | Claude | ⬜ |

| K3 | Générique de fin de saison | Noms des votants | — | Claude | ⬜ |


## L. Grand direct

| # | Action | Résultat attendu | Côté serveur | Qui | État |
|---|---|---|---|---|---|
| L1 à L6 | Rejoindre, voir les créateurs, vote de manche, tambour, cadeaux, cérémonie | — | — | — | ⏸ flux vidéo non branché, F-045 à faire |

## M. Portefeuille et boutique

| # | Action | Résultat attendu | Côté serveur | Qui | État |
|---|---|---|---|---|---|
| M1 à M4 | Solde, recharge, achats, historique | — | — | — | ⏸ simulation affichée comme telle (paiements à brancher) |

## N. Paramètres, sécurité, aide

| # | Action | Résultat attendu | Côté serveur | Qui | État |
|---|---|---|---|---|---|
| N1 | Paramètres : cris des cadeaux | Gardé après relancement | Sur le téléphone | Claude | ⬜ |
| N2 | Compte et sécurité : changer e-mail, téléphone, mot de passe | — | — | — | ⏸ écrans locaux |
| N3 | Aide : rubriques | Lisibles | — | Claude | ⬜ |
| N4 | Aide : signaler, contacter | — | — | — | ⏸ rien n'est envoyé |

## O. Studio caméra

| # | Action | Résultat attendu | Côté serveur | Qui | État |
|---|---|---|---|---|---|
| O1 | Ouvrir le studio | Caméra, coach lumière et cadrage | — | Claude (webcam) | ⬜ |

| O2 | Détourage et scène virtuelle | Personne détourée, liseré du camp | — | Fondateur (vrai téléphone) | ⬜ |

## P. Régie (côté équipe)

| # | Action | Résultat attendu | Côté serveur | Qui | État |
|---|---|---|---|---|---|
| P1 | Médias à approuver → approuver | Le média passe à « prêt » | `ready` | Claude | ⬜ |

| P2 | Duels → composer et publier un duel | Il apparaît dans l'application à l'heure d'ouverture | `duels` | Claude | ⬜ |

| P3 | Publications → publier / refuser | Voir D6, D7 | — | Claude | ⬜ |

| P4 | Campagnes sponsorisées | Le duel sponsorisé apparaît dans le fil | — | Claude | ⬜ |

---

## Médias d'essai

Générés par Claude avec ffmpeg, déposés dans la galerie de l'émulateur (album « Arene-essai ») :

- vidéos verticales 720 × 1280 avec son, de 8 à 20 secondes (camp violet, camp lagon, défi flash) ;

- une vidéo longue (75 s) pour vérifier la limite de durée ;

- photos verticales, carrées et horizontales, dont une très lourde (vérifie la compression) ;

- jamais de visage réel ni de contenu d'une vraie personne.

## Défauts ouverts

| Ligne | Défaut | Fiche |
|---|---|---|
| A7 | Erreur du module Facebook au démarrage | à écrire |
| B3, B4 | Pas de message en bout de fil ni pour un fil vide | à écrire |
| E1 | Une publication du fil n'affiche pas son auteur | à écrire |
| F2 | Cérémonie sans noms ni photos (« Camp A / Camp B ») | à écrire |
| F4 | « Continuer » ne mène jamais à la voix décisive | à écrire |
| B8 | Texte permanent « Tendances et Suivis ne sont pas encore disponibles » | à décider |
