# L-001 — Lot 1 : Entrer dans Arène

- **Statut :** Validée par le fondateur (4 novembre 2026) — les 8 essais réussis ; Facebook reporté au lot 12
- **Outil :** Copilot
- **Plan :** lot 1 de [docs/plan-par-lots.md](../docs/plan-par-lots.md). Reprend la fiche B-028 (« inscription jamais bloquée »).
- **Maquettes à suivre à la lettre :** `__Maquette__/ecrans/p1-01-lancement.png`, `p1-02-connexion.png`, `o2-11-parametres.png`. Pour l'inscription, la série p n'a pas d'écran : garde les champs et l'ordre de `o1-02-connexion.png` (onglet Inscription), avec le style de p1-02.
- **Fichiers autorisés :**
  - Serveur, en lecture/écriture : `apps/api/src/auth/` (code et tests), puis la régénération du contrat par `pnpm --filter @arene/api openapi:generate`.
  - Application, en lecture/écriture : `apps/mobile/lib/features/auth/`, `apps/mobile/lib/features/settings/presentation/settings_pages.dart`, `apps/mobile/lib/app/router.dart` (seulement si une route manque), leurs tests dans `apps/mobile/test/`. Le client API généré se régénère par sa commande habituelle, jamais à la main.
  - Interdit : migrations, `.env`, `packages/contracts`, toute autre fonctionnalité. S'il te faut un autre fichier, arrête-toi et demande.
- **À lire :** [AGENTS.md](../AGENTS.md), les règles non négociables de [CLAUDE.md](../CLAUDE.md), D-038 et D-041 dans [docs/decisions.md](../docs/decisions.md).

## Objectif

Toute personne doit pouvoir entrer dans Arène avec sa vraie adresse e-mail, son numéro, Google ou Facebook, rester connectée, et se déconnecter proprement, sans jamais rester bloquée. Les écrans ressemblent aux maquettes.

## 1.1 — Écran de lancement (p1-01)

Compare l'écran actuel (`launch_screen.dart`) avec p1-01 : logo, phrase « Le réseau social où le public décide », boutons « Commencer » (orange, plein) et « Se connecter » (contour), « Talents · Duels · Communautés » en bas. Corrige seulement les écarts. Pendant la vérification d'une session enregistrée, l'écran montre un indicateur de chargement à la place des boutons (déjà fait, ne pas casser).

## 1.2 — Inscription jamais bloquée (serveur + application)

**Le défaut d'aujourd'hui :** si on ne saisit pas le code (e-mail dans les indésirables, code expiré, application fermée), le compte reste non vérifié. On ne peut plus se connecter (« identifiants incorrects »), plus se réinscrire (« e-mail déjà utilisé »), et rien ne renvoie le code.

**Serveur (`apps/api/src/auth/`) :**
1. **Renvoyer le code :** nouvelle route `POST /auth/verification/renvoyer` avec `{ email }`. Réponse toujours `202`, même si l'adresse n'existe pas ou est déjà vérifiée : on ne révèle jamais si un compte existe. Si le compte existe et n'est pas vérifié, un nouveau code part et l'ancien ne vaut plus rien. Limite : un envoi par minute et cinq par heure pour une même adresse (utilise le limiteur existant de `apps/api/src/rate-limit.ts`).
2. **Se réinscrire avec la même adresse non vérifiée :** `POST /auth/inscription` avec l'e-mail d'un compte **non vérifié** ne renvoie plus « déjà utilisé ». Il met à jour ce compte (pseudo, mot de passe, téléphone) et envoie un nouveau code. Si le pseudo ou le téléphone appartient à un **autre** compte, refus habituel. Une adresse **vérifiée** reste refusée comme aujourd'hui.
3. **Se connecter avec un compte non vérifié :** si le mot de passe est juste mais l'e-mail pas vérifié, réponds `403` avec `{ code: "EMAIL_NOT_VERIFIED", email }` et envoie un nouveau code (même limite). Avec un mauvais mot de passe, rien ne change (message habituel, aucune information sur le compte).
4. **Téléphone :** une fonction `normalizePhone` dans `auth.ts`, utilisée à l'inscription, à la connexion et au changement de numéro. Elle enlève espaces, points et tirets ; un numéro de 10 chiffres commençant par 0 (format béninois, `01 90 00 00 01`) devient `+2290190000001`. Le numéro est enregistré sous cette forme.
5. **Tests** (unitaires et PostgreSQL) : renvoi neutre pour une adresse inconnue ; renvoi limité ; réinscription d'une adresse non vérifiée ; refus pour une adresse vérifiée ; connexion non vérifiée → `EMAIL_NOT_VERIFIED` ; connexion avec `01 90 00 00 01` et avec `+229 01 90 00 00 01` sur le même compte.

**Application :**
1. Écran « Vérifier ton e-mail » : bouton « Renvoyer le code », grisé avec un compte à rebours de 60 secondes après chaque envoi ; lien « Changer d'adresse » qui revient à l'inscription avec les champs déjà remplis.
2. À la connexion, la réponse `EMAIL_NOT_VERIFIED` ouvre directement cet écran, avec l'adresse, et le message « Un nouveau code vient de t'être envoyé. »
3. Les messages d'erreur sont humains : « Ce pseudo est déjà pris », « Ce numéro est déjà utilisé », « Code incorrect ou expiré : demande-en un nouveau ».

## 1.3 — Connexion (p1-02) et mot de passe oublié

- Écran comme p1-02 : titre « Se connecter », champ « E-mail ou numéro de téléphone » avec icône, champ mot de passe avec l'œil, « Se connecter » orange, « Mot de passe oublié ? », séparateur « ou », Google, Facebook, « Pas encore de compte ? S'inscrire ».
- Le champ accepte `01 90 00 00 01`, `+229 01 90 00 00 01` et une adresse e-mail.
- « Mot de passe oublié » : vérifie le parcours de bout en bout (demander le code, le saisir, nouveau mot de passe, connexion). Corrige ce qui casse.

## 1.4 — Google et Facebook

- **Google** marche : ne pas y toucher, sauf écart visuel avec p1-02.
- **Facebook** n'a pas encore d'identifiant d'application. L'erreur « Error registering plugin flutter_facebook_auth » apparaît au démarrage.
  1. Tant que Facebook n'est pas configuré, le bouton « Continuer avec Facebook » n'est pas affiché. Utilise une valeur de construction `ARENE_FACEBOOK_ENABLED` (absente = faux), lue avec `bool.fromEnvironment`. Aucun message d'erreur ne doit apparaître à l'écran.
  2. Prépare pour le fondateur un pas-à-pas dans ton compte rendu : créer l'application sur developers.facebook.com ; ajouter « Facebook Login » pour Android ; nom du paquet `com.arene.arene_mobile` ; empreinte de la clé de débogage ; récupérer l'identifiant de l'application, le jeton client et la clé secrète. **Le fondateur** met ensuite lui-même les valeurs dans `.env` (`FACEBOOK_APP_ID`, `FACEBOOK_APP_SECRET`) et dans les variables de construction (`ARENE_FACEBOOK_APP_ID`, `ARENE_FACEBOOK_CLIENT_TOKEN`, `ARENE_FACEBOOK_ENABLED=true`). Tu n'écris jamais ces valeurs dans un fichier versionné.

## 1.5 — Paramètres (o2-11) et déconnexion

- Écran comme o2-11 :
  - en haut, « Mon profil » avec photo (ou initiale) et « Modifier » ;
  - puis les lignes Compte et sécurité, Notifications, Confidentialité, Paiements et portefeuille, Aide et support, À propos d'Arène ;
  - en bas, le bouton rouge « Se déconnecter ».
- Une ligne dont l'écran n'est pas encore branché affiche « Bientôt » en gris à droite et ne s'ouvre pas. Pas de page d'erreur.
- « Se déconnecter » : demande de confirmation, révocation de la session au serveur, jetons effacés, retour au lancement. En rouvrant l'application, on reste déconnecté. Si le serveur ne répond pas, la déconnexion se fait quand même sur le téléphone (déjà prévu, à vérifier).
- Le bouton Paramètres du profil existe déjà (roue en haut à droite) : ne pas le déplacer.

## Ce qui ne change pas

- Le vote reste réservé aux comptes vérifiés (D-038).
- La double vérification reste obligatoire pour les créateurs vérifiés et la régie sur un nouvel appareil.
- Aucun mot de passe ni code dans les journaux.

## Critères d'acceptation

- Tests serveur : `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test`, tous verts, avec les nouveaux cas de 1.2.
- Application : `flutter analyze` sans erreur ; `flutter test --concurrency=1` tout vert ; tests ajoutés pour « Renvoyer le code », l'ouverture de la vérification après `EMAIL_NOT_VERIFIED`, la normalisation du numéro, la ligne « Bientôt » et la déconnexion.
- Images de référence changées : listées dans le compte rendu, avec la raison.

## Essai du fondateur (avec ses vraies adresses)

1. Créer un compte avec une vraie adresse, **ne pas** saisir le code, fermer l'application.
2. Rouvrir, se connecter avec ce compte : l'écran de vérification s'ouvre et un nouveau code arrive.
3. « Renvoyer le code » : le bouton se grise 60 secondes ; le dernier code reçu fonctionne, les anciens non.
4. Créer un deuxième compte avec un numéro saisi `01 xx xx xx xx`, puis se connecter avec ce numéro, avec et sans espaces.
5. « Mot de passe oublié » sur le premier compte, puis connexion avec le nouveau mot de passe.
6. « Continuer avec Google ».
7. Paramètres : chaque ligne s'ouvre ou affiche « Bientôt ».
8. Se déconnecter, rouvrir l'application : écran de lancement.

## Retouches après la relecture de Claude (4 novembre 2026)

Le travail est bon et relu. Claude a déjà retiré la variable inutilisée `_votesVisibleToFollowers` et remplacé les deux anciens tests de confidentialité par un test « Bientôt ». Reste à faire, dans les mêmes fichiers autorisés :

1. **Paramètres, comme o2-11 :**
   - le bouton « Se déconnecter » est visible en bas de l'écran sans faire défiler, comme sur la maquette ;
   - l'interrupteur « Cris des cadeaux » (réglage réel, enregistré) quitte la liste principale et va dans l'écran ouvert par la ligne « Notifications » ;
   - l'interrupteur « Données mobiles · Mode léger » n'enregistre rien (simple `setState`) : retire-le (il reviendra avec le lot 12) ;
   - la liste principale ne garde que les lignes de la maquette.
2. **Connexion, comme p1-02 :** « Mot de passe oublié ? » en blanc, en taille normale, pas en orange gras.
3. **Téléphone :** `normalizePhone` accepte aussi `229…` sans le « + » et `00229…`, sur le serveur comme dans l'application. Tests correspondants.
4. Mets à jour les images de référence touchées et liste-les dans le compte rendu.

**Construction pour l'essai :** le fondateur lance désormais une seule commande, `scripts/construire-apk.sh` (construction et installation sur l'émulateur, Facebook activé tout seul si `.local/facebook.env` existe).

## Fin du lot : le PDF de ce qui fonctionne

Seulement quand le fondateur a fait les 8 essais ci-dessus et dit « lot 1 validé » :

1. Pour chaque fonctionnalité (1.1 à 1.5), le fondateur affiche l'écran le plus parlant sur l'émulateur. Toi, tu le captures avec `node scripts/pdf-fonctionnalites.mjs --capture 1-1` (puis `1-2`, etc.). La capture va dans `docs/fonctionnalites/captures/`.
2. Ajoute le lot dans `docs/fonctionnalites/validees.json`, sous `lots` : `numero`, `titre`, `valideLe` (date du jour, au format `2026-11-06`), et pour chaque fonctionnalité `numero`, `titre`, `description` (une ou deux phrases simples, ce que la personne peut faire, sans jargon) et `capture` (`captures/1-1.jpg`).
3. Lance `node scripts/pdf-fonctionnalites.mjs`. Ouvre `docs/fonctionnalites/Arene-fonctionnalites.pdf` et vérifie que chaque capture et chaque texte sont à leur place.
4. Dis au fondateur que le PDF est à jour.

## Compte rendu

### Réalisé

- L’inscription reprend un compte actif non vérifié, invalide son ancien code, et refuse toujours les comptes vérifiés ou les pseudo/téléphones appartenant à un autre compte.
- Ajout du renvoi neutre du code à `POST /auth/verification/renvoyer`, limité à un envoi par minute et cinq par heure. Une connexion avec le bon mot de passe ouvre la vérification d’adresse ; un mauvais mot de passe garde la réponse générique.
- `normalizePhone` accepte désormais les formats locaux, `+229…`, `229…` et `00229…`, au serveur comme dans l’application ; les saisies de connexion et d’inscription sont envoyées normalisées.
- L’écran de vérification permet le renvoi avec délai de 60 secondes et le retour à l’inscription en conservant les champs. Facebook reste masqué tant qu’il n’est pas activé.
- Dans les paramètres, le bouton de déconnexion reste visible en bas sans défilement, « Cris des cadeaux » est déplacé dans les préférences de l’écran Notifications, et le faux réglage « Données mobiles · Mode léger » est retiré. La confidentialité non branchée affiche « Bientôt » ; « Compte et sécurité » ouvre son écran existant.
- « Mot de passe oublié ? » est blanc et en graisse normale. Le lien Paramètres du profil était déjà présent et son test passe.

### Fichiers modifiés

- API : `apps/api/src/auth/` (contrôleur, dépôt, service, règles et tests) et contrat/client OpenAPI générés.
- Mobile : parcours auth, `apps/mobile/lib/features/auth/domain/auth_input.dart`, `apps/mobile/lib/features/settings/presentation/settings_pages.dart`, `apps/mobile/lib/features/notifications/presentation/notifications_page.dart` (autorisé par le fondateur pour cette retouche), et tests auth/réglages dans `apps/mobile/test/`.
- Goldens : `apps/mobile/test/goldens/connexion.png` et `apps/mobile/test/goldens/parametres.png` actualisés pour les retouches ; les goldens d’inscription et de vérification restent ceux de la passe précédente.
- Les fichiers d’essai non suivis déjà présents n’ont pas été touchés.

### Vérifications

- `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test` : réussi, y compris les quatre formats de téléphone en E2E PostgreSQL.
- `flutter test --concurrency=1 test/auth_test.dart` : réussi.
- `flutter test --concurrency=1 test/community_settings_test.dart` : réussi, y compris les préférences Notifications, l’absence du faux réglage données mobiles, la visibilité du bouton de déconnexion et les goldens.
- `flutter analyze` : aucun diagnostic d’erreur ; un diagnostic informatif préexistant signale `getToken` déprécié dans `push_notifications.dart`.
- La suite Flutter complète n’a pas été relancée pendant cette passe. Aucun build Android, Gradle ni émulateur lancé.

### Images

- Golden `connexion.png` : lien « Mot de passe oublié ? » rendu en blanc, avec graisse normale.
- Golden `parametres.png` : bouton de déconnexion visible en bas ; interrupteurs retirés de la liste principale.
- Aucune image source de maquette n’a été modifiée.

### Pas-à-pas Facebook pour le fondateur

1. Créer une application sur developers.facebook.com et y ajouter « Facebook Login » pour Android.
2. Déclarer le paquet `com.arene.arene_mobile` et calculer la clé Android avec `keytool -exportcert -alias androiddebugkey -keystore ~/.android/debug.keystore -storepass android | openssl sha1 -binary | openssl base64`.
3. Récupérer l’identifiant d’application, le jeton client et la clé secrète.
4. Ajouter soi-même `FACEBOOK_APP_ID` et `FACEBOOK_APP_SECRET` dans `.env`. Pour l’application mobile, conserver `ARENE_FACEBOOK_APP_ID` et `ARENE_FACEBOOK_CLIENT_TOKEN` dans `.local/facebook.env` (non versionné).
5. Ne pas partager la clé secrète ni inscrire ces valeurs dans un fichier versionné. Pour construire et installer l’application, le fondateur utilise maintenant `scripts/construire-apk.sh` ; ce script active Facebook si `.local/facebook.env` existe et contient les deux variables mobiles.

### Suite

Les retouches demandées sont prêtes pour relecture. L’essai réel du fondateur reste à faire avec `scripts/construire-apk.sh`, puis les huit étapes de la section « Essai du fondateur ». Ne pas produire le PDF avant les huit essais et la validation explicite « lot 1 validé ». Aucune question en attente.
