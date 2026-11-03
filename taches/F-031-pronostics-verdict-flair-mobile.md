# F-031 — Brancher pronostics, verdict et flair mobiles

- **Statut :** À relire
- **Fichiers autorisés :**
  - En lecture/écriture : les écrans, modèles, providers et dépôts existants sous `apps/mobile/lib/features/duels/` relatifs aux pronostics, ainsi que ceux sous `apps/mobile/lib/features/verdict/`.
  - En lecture/écriture : services réseau mobiles existants requis sous `apps/mobile/lib/core/network/` (hors fichiers générés) et routes correspondantes dans `apps/mobile/lib/app/router.dart`.
  - En lecture/écriture : tests ciblés des pronostics et du verdict sous `apps/mobile/test/features/duels/` et `apps/mobile/test/features/verdict/`.
  - En lecture seule : `apps/api/src/duels/`, `apps/api/src/verdict/`, `apps/api/src/glory/` et leurs contrats existants.
  - En lecture/écriture : cette fiche, uniquement pour son statut et son compte rendu.
  - Tout autre fichier est hors périmètre ; si le besoin dépasse ces fichiers, arrêter et demander.

## Objectif

Remplacer les confirmations locales de pronostic, verdict officiel et gains de flair par les données et réponses autoritatives du serveur, lorsqu’elles sont disponibles.

## Travail attendu

1. Vérifier les routes existantes et leurs règles d’éligibilité avant de connecter l’interface.
2. Envoyer un pronostic uniquement au serveur ; confirmer l’enregistrement et le flair uniquement sur réponse serveur.
3. Afficher le verdict uniquement depuis la réponse officielle du serveur ; une animation ou un état local ne constitue jamais un résultat.
4. Si une route manque ou n’est pas branchée côté serveur, indiquer l’indisponibilité plutôt que simuler.

## Critères d’acceptation

- Aucun pronostic, verdict, score de flair ou résultat ne peut être créé localement.
- La tendance reste cachée jusqu’au vote personnel et le verdict reste à l’Heure du Verdict.
- Les erreurs, états non éligibles et répétitions sont traités sans faux succès.
- Tests ciblés sur succès, échec et absence de données serveur.

## Garde-fous et vérification

- Aucun argent ou achat dans les pronostics ; le client ne calcule pas le résultat.
- Pas de commande Git en écriture, d’API réelle, de build Android, de `flutter run` ni d’émulateur.
- Tests Flutter avec `--concurrency=1` ; analyser uniquement les fichiers modifiés.

## Compte rendu

- Les pronostics sont envoyés à `POST /duels/:id/pronostics`. L’interface ne confirme qu’après validation de la réponse serveur, reprend le choix déjà enregistré et traite les refus sans faux succès. Les duels fermés selon l’état renvoyé par le serveur ne proposent plus de pronostic.
- Les faux verdicts et gains de flair ont été retirés. Le résultat d’un duel est lu par `GET /verdicts/source/duel/:id` : un paquet scellé ne révèle ni vainqueur ni décompte, et un résultat révélé respecte le vainqueur et les voix fournis par le serveur. Le flair affiché est le total réel de `GET /glory/profile`.
- Limites serveur : aucune route ne liste les verdicts de la journée ; le statut personnel de voix décisive n’est pas fourni ; la route de verdict ne renvoie pas les noms ni les médias des candidats. L’Heure du Verdict et la confirmation individuelle restent donc explicitement indisponibles, et la cérémonie n’invente pas d’identité, de sponsor, de jury ni de gain. À prévoir côté API : liste des verdicts journaliers, métadonnées publiques des candidats et confirmation personnalisée de voix décisive.
- Vérifications : `dart analyze` ciblé sans problème ; 33 tests ciblés réussis avec `flutter test --no-pub --concurrency=1 test/features/duels test/features/verdict`. La commande sans `--no-pub` reste bloquée par l’incompatibilité existante entre `flutter_facebook_auth ^7.3.2` et `flutter_secure_storage ^11.2.0`. Flutter émet également l’avertissement macOS déjà connu de `flutter_facebook_auth`.
- Aucun visuel agrandi spécifique à F-031 n’était joint ; les écrans utilisent les libellés de camp lorsque l’API ne fournit pas d’identité publique. F-032 reste à commencer séparément après relecture de cette fiche.
