# R-001 — Relecture du travail du 30 octobre au 2 novembre

- **Statut :** Résultat de l'étape 2, en attente des décisions du fondateur
- **Faite par :** Claude, le 3 novembre 2026, sur le commit `0f37d6f`
- **Aucun code n'a été modifié.** Les statuts des fiches restent « À relire » : aucune n'est validée par ce document.

## Ce qui a été vérifié, et à quelle profondeur

- **Tests lancés :** API avec PostgreSQL, 166 réussis sur 166.
- **Non relancés :** tests Flutter (18 échecs selon V-001), build Android, essai sur téléphone.
- **Code lu en détail :**
  - B-010 : service, dépôt et Google Play ;
  - B-006 et B-007 : services, et parties sensibles des dépôts ;
  - B-012 : service de modération ;
  - B-004 : service des médias, sans le traitement FFmpeg ni le stockage ;
  - B-011 : cadeaux, gateway et reprise, sans tout le moteur ;
  - F-017 et F-020 : client réseau et déconnexion.
- **Contrôle ciblé seulement :** B-014 (choix du service d'envoi), F-021 (compte rendu).
- **Contrôle rapide, comptes rendus et quelques recherches, sans lecture du code :** A-001 à A-003, B-002, B-003, B-005, B-008, B-009, B-013, F-016, F-018, F-019, F-022 à F-030, F-035. Des défauts peuvent rester dans ces fiches ; l'essai réel de l'étape 8 doit les faire sortir.

## Ce qui est solide

- Portefeuille : journal en ajout seul, verrou par compte, idempotence, crédit seulement après vérification Google Play.
- Verdict : scellé et chiffré, puis effets appliqués en une seule transaction à la révélation.
- Votes : unicité par compte et par appareil garantie par la base, fenêtre contrôlée côté serveur.
- Comptes : un compte suspendu perd l'accès immédiatement ; pas d'envoi simulé d'e-mails en production.
- Réseau mobile : pas de trafic en clair, sauf vers l'émulateur.
- Écrans : l'animation de la cérémonie est toujours présente.

## Priorité 1 : le cœur du produit ne marche pas de bout en bout

| # | Constat | Preuve | Correction |
|---|---|---|---|
| 1 | Le vote en direct est toujours refusé | `battle:watching` n'est jamais émis par le mobile ; `battle.ts:303` | Émettre le signal pendant chaque passage, afficher le refus `MISSED_PERFORMANCE` |
| 2 | La cérémonie n'est pas synchronisée | Aucun écran n'écoute `VERDICT_SEALED` ni `VERDICT_REVEALED` ; seule une lecture REST existe | Écouter le socket, déchiffrer au boum |
| 3 | La cérémonie réelle n'a ni noms ni photos | `GET /verdicts/source/...` ne les renvoie pas (F-031) | Ajouter l'identité figée au verdict |
| 4 | L'Heure du Verdict est indisponible | Aucune route ne liste les verdicts du jour (`api_verdict_repository.dart:12`) | Nouvelle route, puis branchement |
| 5 | La voix décisive personnelle est indisponible | Statut personnel non fourni (F-031) | Ajouter ce statut au verdict |
| 6 | La notification « Verdict révélé » n'ouvre pas le verdict | Elle ouvre `/duel/:id`, alors que le duel sort des listes à l'heure du verdict (`duels.repository.ts:188`) | Ouvrir `/ceremonie/:duelId` |
| 7 | Un seul verdict en erreur peut bloquer tous les suivants | Boucles sans reprise dans `verdict.service.ts:149-164`, même ordre à chaque passage | Isoler chaque verdict, journaliser, continuer |
| 8 | La régie ne permet pas de faire vivre l'application | Pages : batailles et campagnes. Rien pour approuver les médias (modération obligatoire), créer un duel, traiter les signalements ou vérifier un créateur | Ajouter ces quatre parcours ; voir aussi le point de `CLAUDE.md` |
| 9 | Le grand direct n'a pas de découverte | Pas de route publique, bandeau toujours « indisponible » (V-003) | `GET /battles/live`, puis bouton « Rejoindre le direct » |
| 10 | Le portefeuille mobile est factice | `shop_providers.dart:7` : `FakeWalletRepository` (F-033 à faire) | Brancher l'API et Google Play |
| 11 | Le bouton de vote est illisible sur la plupart des couleurs | Blanc sur Citron 1,3:1 (`duel_card.dart:368`, `live_page.dart:1175`) | Texte nuit `#020C18` sur les couleurs de camp |
| 12 | Les saisons sont indisponibles | Pas de route pour trouver la saison active (F-030) | Nouvelle route, puis branchement |

## Priorité 2 : équité et argent

| # | Constat | Preuve | Correction |
|---|---|---|---|
| 12 bis | **Ajouté le 3 novembre :** les votes d'un duel ne sont pas confidentiels | Le paquet chiffré envoyé à tous contient `effects` : tous les votants et chaque pronostic (`verdict.service.ts:217-247`). La clé part à tous au boum. `decisiveVoterIds` est aussi dans le résultat public | Fiche B-016 : deux paquets séparés, rien sur les votants côté clients |
| 12 ter | **Ajouté le 3 novembre :** aucune photo de profil ni de couverture n'existe dans les données | Aucune colonne dans les migrations ; `null::text as owner_avatar_url` dans `posts.repository.ts:554` ; `profilePictureUrl: null` (B-016) | Nouvelle fiche serveur et mobile : envoi, modération, affichage |
| 12 quater | **Ajouté le 3 novembre :** la voix décisive n'existe qu'avec une seule voix d'écart | `calculatePublicVerdict` ; le produit promet « il a manqué 214 voix » et `docs/backend/plan.md` dit « quand l'écart est faible » | Décision du fondateur, puis changer la règle |
| 13 | Un créateur peut voter et pronostiquer sur son propre duel | Aucun contrôle dans `duels.service.ts:223` et `:283`, aucun test ; la règle existe pour les batailles | Refuser, avec test |
| 14 | Le flair peut être faussé | On peut voter, voir la tendance, puis pronostiquer jusqu'à la fermeture | Décision 4 ci-dessous |
| 15 | Le nom de camp n'est contrôlé que sur sa longueur | `profiles.ts:55` : D-013 et l'usurpation ne sont pas couverts | Décision 2 ci-dessous |
| 16 | Remboursement Google non traité | Aucun suivi des achats annulés : acheter, dépenser, se faire rembourser garde les cadeaux | Traiter les achats annulés avant le lancement |
| 17 | Le plafond du jour est contrôlé après le paiement | `wallet.repository.ts:273` : l'utilisateur paie, puis la recharge est refusée | Vérifier le plafond dans le mobile avant l'achat, garder le contrôle serveur |
| 18 | L'accès d'un bloqué n'est pas contrôlé partout | `GET /battles/:id/events` n'a aucun contrôle, alors que `battle:join` en a un | Aligner sur `battle:join` |
| 19 | Le jeton push n'est pas révoqué à la déconnexion | `auth_session_provider.dart:169`, API `auth.service.ts:255` | Révoquer avant d'effacer la session |
| 20 | Deux adversaires peuvent avoir la même couleur | Aucun contrôle à la création du duel | Décision 1 ci-dessous |

## Priorité 3 : tenir la charge et la robustesse

| # | Constat | Preuve | Correction |
|---|---|---|---|
| 21 | Réactions renvoyées une par une à toute la salle | `battles.gateway.ts`, `battle:reaction` | Regrouper toutes les 500 ms (contrat à changer) |
| 22 | Nombre de spectateurs recalculé à chaque entrée, sortie et coup de tambour | `notifyAudienceChange` | Au plus une fois par seconde |
| 23 | Les votes d'un duel passent un par un | `for update` dans `duels.repository.ts:276` | `for share` : les votes ne se bloquent plus, le scellement attend toujours |
| 24 | L'Heure du Verdict sera étalée dans le temps à forte audience | Révélations l'une après l'autre, notifications écrites par votant dans la transaction | Libérer les clés ensemble, notifications hors transaction |
| 25 | Une seule image manquante peut faire échouer une page du fil | `approvedVariants` lève une erreur, `Promise.all` dans `duels.service.ts:162` | Écarter le duel concerné |
| 26 | Le compteur d'échecs de connexion ne survit pas à un redémarrage | Map en mémoire, `auth.service.ts:69` | Le déplacer dans Redis |

## Petits points

- Tous les cadeaux envoyés en direct ont le niveau `STANDARD` (`battles.service.ts:324`) : vérifier que les cadeaux légendaires déclenchent bien leur effet.
- `POST /battles/:id/gifts` crée un cadeau sans paiement : outil de développement réservé à la régie, à retirer en production.
- Un seul produit Google Play est prévu et ne correspond à aucun pack : à relier avant d'ajouter un deuxième pack, sinon le mobile pourrait choisir un pack plus cher que l'achat réel.
- À tester sur un réseau faible : réponse de renouvellement de session perdue, puis réutilisation de l'ancien jeton (risque de déconnexion).
- `CampButton` n'est plus utilisé. L'orange reste la couleur de secours des camps (`duel_card.dart:978`).
- Statuts à remettre au propre : F-036 et F-037 (Facebook `^7.3.2` et stockage `^10.3.4` sont déjà en place), B-004 (encore « En cours »), fiches T-xxx à archiver.
- `INDEX.md` ne dit rien sur l'état réel : se fier au statut en tête de fiche.
- Vidéo : Agora est retenu (B-011). Le banc d'essai émet sur l'émulateur ; la réception et l'application principale restent à faire.
- Non traité par cette relecture : `docs/confidentiel/` est suivi par Git dans un dépôt privé.

## Suivi

- **Constats 2 à 7 et 12 bis :** côté serveur, faits et validés dans B-016 le 3 novembre. Le mobile reste à faire pour les constats 2 à 6.
- **Constats 13, 14 et 18 :** côté serveur, faits et validés dans B-017 le 3 novembre. Le mobile reste à adapter.
- **Décisions 1 à 4 ci-dessous :** acceptées et notées dans D-036 et D-037, à appliquer dans le code.

## Décisions attendues du fondateur

1. **Même couleur dans un duel :** couleur de secours choisie au profil, tirage au sort par le serveur.
2. **Nom de camp :** mots interdits, signalement, une modification par mois, remplacement possible par la régie même dans les archives.
3. **Palette :** retirer Jade et Corail, trop proches du succès et de l'erreur.
4. **Pronostic :** fermé dès qu'on a voté sur ce duel, donc avant de voir la tendance.

## Ordre de correction proposé

1. Serveur, priorités 1 et 2 : verdict, découverte du direct, votes, sécurité.
2. Régie : médias, duels, signalements, vérification des créateurs.
3. Mobile : vote en direct, cérémonie synchronisée, Heure du Verdict, lisibilité, accueil, déconnexion, portefeuille.
4. Charge : réactions, audience, votes, révélation à 21 h.
5. Tests et goldens, puis essai réel sur téléphone.
