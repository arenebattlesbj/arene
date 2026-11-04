# Qui fait quoi

**Méthode depuis le 4 novembre 2026 :** on avance par lots de 5 fonctionnalités, maquettes à la lettre : [docs/plan-par-lots.md](../docs/plan-par-lots.md). La campagne d'essais [E-001](E-001-campagne-essais-guidee.md) est en pause.

## Ordre de travail jusqu'au pilote (validé par le fondateur le 3 novembre 2026)

**Règle :** jusqu'au pilote, la liste est figée. Toute nouvelle idée remplace une étape ou va dans la vague 4. Une fiche à la fois pour Copilot ; Claude écrit la suivante pendant la relecture et teste lui-même chaque écran (régie dans un nouvel onglet de Chrome, application sur l'émulateur) avant de dire « à essayer ». Chaque fiche avec un écran a sa partie « Essai du fondateur ». Un essai de 15 minutes sur le téléphone du fondateur chaque vendredi, dès la version en ligne. Détail des constats : [R-001](R-001-relecture-complete.md).

| Vague | Ordre | Fiche | Contenu | État |
|---|---|---|---|---|
| 0. Clés et services (cette semaine) | 1 | I-002 | Clés réelles : stockage local, chiffrement des notifications, Firebase (fait par Claude) ; Google et clé d'envoi des notifications (le fondateur, guidé) | En cours |
| | 2 | I-001 | Essais sans frais : tout tourne sur le PC du fondateur, essais sur son téléphone en USB ; pour quelques amis, un tunnel HTTPS gratuit pendant les séances. Serveur payant plus tard, avec des crédits gratuits pour start-up ou des fonds (décision du 3 novembre) | En cours |
| 1. Le noyau qui marche | 3 | [B-018](B-018-decouverte-du-grand-direct.md) | Savoir si un grand direct est en cours | Validée |
|  | 4 | [B-019](B-019-voter-des-l-inscription.md) | Voter dès que son compte est vérifié (D-038) | Validée |
|  | 5 | [R-002](R-002-connexion-regie.md) | Régie : connexion sécurisée avec un vrai compte | Validée, essai du fondateur à finir |
|  | 6 | [R-003](R-003-regie-medias-et-duels.md) | Régie : approuver les vidéos et photos, créer et voir les duels programmés | Validée, essai du fondateur à faire |
| | 6 bis | [R-005](R-005-habiller-la-regie.md) | Habiller la régie : Tailwind et charte d'Arène (exception au gel demandée par le fondateur, environ une demi-journée) | Validée |
|  | 7 | B-029 | « Défier » côté serveur (D-039) : défier, accepter ou refuser, et dans la régie, programmer un duel proposé | À écrire |
|  | 8 | F-046 | « Défier » dans l'application : lancer un défi, le recevoir, accepter avec sa vidéo | À écrire |
|  | 9 | R-004 | Régie : signalements, vérification des créateurs, validation des campagnes | À écrire |
|  | 10 | B-020 | Photo de profil et de couverture (serveur) | À écrire |
|  | 11 | B-028 | Inscription jamais bloquée : renvoyer le code, reprendre une inscription non vérifiée | À écrire |
|  | 12 | F-039 | Équité à l'écran : texte nuit sur les couleurs, « Voter pour » le camp, pas de vote sur son propre duel, pronostic fermé après le vote, refus affichés, photos ; « Continuer avec Google » en premier | À écrire |
|  | 13 | F-040 | Cérémonie à la même seconde sur tous les écrans et Heure du Verdict | À écrire |
|  | 14 | F-041 | Déconnexion propre : notifications coupées | À écrire |
| 2. Attirer | 15 | B-021 | Liens de partage et lien du créateur (qui a amené qui) | À écrire |
|  | 16 | F-042 | Partage WhatsApp : image du duel et du résultat, lien du créateur | À écrire |
|  | 17 | F-044 | Application légère : moins de 40 Mo, vidéo économe | À écrire |
| 3. Prêt pour le pilote | 18 | V-004 | Tests au vert : les 18 échecs Flutter, puis les goldens écran par écran ; fusion dans `main` | À écrire |
|  | 19 | J-001 | Politique de confidentialité et conditions d'utilisation (brouillons de Claude, validés par le fondateur) | À écrire |
|  | 20 | V-005 | Essai complet sur un vrai téléphone, puis pilote fermé de 100 personnes | Après I-001 |
| 4. Après le pilote, avant l'ouverture (janvier-février) | 21 | B-022 et F-043 | Bilan de confiance après chaque verdict, vérification de son reçu | Déplacé après le pilote (échange du 3 novembre) |
|  | 22 | B-030 | Tri automatique des photos et vidéos avant l'humain | À écrire ; service et budget à choisir |
|  | 23 | F-045 | Grand direct mobile : présence pendant les passages pour voter, « Rejoindre le direct », « direct terminé » | À écrire |
|  | 24 | B-023 | Un direct qui tient la foule : réactions groupées, audience une fois par seconde | À écrire |
|  | 25 | B-024 | Argent sûr : achats Google annulés, packs reliés aux produits, outil de cadeau gratuit retiré, cadeaux légendaires | À écrire |
|  | 26 | [F-033](F-033-portefeuille-paiements-mobile.md) | Portefeuille réel, plafond vérifié avant l'achat | À reprendre |
|  | 27 | B-025 | Identité de camp (D-036) : six couleurs, couleur de secours, nom de camp contrôlé | À écrire |
|  | 28 | B-026 | Google Play Integrity avant la sortie sur Google Play (D-038) | À écrire |
|  | 29 | B-027 | Robustesse à forte audience : fil, connexions, votes en parallèle, révélation groupée à 21 h | À écrire |
|  | 30 | I-003 | Connexion Facebook (clés Meta), Cloudflare R2 en production, Google Play | À écrire |

## Backend (en cours) : plan dans docs/backend/plan.md (D-034)

| Ordre | Fiche | Contenu | Outil |
|---|---|---|---|
| 1 | [B-001](B-001-comptes.md) | Comptes : inscription par e-mail vérifié, Google, Facebook, sessions, appareils, rôles ; directs branchés sur les vrais comptes | Copilot |
| 2 | [B-001b](B-001b-jury-facultatif.md) | Moteur des directs à jour avec D-025 : le public décide seul, jury facultatif pour un événement spécial | Copilot |
| 3 | [B-001c](B-001c-securite-du-compte.md) | Sécurité du compte : e-mail, mot de passe, comptes liés, appareils, vérification en deux étapes, bouclier créateur, suppression | Copilot |

## Code Flutter (front fini le 30 octobre) : Copilot code, Claude relit, le fondateur valide

| Ordre | Fiche | Contenu | Outil |
|---|---|---|---|
| 1 | [F-001](F-001-socle-flutter.md) | Socle : architecture, design néon, composants, navigation à 5 onglets | Copilot |
| 2 | [F-003](F-003-images-et-lueurs.md) | Brancher les images (coupes, cadeaux, badges, icônes, fonds) et leurs lueurs | Copilot |
| 3 | [F-002](F-002-connexion.md) | Lancement, connexion, inscription (écran témoin, planche 1) | Copilot |
| 4 | [F-004](F-004-fil-et-vote.md) | Le fil des duels et le vote : accueil, carte duel, voix enregistrée, tendance, pronostic | Copilot |
| 5 | [F-005](F-005-verdict-et-ceremonie.md) | L'Heure du Verdict, la cérémonie (ombre, lumière, boum) et la voix décisive | Copilot |
| 6 | [F-006](F-006-defis.md) | L'onglet Défis : défi flash, quêtes, série, rendez-vous du dimanche, choisis ton camp | Copilot |
| 7 | [F-007](F-007-profil.md) | Le profil : vitrine des coupes, badges, badge gagné, mes votes, profil d'un créateur | Copilot |
| 8 | [F-008](F-008-grand-direct.md) | Le grand direct : créateur plein écran, jauges d'énergie, tambour, cadeaux, vote caché | Copilot |
| 9 | [F-009](F-009-saisons-et-classement.md) | Saison (tableau, tribus), classement, générique de fin de saison, nombres en français | Copilot |
| 10 | [F-010](F-010-boutique-et-portefeuille.md) | Boutique de cadeaux et portefeuille : catalogue unique, plafond du jour, reçus | Copilot |
| 11 | [F-011](F-011-passe-de-fidelite.md) | Passe de fidélité visuelle sur les écrans déjà faits, par lots, image jointe | Copilot |
| 12 | [F-012](F-012-fil-sans-fin.md) | Le fil sans fin : paquets, tirer pour actualiser, « Nouveaux duels », mélange et cartes sponsorisées | Copilot |
| 13 | [F-013](F-013-publications-et-profils.md) | Publications libres (carte, détail, commentaires, publier) et profils avec photo de couverture | Copilot |
| 14 | [F-014](F-014-communautes-et-reglages.md) | Communautés, abonnés, notifications, recherche, paramètres, centre d'aide, signalement | Copilot |
| 15 | [F-015](F-015-boutons-google-facebook.md) | Vrais logos Google et Facebook, boutons identiques et alignés | Copilot |

## Depuis le 30 octobre : travail de Copilot, relecture de Claude en cours

Le statut à jour reste en tête de chaque fiche. Une fiche n'est validée que si son statut le dit.

### Audits

| Fiche | Contenu |
|---|---|
| [A-001](A-001-audit-api-frontend.md) | Audit des branchements API et des actions frontend |
| [A-002](A-002-audit-branchement-mobile.md) | Audit du branchement mobile et préparation d’une démo |
| [A-003](A-003-audit-complet-projet.md) | Audit complet de l’état du projet |

### Backend

| Fiche | Contenu |
|---|---|
| [B-002](B-002-contrat-api.md) | Contrat d’API : OpenAPI et client Dart |
| [B-003](B-003-profils-tribus-abonnements.md) | Profils, tribus, abonnements et limite de fréquence |
| [B-004](B-004-medias.md) | Médias, envoi direct et traitement |
| [B-005](B-005-publications-stories.md) | Publications, interactions et stories |
| [B-006](B-006-duels-et-fil.md) | Duels du quotidien, votes, pronostics et fil « Pour toi » |
| [B-007](B-007-verdict.md) | Verdict officiel, sceau et Heure du Verdict |
| [B-008](B-008-gloire-flair.md) | Flair, badges, coupes, titres, séries et Jury du Peuple |
| [B-009](B-009-defis-saisons.md) | Défis, quêtes, camps et saisons |
| [B-010](B-010-portefeuille.md) | Portefeuille, paiements et cadeaux |
| [B-011](B-011-grands-directs.md) | Grands directs branchés |
| [B-012](B-012-notifications-moderation.md) | Notifications, modération et protection des membres |
| [B-013](B-013-lecture-invitee-duels-fil.md) | Lecture invitée du fil et des duels |
| [B-014](B-014-envoi-emails-brevo.md) | Envoi des e-mails d’authentification avec Brevo |
| [B-015](B-015-reactions-et-audience-live.md) | Réactions et audience du grand direct |
| [B-016](B-016-verdict-confidentiel-et-complet.md) | Verdict confidentiel, robuste et complet |
| [B-017](B-017-equite-des-votes.md) | Équité des votes et des pronostics |
| [B-018](B-018-decouverte-du-grand-direct.md) | Découvrir le grand direct en cours |

### Branchement mobile

| Fiche | Contenu |
|---|---|
| [F-016](F-016-notifications-connectees.md) | Brancher les notifications Flutter sur l’API |
| [F-017](F-017-connexion-api-mobile.md) | Connexion mobile à l’API et gestion de session |
| [F-018](F-018-cris-des-cadeaux.md) | Les cris des cadeaux pendant le direct |
| [F-019](F-019-duels-fil-api-mobile.md) | Brancher le fil et le vote des duels à l’API |
| [F-020](F-020-deconnexion-mobile.md) | Déconnexion réelle dans l’application mobile |
| [F-021](F-021-recuperation-mot-de-passe-mobile.md) | Récupération du mot de passe sur mobile |
| [F-022](F-022-retours-honnetes-mobile.md) | Retours honnêtes des actions mobiles non branchées |
| [F-023](F-023-fiabiliser-fil-duels-mobile.md) | Fiabiliser le fil et la liste des Duels sur mobile |
| [F-024](F-024-assainir-interactions-accueil.md) | Assainir les interactions du fil d’accueil |
| [F-025](F-025-medias-publications-fil-mobile.md) | Afficher les médias des publications du fil |
| [F-026](F-026-lecture-video-duels-mobile.md) | Lire les vidéos des candidats dans les Duels |
| [F-027](F-027-lecture-video-publications-fil-mobile.md) | Lire les vidéos des publications dans le fil |
| [F-028](F-028-finir-fil-mobile.md) | Terminer les parcours du fil mobile |
| [F-029](F-029-publications-stories-mobile.md) | Brancher publications, stories et interactions mobiles |
| [F-030](F-030-domaines-sociaux-mobile.md) | Brancher les domaines sociaux mobiles |
| [F-031](F-031-pronostics-verdict-flair-mobile.md) | Brancher pronostics, verdict et flair mobiles |
| [F-032](F-032-direct-mobile-serveur.md) | Connecter le grand direct mobile au serveur |
| [F-033](F-033-portefeuille-paiements-mobile.md) | Relier portefeuille et paiements mobiles |
| [F-034](F-034-notifications-push-mobile.md) | Brancher les notifications push sur l’appareil |
| [F-035](F-035-profil-public-des-publications-stories.md) | Afficher le profil public des publications et stories |
| [F-036](F-036-mise-a-jour-facebook-auth.md) | Mettre à jour le plugin Facebook Flutter |
| [F-037](F-037-compatibilite-stockage-securise-facebook.md) | Vérifier la compatibilité du stockage sécurisé avec Facebook Auth |
| [F-038](F-038-identite-camp-personnalisee.md) | Identité de camp personnalisée |

### Vérification

| Fiche | Contenu |
|---|---|
| [R-001](R-001-relecture-complete.md) | Relecture complète par Claude : constats et ordre de correction |
| [V-001](V-001-verification-technique.md) | Vérification technique de l’état actuel |
| [V-002](V-002-diagnostic-echecs-flutter.md) | Diagnostic détaillé des échecs Flutter |
| [V-003](V-003-parcours-direct-accueil.md) | Parcours du direct depuis l’accueil |

## Ancienne maquette HTML

> **Arrêté le 29 octobre 2026.** Les maquettes sont désormais faites par le fondateur avec GPT ([docs/maquette/prompt-gpt.md](../docs/maquette/prompt-gpt.md)). Les fiches ci-dessous (maquette HTML) ne sont plus à faire. Les prochaines fiches porteront sur le code Flutter, d'après les maquettes validées.

| Ordre | Fiche | Écran | Outil |
|---|---|---|---|
| — | T-000 | Socle commun (palette, cadre, navigation, emblèmes) | Claude, fait |
| Copilot 1 | [T-001](T-001-fil-des-duels.md) | Fil des duels (accueil) | Copilot |
| Copilot 2 | [T-003](T-003-grand-direct.md) | Grand direct | Copilot |
| Copilot 3 | [T-004](T-004-profil.md) | Profil, emblème et vitrine des coupes | Copilot |
| Cursor 1 | [T-007](T-007-connexion.md) | Connexion et premier lancement | Cursor |
| Cursor 2 | [T-002](T-002-defis.md) | Défis | Cursor |
| Cursor 3 | [T-006](T-006-publier.md) | Publier un duel | Cursor |
| Cursor 4 | [T-009](T-009-boutique.md) | Boutique de cadeaux et portefeuille | Cursor |
| OpenCode 1 | [T-005](T-005-saisons.md) | Saisons et classement des tribus | OpenCode |
| OpenCode 2 | [T-008](T-008-notifications.md) | Notifications | OpenCode |
| OpenCode 3 | [T-010](T-010-reglages.md) | Réglages et sécurité | OpenCode |
| OpenCode 4 | [T-011](T-011-regie.md) | Régie (ordinateur) | OpenCode |
| Claude | [T-012](T-012-ceremonie.md) | Cérémonie du verdict et Heure du Verdict | Claude |

Les statuts à jour sont en tête de chaque fiche.
