# F-017 — Connexion mobile à l’API et gestion de session

- **Statut :** À relire
- **Outil :** Copilot
- **Dépendances :** B-001 et B-001c ; F-002 ; client Dart OpenAPI généré.
- **Fichiers autorisés :**
  - `apps/mobile/lib/features/auth/` : connecter les écrans et ajouter les couches données/session et écrans de vérification nécessaires ;
  - `apps/mobile/lib/core/network/` : modifier `arene_network_client.dart`, `token_store.dart`, `api_failure.dart` si nécessaire et ajouter les composants partagés de session/appareil ; ne jamais modifier `generated/` manuellement ;
  - `apps/mobile/lib/app/app.dart`, `apps/mobile/lib/app/router.dart` et `apps/mobile/lib/main.dart` : câbler le réseau, restaurer la session et appliquer les règles de navigation ;
  - `apps/mobile/pubspec.yaml` et `apps/mobile/pubspec.lock` : ajouter uniquement les dépendances nécessaires aux fournisseurs sociaux explicitement autorisées par le fondateur ;
  - configuration native Android nécessaire aux fournisseurs et au développement local : `apps/mobile/android/app/build.gradle.kts`, `apps/mobile/android/app/src/main/AndroidManifest.xml` et `apps/mobile/android/app/src/main/res/xml/network_security_config.xml` seulement ;
  - `apps/mobile/test/` : tests unitaires, réseau simulé, widgets et routes liés à cette fiche ;
  - `apps/mobile/test/goldens/` : goldens 390 × 844 des nouveaux écrans ; ceux des écrans d’authentification existants seulement si leur rendu change ;
  - aucun autre fichier sans accord préalable, en particulier API, contrats, données réelles ou secrets.
- **À lire avant exécution :** `AGENTS.md` ; D-028 et D-034 dans `docs/decisions.md` ; `F-002-connexion.md`, `B-001-comptes.md` et `B-001c-securite-du-compte.md` ; `apps/mobile/lib/core/network/` ; `apps/mobile/lib/features/auth/` ; routes et modèles auth générés ; configuration native existante.

## Objectif

Remplacer les parcours de connexion simulés par une session mobile réelle utilisant les routes API existantes. Les jetons restent dans le stockage sécurisé ; l’API reste la source de vérité pour le compte, les rôles et les autorisations.

## Contenu attendu

1. **E-mail et mot de passe**
   - Relier l’inscription aux routes de l’API avec e-mail, pseudo, mot de passe, téléphone facultatif et identifiant d’appareil stable.
   - Après inscription, demander le code d’e-mail dans un écran dédié et le vérifier via l’API. Ne jamais afficher, enregistrer ni journaliser le code reçu.
   - Relier la connexion à l’API. Si une double vérification est requise, conserver seulement les données minimales du défi, puis terminer l’authentification avec le code demandé.
   - Persister les jetons uniquement après authentification complète, puis charger le profil depuis `/moi`. Aucun parcours d’erreur ne peut ouvrir l’accueil comme si la connexion avait réussi.

2. **Google et Facebook**
   - Implémenter les actions natives de connexion/inscription sociale avec les SDK appropriés, puis transmettre les justificatifs au serveur uniquement si une route correspondante existe dans le contrat API.
   - Si le contrat serveur ne prend pas en charge l’échange de jetons sociaux, ne pas inventer de route ni modifier l’API ; laisser ces actions indisponibles avec un message français explicite et inscrire le blocage dans le compte rendu.
   - Lire les identifiants d’application depuis la configuration de compilation ou native prévue, sans inscrire de secret ni d’identifiant privé dans le dépôt. Si un identifiant requis manque, expliquer clairement que le fournisseur n’est pas configuré.

3. **Session, appareil et réseau**
   - Créer et conserver un `deviceKey` aléatoire et stable dans le stockage sécurisé existant ; le réutiliser à la connexion et au renouvellement. Ne jamais le journaliser.
   - Configurer l’URL API avec `ARENE_API_BASE_URL`, sans adresse locale codée en dur ni secret. Une valeur absente/invalide doit produire une erreur explicite.
   - À l’ouverture, restaurer une session depuis le stockage sécurisé, gérer le renouvellement rotatif prévu par le client et vérifier le compte via `/moi`. Une session invalide est effacée ; la consultation en invité reste possible.
   - Protéger les actions authentifiées sans bloquer l’exploration en invité prévue par D-028.
   - À la déconnexion, appeler l’API lorsque possible et effacer les jetons locaux même si l’appel réseau échoue.
   - Ne jamais écrire mots de passe, codes, jetons ou identifiant d’appareil dans les journaux ou messages d’erreur.

## Décisions reçues et limites

- Le fondateur autorise Google et Facebook ainsi que l’ajout des dépendances nécessaires. Ne pas ajouter d’autres fournisseurs.
- Aucune URL d’API ni aucun identifiant OAuth n’a été fourni. Les fournir par configuration locale, jamais dans le dépôt : `ARENE_API_BASE_URL` et `ARENE_GOOGLE_SERVER_CLIENT_ID` en `--dart-define` ; `ARENE_FACEBOOK_APP_ID` et `ARENE_FACEBOOK_CLIENT_TOKEN` à la fois en variables d’environnement pour Gradle et en `--dart-define` pour Flutter. Les tests utilisent une API et des SDK simulés.
- Le mailer de développement backend ne livre pas les codes de vérification. Un vrai parcours d’inscription ne pourra pas être essayé avant qu’un fournisseur d’e-mail soit configuré.

## Vérification

- `cd apps/mobile && flutter analyze`
- `cd apps/mobile && flutter test --concurrency=1`
- Tester avec des dépôts/API simulés : inscription et vérification, connexion, défi de double vérification, échec réseau/serveur, jetons non persistés avant validation, restauration/renouvellement, déconnexion hors ligne, session invalide, identifiant d’appareil stable, base URL absente et fournisseurs sociaux non configurés ou indisponibles côté serveur.
- Vérifier l’absence de secrets dans journaux, erreurs et textes de l’interface.
- Goldens 390 × 844 pour les nouveaux écrans ; actualiser un golden existant uniquement si son rendu change.
- Aucune construction Android/Gradle, aucun `flutter run`, aucun envoi d’e-mail réel ni test sans limite de concurrence.

## Compte rendu

- Connexion, inscription, vérification e-mail, double vérification, Google et Facebook utilisent les routes et contrats existants. Les jetons ne sont enregistrés qu’après authentification complète ; `/moi` confirme le compte. La restauration, le renouvellement, la déconnexion locale hors ligne et la clé d’appareil stable sont couverts par des tests.
- Les erreurs de configuration API et de fournisseurs sociaux sont explicites. Les paramètres restent locaux : aucun identifiant OAuth, URL d’API ou secret n’a été ajouté au dépôt.
- Vérifications : `flutter analyze` sans problème ; `flutter test --concurrency=1` réussi (127 tests).
- Flutter signale que `flutter_facebook_auth` référence une implémentation macOS absente ; cela ne bloque pas la cible Android ni les tests.
- Limites de validation réelle : aucune URL API ni identifiant OAuth n’a été fourni, et le mailer backend ne délivre pas les codes. Les connexions sociales et l’inscription par e-mail n’ont donc pas été testées contre de vrais fournisseurs. Aucun build Android ni lancement n’a été effectué.
- Goldens 390 × 844 présents pour le lancement, la connexion, l’inscription, la vérification e-mail et la double vérification. Aucune planche de référence distincte n’était jointe à cette fiche ; différence visuelle avec une maquette : non évaluée.
