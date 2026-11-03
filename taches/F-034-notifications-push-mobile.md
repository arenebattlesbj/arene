# F-034 — Brancher les notifications push sur l’appareil

- **Statut :** À relire
- **Fichiers autorisés :**
  - En lecture/écriture : parcours et services existants sous `apps/mobile/lib/features/notifications/` et `apps/mobile/lib/core/network/` (hors code généré).
  - En lecture/écriture : configuration Android/iOS déjà présente et nécessaire à l’enregistrement du jeton, uniquement après confirmation qu’elle est dans le périmètre et sans secret.
  - En lecture/écriture : tests ciblés sous `apps/mobile/test/features/notifications/`.
  - En lecture seule : contrats et services API de notification/push ainsi que `B-012-notifications-moderation.md`.
  - En lecture/écriture : cette fiche, uniquement pour son statut et son compte rendu.
  - Tout autre fichier est hors périmètre. Ne pas modifier les manifestes de dépendances ni ajouter de SDK sans accord explicite ; si un SDK est requis, arrêter et demander.

## Objectif

Compléter la boîte de réception déjà connectée par l’enregistrement/révocation sécurisés du jeton appareil et la réception des notifications push, si l’infrastructure existante le permet.

## Travail attendu

1. Vérifier d’abord le fournisseur et les APIs de push déjà disponibles ; ne pas considérer la boîte de réception comme une preuve de réception push.
2. Demander la permission au moment approprié et expliquer le choix à l’utilisateur.
3. Enregistrer et révoquer le jeton via l’API, de manière authentifiée et idempotente si le contrat le prévoit.
4. Ouvrir la destination uniquement à partir d’une notification valide ; préserver les erreurs de destination existantes.
5. Si un SDK, des identifiants ou des secrets non configurés sont nécessaires, documenter le blocage et s’arrêter sans les inventer.

## Critères d’acceptation

- Aucun faux état « notifications activées » si la permission, le jeton ou l’enregistrement serveur échoue.
- Tests sur permission refusée, jeton absent/renouvelé, erreur serveur et ouverture d’une destination.
- Aucun secret, jeton de production ou identifiant privé ajouté au dépôt.
- Pas de dépendance nouvelle sans accord explicite distinct.

## Garde-fous et vérification

- Ne pas toucher aux préférences et à la boîte déjà branchées sauf nécessité directement liée.
- Pas de commande Git en écriture, d’API réelle, de build Android, de `flutter run` ni d’émulateur.
- Tests Flutter avec `--concurrency=1` ; analyser uniquement les fichiers modifiés.

## Compte rendu

- Correction Android du parcours d'enregistrement : l'application appelle désormais Firebase `register()` puis récupère le jeton FCM avec `getToken()`, au lieu de seulement attendre un événement d'enregistrement qui pouvait rester suspendu lorsque l'appareil n'émettait pas encore l'événement.
- Ajout explicite dans le manifeste Android des options `firebase_messaging_auto_init_enabled=true` et `firebase_auto_init_enabled=true`, car l'erreur indiquait que Firebase Messaging était désactivé au démarrage Android.
- Activation runtime de Firebase Messaging avant la vérification de permission et avant l'enregistrement du jeton. L'APK installé contient bien les valeurs manifestes à `true`, mais le gateway force aussi l'activation pour éviter toute persistance d'état antérieur.
- Cette activation runtime doit être présente dans l'APK installé lors du nouvel essai. Les anciens messages visibles peuvent provenir de la session lancée avant cette modification.
- Le `google-services.json` local contient bien le package Android `com.arene.arene_mobile` et son projet Firebase.
- Vérification automatisée : 18 tests de notifications réussis. Analyse ciblée du gateway sans problème.
- Validation téléphone à refaire après relance d'une version contenant cette correction.


- Firebase Messaging est intégré sur Android, avec initialisation avant `runApp`, plugin Google Services et permission de notifications. Le fichier Firebase fourni localement a été contrôlé pour le package `com.arene.arene_mobile` ; ses valeurs n’ont pas été copiées ni ajoutées au compte rendu.
- L’utilisateur autorise l’ajout des dépendances Firebase et la mise à niveau compatible de `flutter_secure_storage` vers `^10.3.4`. Le choix explicite est enregistré dans `pubspec.yaml` et `pubspec.lock`.
- La page Notifications explique l’activation et demande la permission seulement après l’action explicite. Après accord, l’identifiant d’installation Firebase est enregistré via l’API authentifiée ; son renouvellement est propagé. La révocation appelle l’API et le choix de désactivation est mémorisé par utilisateur pour empêcher une réactivation silencieuse au prochain lancement.
- Les messages ouverts ne naviguent que vers une destination connue et valide. En premier plan, la boîte est invalidée pour se recharger sans notification intrusive.
- La résolution Facebook Auth a rendu indisponible `AccessToken.token` ; avec l’accord de l’utilisateur, l’accès est adapté à `tokenString` dans `identity_sign_in_gateway.dart`.
- Vérifications : `flutter analyze` ciblé sans problème ; `flutter test --concurrency=1 test/features/notifications` : 25 tests réussis, dont le golden.
- Pas de build Android, d’émulateur ni d’appel API réelle, conformément aux garde-fous. La validation sur téléphone reste à faire par le fondateur. Aucun projet iOS n’est présent : l’intégration livrée est Android uniquement.
- Point à confirmer en relecture : la révocation est disponible dans les préférences de notifications ; elle n’est pas automatiquement appelée lors d’une déconnexion, car le parcours d’authentification est hors du périmètre autorisé de cette fiche.
