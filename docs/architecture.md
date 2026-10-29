# Architecture cible : solide, légère, moderne

> 29 octobre 2026, suite à D-022 (créateur en plein écran), D-023 (réseau social du vote) et D-024 (Flutter partout).
> Référence d'interface : le prototype cliquable de l'application (fil, défis, saisons, direct, cérémonie).

## Quatre principes

1. **Le serveur décide de tout.** Votes, verdicts, flair, séries, paiements : l'application affiche, le serveur tranche et garde la trace.
2. **Une seule application Flutter, légère.** Le spectateur a un téléphone de 3 Go et peu de données : tout ce qui est lourd se calcule ailleurs.
3. **Le calcul lourd n'est jamais chez le spectateur.** La scène virtuelle se fait sur le téléphone du créateur (ou nos serveurs) ; les vidéos sont recompressées par nos serveurs ; le spectateur ne fait que lire.
4. **Tout se rejoue à l'identique.** Événements numérotés, cérémonies déterministes : même heure, même séquence, même verdict sur tous les écrans.

## Vue d'ensemble

```
Téléphones (Flutter)                         Serveur (NestJS, monolithe modulaire)        Services
 Fil · Défis · Saisons · Moi  ── HTTPS ────▶  API : comptes, contenus, défis, votes   ──▶  PostgreSQL (la vérité)
 Grand direct · cérémonie     ◀─ Socket.IO ─  Temps réel : événements, cérémonies     ──▶  Redis (présence, files) quand la charge l'exige
 Lecture des vidéos, photos   ◀─ CDN ───────  Stockage, recompression vidéo et photo  ──▶  Stockage S3 + CDN
 Caméra du créateur           ── vidéo ─────▶ Direct (Agora ou LiveKit, D-004)
 Régie (Next.js)              ── HTTPS ────▶  Commandes, modération
```

## Modules du serveur

| Module | Rôle |
|---|---|
| Comptes | Connexion par SMS, appareils, rôles |
| Profils et tribus | Créateurs, abonnements, tribus qui persistent |
| Contenus | Duels vidéo et photo, défis flash, rendez-vous photo, réponses |
| Votes | Le moteur existant : une voix par compte et par téléphone, fenêtre fixée par le serveur, journal en ajout seul |
| Saisons et batailles | Le moteur de bataille existant, tableaux à élimination |
| Cérémonies | Heure de départ, verdict scellé, Heure du Verdict quotidienne |
| Flair, quêtes, séries | Points, niveaux, gels de série, cartes « J'y étais » |
| Cadeaux et paiements | Journal comptable en ajout seul, vérification des achats (D-009) |
| Modération | Analyse automatique des vidéos et photos avant publication, signalements, décisions de la régie |
| Notifications | Rappels, défis flash, verdicts (Firebase Cloud Messaging) |
| Mesures | Temps de visionnage, votes, retours, plantages, coût vidéo |

## Application Flutter

- **Système de design « nuit de stade »** : jetons de couleur (D-017), composants partagés (carte de duel, bouton ivoire, pastille de camp, carte de verdict), règles de mouvement (durées, courbes) et retours haptiques communs.
- **Fil** : défilement vertical à 60 images/s ; les deux cartes suivantes sont préchargées ; vidéos courtes en 360p ou 540p selon le réseau ; photos compressées avec un aperçu flou instantané pendant le chargement.
- **Direct et cérémonie** : vidéo plein écran par le SDK du fournisseur ; animations (lumière, éclair, confettis, Lion royal) dessinées par Flutter (CustomPainter, shaders, animations Rive). Pas de Unity.
- **État et navigation** : Riverpod, go_router, contrats d'événements générés (`lib/contracts/events.g.dart`).
- **Mode léger** : photos d'abord, vidéos au toucher, préchargement seulement en Wi-Fi ; indicateur de données consommées.
- **Partage** : chaque verdict, carte ou duel se partage au format Statut WhatsApp, avec le lien vers l'application.

## Robustesse

- **Votes** : clé d'idempotence par vote, contraintes d'unicité en base, fenêtre fixée par l'horloge du serveur ; un vote n'est confirmé qu'une fois écrit.
- **Cérémonie sans fuite** : le verdict part chiffré au début de la cérémonie, la clé arrive à la seconde du boum. Personne ne peut lire le résultat en avance, et tous les téléphones le révèlent au même instant.
- **Direct qui ne tombe pas** : reprise d'une bataille à partir du journal après un redémarrage ; si la vidéo d'un créateur coupe, la régie met en pause et la cérémonie reste possible.
- **Pics synchronisés** : la cérémonie et l'Heure du Verdict font arriver tout le monde à la même seconde. Test de charge à 10 000 connexions avant la Saison 1.
- **Suivi** : rapports de plantage (Sentry ou Crashlytics), journaux, alertes sur les erreurs de vote et de paiement.

## Cibles de performance (téléphone de 3 Go)

| Mesure | Cible |
|---|---|
| Taille de l'application installée | Moins de 40 Mo (un APK par architecture) |
| Ouverture jusqu'au fil | Moins de 3 secondes |
| Défilement du fil | 60 images/s ; 30 au minimum sur le téléphone de référence |
| Mémoire | Moins de 300 Mo |
| Données, mode léger | Moins de 5 Mo pour une minute de fil |

## Unity

Mis en pause (D-024). Le code reste dans `apps/arena` : l'intégration dans Flutter fonctionne (sprint 1) et pourra servir plus tard à un mode « arène 3D » pour les téléphones puissants.
