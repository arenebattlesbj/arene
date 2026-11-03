# F-032 — Connecter le grand direct mobile au serveur

- **Statut :** À relire
- **Fichiers autorisés :**
  - En lecture/écriture : écrans, modèles, providers et dépôts existants sous `apps/mobile/lib/features/live/`.
  - En lecture/écriture : services réseau/temps réel mobiles existants nécessaires sous `apps/mobile/lib/core/network/` (hors fichiers générés).
  - En lecture/écriture : tests ciblés sous `apps/mobile/test/features/live/`.
  - En lecture seule : contrats API et Socket.IO existants, règles du direct et de l’énergie dans `apps/api/src/battle/`, plus la fiche `B-011-grands-directs.md`.
  - En lecture/écriture : cette fiche, uniquement pour son statut et son compte rendu.
  - Tout autre fichier est hors périmètre ; si le besoin dépasse ces fichiers, arrêter et demander.

## Objectif

Remplacer la simulation locale du grand direct par les événements, votes, énergie et cadeaux confirmés par le serveur, sans brouiller leurs rôles distincts.

## Travail attendu

1. Vérifier le contrat d’événements numérotés et le parcours de resynchronisation avant tout affichage temps réel.
2. Connecter les lectures/émissions supportées par les APIs existantes ; les confirmations de vote/cadeau viennent du serveur.
3. Garder le résultat du vote caché jusqu’au moment de vérité ; l’énergie et les cadeaux ne changent jamais le résultat.
4. Ne pas choisir ni intégrer un fournisseur de vidéo live : cette décision reste ouverte (D-004) et doit être tranchée séparément.
5. Si un contrat serveur est absent ou incompatible, arrêter et demander une fiche API dédiée.

## Critères d’acceptation

- Aucun état de la simulation n’est présenté comme événement réel.
- Les trous de séquence déclenchent une resynchronisation ; les événements officiels ne sont pas fabriqués côté client.
- Tests sur événements ordonnés, trou de séquence, reconnexion et réponses d’erreur.
- Aucun changement des règles de bataille, votes, énergie ou cadeaux.

## Garde-fous et vérification

- Ne jamais exposer qui mène pendant un direct.
- Pas de commande Git en écriture, d’API réelle, de build Android, de `flutter run` ni d’émulateur.
- Tests Flutter avec `--concurrency=1` ; analyser uniquement les fichiers modifiés.

## Compte rendu

Le direct mobile est branché sur les contrats disponibles, sans choisir de fournisseur vidéo.

- Le dépôt Socket.IO s’authentifie avec le jeton mobile, rejoint la bataille et reprend les événements officiels depuis son dernier `seq` à la connexion, à la reconnexion et lorsqu’un trou est détecté. Les événements éphémères restent hors séquence. Les cadeaux historiques rejoués ne déclenchent pas de nouvelle animation.
- Les manches, passages, statut, audience, énergie, réactions, cadeaux et résultats sont alimentés par le serveur. Les votes et réactions attendent l’accusé serveur ; le tambour reste sans confirmation locale car l’API ne renvoie pas d’accusé. Les cadeaux passent par l’API d’inventaire et ne sont affichés comme confirmés qu’à réception de l’événement officiel.
- Les scores restent masqués avant la révélation officielle ; aucun décompte de votes, nom de créateur ou score de démonstration n’est affiché. Les côtés sont libellés « Camp A » et « Camp B » ; une vue explicite indique que la vidéo n’est pas encore connectée.
- Le fournisseur vidéo reste à décider (D-004) : sans lecture vidéo, le mobile n’émet pas `battle:watching`. Le serveur peut donc refuser un vote qui ne satisfait pas sa règle de visionnage. L’API de bataille ne fournit pas non plus les noms et photos des créateurs.

**Vérifications :** `flutter analyze --no-pub` sur les fichiers mobiles modifiés : aucune anomalie. `flutter test --no-pub --concurrency=1 test/features/live/live_event_sequencer_test.dart` : 7 tests réussis, couvrant l’ordre, les doublons, les trous, la reprise après reconnexion, les événements éphémères, les refus serveur et le secret des scores. Flutter signale toujours l’avertissement de configuration macOS de `flutter_facebook_auth`. Aucun serveur réel, build Android ni émulateur n’a été lancé.
