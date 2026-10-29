# Arène — mémoire du projet

Application mobile de batailles en direct entre créateurs, dans une arène 3D qui réagit au public. Marché de départ : Bénin, Android d'abord.

## Comment on travaille

- Équipe : le fondateur (dev Next.js / Flutter / NestJS) + Claude Code. Pas de recrutement : Claude couvre le dev, la 3D par script, l'UI, la doc et les brouillons juridiques.
- Une session = une tâche de [docs/roadmap.md](docs/roadmap.md). En fin de tâche : cocher la roadmap, noter toute décision dans [docs/decisions.md](docs/decisions.md).
- Claude code et écrit les tests ; le fondateur valide sur un vrai téléphone et décide.
- Une branche par fonctionnalité, `main` toujours fonctionnel. Commits au format Conventional Commits (`feat:`, `fix:`…).
- Pas d'accents ni d'espaces dans les chemins du projet (Gradle, NDK et Unity les supportent mal).

## Ordre de priorité des documents

1. [docs/decisions.md](docs/decisions.md) : décisions prises, elles priment sur tout le reste.
2. [docs/regles-bataille.md](docs/regles-bataille.md) : règlement officiel d'une bataille.
3. [docs/specs/vision-v1.1.md](docs/specs/vision-v1.1.md) : principes d'expérience (« le spectacle sert la bataille »).
4. [docs/specs/cahier-des-charges-v1.0.txt](docs/specs/cahier-des-charges-v1.0.txt) et [docs/specs/dossier-complet-v1.0.txt](docs/specs/dossier-complet-v1.0.txt) : spécifications d'origine, parfois contradictoires entre elles.

## Architecture

| Dossier | Techno | Rôle |
|---|---|---|
| `apps/api` | NestJS + PostgreSQL + Socket.IO | Règles métier, temps réel, jetons vidéo, paiements. Source de vérité. |
| `apps/regie` | Next.js | Régie live (lancer manches, votes, moments) + admin + modération |
| `apps/mobile` | Flutter | Accueil, comptes, profils, boutique, liste des batailles, carte de légende |
| `apps/arena` | Unity (URP) | Écran de bataille plein écran : arène, foule, cadeaux, vidéos des créateurs, caméra |
| `packages/contracts` | TypeScript | Schéma unique des événements, généré vers Dart et C# |
| `art/blender` | Python (bpy) | Arène et décors générés par script |

## Règles non négociables

- Le serveur décide de tout : statut des batailles, votes, scores, résultats, paiements. Unity et Flutter ne font qu'afficher.
- Score officiel, énergie et cadeaux sont trois systèmes séparés. L'énergie et les cadeaux ne modifient jamais le score.
- Pas de votes payants.
- Événements officiels numérotés (`seq` unique par bataille) et enregistrés en base ; un client qui voit un trou se resynchronise. Les ticks d'énergie sont éphémères, sans `seq`.
- Votes : contrainte `unique(battle_id, round, user_id)`, fenêtre contrôlée par l'horloge serveur.
- Argent : montants en entiers (unités mineures), jamais en flottants. Journal comptable en ajout seul, corrections par écritures compensatoires. Toute opération de paiement est idempotente.
- Un achat n'est crédité qu'après vérification serveur auprès de son fournisseur (Google Play ou agrégateur Mobile Money, voir D-009).

## Charte graphique : palette « nuit de stade » (D-017)

L'interface reste sombre et neutre ; la couleur appartient aux camps.

| Rôle | Code | Usage |
|---|---|---|
| Fond (nuit) | `#10121B` | Fond de l'app et de l'arène |
| Surface | `#1A1D2A` | Cartes, panneaux, fenêtres |
| Ligne | `#2C3042` | Séparateurs, contours |
| Ivoire | `#F5F0E6` | Texte principal, boutons de l'interface |
| Texte secondaire | `#A3A6B5` | Informations moins importantes |
| Camp A | `#F29A38` | Uniquement ce qui concerne le camp A |
| Camp B | `#4BA3F2` | Uniquement ce qui concerne le camp B |
| Or | `#F2C14E` | Trophées, cadeaux légendaires, moment de vérité |
| Succès | `#3FBF8F` | Confirmations (vote enregistré, paiement réussi) |
| Erreur | `#FF6B5E` | Erreurs, toujours avec un texte |

- Boutons et éléments d'interface en ivoire, jamais en orange ni en bleu : l'interface est neutre entre les camps.
- L'or est rare, réservé aux moments de gloire.
- Une couleur n'est jamais seule : un camp = couleur + nom et photo du créateur ; un état = couleur + texte ou icône.
- Le sponsor garde ses couleurs, seulement dans ses emplacements (panneau, cadeau gratuit, carte de légende).
- Contraste du texte : 4,5:1 minimum. Un seul thème (sombre) pour le MVP.

## Cibles techniques

- Téléphone de référence : Android d'entrée de gamme, 3 Go de RAM. Objectif 30 images/s stables dans l'arène.
- Trois niveaux graphiques, mêmes événements et mêmes règles pour tous.
- Langue : interface et docs en français ; code (identifiants, commits) en anglais.

## Commandes

À compléter à la création de chaque app.

- Arène Blender (génère la scène et un rendu d'aperçu dans `art/blender/out/`, ignoré par Git) :
  `blender -b --factory-startup -P art/blender/arena.py -- --out art/blender/out/arena.png`
- Halo lumineux sur le rendu : `python3 art/blender/postfx.py art/blender/out/arena.png`
- Exporter l'arène vers Unity :
  `blender -b --factory-startup -P art/blender/arena.py -- --no-render --fbx apps/arena/Assets/Arena/Models/Arena.fbx`
- Construire la scène Unity et capturer les 3 niveaux graphiques dans `apps/arena/Captures/` (ignoré par Git) :
  `~/Unity/Hub/Editor/6000.6.7f1/Editor/Unity -batchmode -projectPath apps/arena -executeMethod Arene.Arena.EditorTools.ArenaSetup.BuildAndCapture -quit -logFile -`
- APK de test de l'arène (`apps/arena/Builds/arena-test.apk`, ignoré par Git) :
  `~/Unity/Hub/Editor/6000.6.7f1/Editor/Unity -batchmode -buildTarget Android -projectPath apps/arena -executeMethod Arene.Arena.EditorTools.ArenaBuild.SceneAndAndroid -quit -logFile -`
- Exporter l'arène pour l'application Flutter (flutter_embed_unity, dans `apps/mobile/android/unityLibrary`, ignoré par Git ; à refaire après chaque changement Unity) :
  `~/Unity/Hub/Editor/6000.6.7f1/Editor/Unity -batchmode -buildTarget Android -projectPath apps/arena -executeMethod Arene.Arena.EditorTools.ArenaBuild.FlutterLibrary -exportPath $PWD/apps/mobile/android/unityLibrary -quit -logFile -`
- Application Flutter avec l'arène sur le téléphone : `cd apps/mobile && flutter run --release` (ou `flutter build apk --release`).
- Émulateur Android (déjà installé, AVD `phone`) : `~/Android/Sdk/emulator/emulator -avd phone -no-snapshot-save -gpu host &`,
  puis `adb -e install -r apps/arena/Builds/arena-test.apk` et
  `adb -e shell am start -n com.arene.arena/com.unity3d.player.UnityPlayerGameActivity -e unity "-force-gles"`
  (Vulkan bloque dans l'émulateur ; ses images/s ne valent pas une mesure sur téléphone).
- Mesures sur téléphone : `adb logcat -s Unity | grep ARENE_PERF` ; écran du téléphone sur le PC : `scrcpy`.
- Contrats d'événements (après modification de `packages/contracts/src/schema.ts`) :
  `pnpm --filter @arene/contracts generate`, puis `pnpm --filter @arene/contracts test` et `pnpm --filter @arene/contracts check`.
- Base PostgreSQL de développement (port 5435 ; 5433 et 5434 sont pris par d'autres projets) : `docker compose up -d --wait db`
- Serveur : `pnpm --filter @arene/api build`, puis `pnpm --filter @arene/api start` (migrations, puis API et Socket.IO sur le port 3000 ; lit `.env`).
- Tests du serveur (moteur + bout en bout contre PostgreSQL) :
  `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test` (sans la variable, le bout en bout est ignoré).
- Régie (Next.js 16, port 3001) : `pnpm --filter @arene/regie dev` ; vérification complète : `pnpm --filter @arene/regie build`.
- Hors connexion : `pnpm install --offline` et `flutter pub get --offline` utilisent les caches déjà remplis.
