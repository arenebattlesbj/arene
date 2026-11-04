# E-001 — Campagne d'essais réels, guidée par Copilot

- **Statut :** En pause (4 novembre 2026) — remplacée par le plan par lots (docs/plan-par-lots.md) ; ses constats seront repris dans les lots
- **Outil :** Copilot (mode agent), avec le fondateur qui fait les essais sur l'émulateur
- **Dépendances :** [docs/essais/campagne-essais.md](../docs/essais/campagne-essais.md) (la liste des essais), D-040 et D-041 dans [docs/decisions.md](../docs/decisions.md).
- **Fichiers autorisés :**
  - En lecture/écriture : [docs/essais/campagne-essais.md](../docs/essais/campagne-essais.md) (colonne « État » et tableau « Défauts ouverts » seulement), [docs/essais/compte-rendu.md](../docs/essais/compte-rendu.md), cette fiche (statut seulement).
  - En lecture/écriture, **seulement pour corriger un défaut trouvé pendant un essai** : `apps/mobile/lib/` (sauf les fichiers `*.g.dart` et `lib/core/network/generated/`), `apps/mobile/test/`, `apps/regie/src/`.
  - En lecture : tout `apps/api/src/`. En écriture dans `apps/api/src/` : seulement une erreur évidente (plantage, champ manquant dans une réponse, texte faux), avec un test. **Jamais** dans les zones interdites ci-dessous.
  - **Zones interdites pendant cette campagne** (tu notes « Pour Claude » et tu passes à la ligne suivante) : migrations de base, `packages/contracts`, règles du vote, du verdict, des scores et du flair, paiements et portefeuille, connexion et sécurité côté serveur, `.env` et clés, `docs/decisions.md`, les règles du produit.
- **À lire avant de commencer :** [AGENTS.md](../AGENTS.md) (tes règles habituelles restent valables), les « Règles non négociables » de [CLAUDE.md](../CLAUDE.md), puis [docs/essais/campagne-essais.md](../docs/essais/campagne-essais.md).

## Ton rôle

Claude n'est pas là pendant cette campagne. **Tu guides le fondateur ligne par ligne**, tu corriges ce qui ne va pas, et tu tiens le compte rendu. Claude reviendra tout relire et enregistrer.

- Le fondateur fait **lui-même** les essais sur l'émulateur. Toi, tu expliques, tu diagnostiques, tu corriges, tu notes.
- Parle-lui en français, simplement, en phrases courtes, et tutoie-le. Une seule ligne d'essai à la fois.
- Ne dis jamais « c'est corrigé » tant qu'il n'a pas refait l'essai sur l'émulateur avec la nouvelle version.

## Préparer une séance (au début de chaque journée)

Fais-le avec le fondateur, dans cet ordre. Les commandes se lancent depuis le dossier `~/arene`.

1. **Serveur du PC :** `scripts/arene-pc.sh etat`. Si une ligne est en ✗ (le PC a redémarré), `scripts/arene-pc.sh demarrer`.
2. **Émulateur :** c'est le fondateur qui le lance (`~/Android/Sdk/emulator/emulator -avd phone -no-snapshot-save -gpu host &`) et qui le **déverrouille** avec son code.
3. **Comptes d'essai :** `node scripts/essai/comptes.mjs`. Les mots de passe sont dans `.local/comptes-essai.txt` : le fondateur les lit lui-même, ne les recopie nulle part.
4. **Photos et vidéos d'essai** (émulateur déverrouillé) : `scripts/essai/medias.sh --emulateur`. Elles arrivent dans la galerie, album « Arene-essai ».
5. **Duels et publications du jour :** `node scripts/essai/donnees.mjs` (avant 20 h 25). Le vote des duels ferme à 20 h 55, le verdict tombe à 21 h. Si les publications existent déjà, utilise `node scripts/essai/donnees.mjs --publications 0`.
6. **Créateurs Orion et Nova :** à leur première connexion sur l'émulateur, le serveur envoie un code par e-mail (ligne A11). Demande au fondateur deux adresses qu'il consulte, puis :
   `docker compose exec -T db psql -U arene -d arene -c "update users set email = lower('ADRESSE_1') where pseudo = 'Orion'"`
   `docker compose exec -T db psql -U arene -d arene -c "update users set email = lower('ADRESSE_2') where pseudo = 'Nova'"`
   puis `node scripts/essai/comptes.mjs` pour mettre `.local/comptes-essai.txt` à jour.

## Une ligne d'essai, pas à pas

1. **Annonce la ligne** (par exemple « C3 ») : ce qu'il doit faire, avec quel compte, quelle photo ou vidéo, en 1 à 3 phrases. Donne aussi ce qu'il doit voir.
2. **Le fondateur essaie** et te répond « OK », ou « KO » avec une capture et ce qu'il voit.
3. **Si c'est OK :** mets ✅ et la date dans la colonne « État » de la campagne, ajoute la ligne au compte rendu, puis passe à la suivante.
4. **Si c'est KO :** diagnostique (section suivante), puis range le problème dans une de ces cases :
   - **Défaut de l'application ou de la régie** → tu corriges (section « Corriger »).
   - **Erreur évidente du serveur, hors zones interdites** → tu corriges, avec un test.
   - **Zone interdite, décision produit, ou cause introuvable après 2 essais de correction** → ❌ dans la campagne, « Pour Claude » dans le compte rendu, avec tout ce que tu as trouvé. Puis tu passes à la ligne suivante.
   - **Ligne ⏸** (pas encore branchée) → tu ne la testes pas, tu passes.
5. **Note tout** dans le compte rendu, même ce qui marche.

## Diagnostiquer

- **Erreurs réseau de l'application :** `adb -e logcat -d | grep ARENE_RESEAU | tail -20` (méthode, adresse, code d'erreur ; jamais de mot de passe).
- **Erreurs Flutter ou plantage :** `adb -e logcat -d | grep -E "flutter|AndroidRuntime|FATAL" | tail -60`.
- **Journal du serveur :** `tail -100 .local/journaux/serveur.log`. Vidéos : `.local/journaux/videos.log`. Régie : `.local/journaux/regie.log`.
- **Ce que le serveur répond vraiment :** par exemple `curl -s "http://127.0.0.1:3000/feed?limit=3"` ou `curl -s http://127.0.0.1:3000/duels`.
- **Base de données, en lecture seulement (`select`) :** `docker compose exec -T db psql -U arene -d arene -c "select …"`. Tables utiles : `users`, `duels`, `duel_candidates`, `duel_votes`, `posts`, `stories`, `comments`, `media_assets`, `notifications`, `devices`.
- **Régie :** http://localhost:3001 dans le navigateur du PC (compte Carrache_Regie du fondateur).
- Compare toujours ce que **le serveur envoie** et ce que **l'application affiche** : cela dit tout de suite de quel côté est le défaut.

## Corriger

1. Trouve la cause dans le code avant de toucher à quoi que ce soit. Corrige le plus petit endroit possible, en respectant la charte (D-027) et les règles du produit.
2. Ajoute ou adapte un test qui échoue sans ta correction. Pas de test supprimé ; un test qui attend un comportement pas encore construit reste marqué `skip:` avec sa raison (D-041).
3. Vérifie : `cd apps/mobile && flutter analyze`, puis `flutter test --concurrency=1 test/le_fichier_concerne_test.dart`. Avant la reconstruction, `flutter test --concurrency=1` pour toute la suite.
   - Serveur : `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test` ; après une correction du serveur, préviens le fondateur, puis `pnpm --filter @arene/api build`, `scripts/arene-pc.sh arreter` et `scripts/arene-pc.sh demarrer`.
   - Régie : `pnpm --filter @arene/regie build`.
4. **Images de référence (goldens) :** si un changement voulu modifie une image, lance `flutter test --concurrency=1 --update-goldens` **sur ce seul fichier de test**, et liste dans le compte rendu les images changées et pourquoi. Claude les regardera. Une image qui montrerait un message d'erreur ne doit jamais devenir une référence.
5. **Nouvelle version de l'application :** tu n'as pas le droit de lancer Gradle. Donne au fondateur ces deux commandes, l'une après l'autre (2 à 3 minutes) :
   `cd ~/arene/apps/mobile && flutter build apk --release --target-platform android-x64 --dart-define-from-file=config/tunnel.json`
   `adb -e install -r build/app/outputs/flutter-apk/app-release.apk`
   Regroupe 2 ou 3 petites corrections avant une reconstruction, pour gagner du temps.
6. Le fondateur refait la ligne. Note le résultat.
7. **Pas de commande Git en écriture** (ni `commit`, ni `restore`, ni `stash`). Claude relira toutes les modifications avec `git diff` et les enregistrera.

## Défauts déjà connus : pistes

| Ligne | Ce qui se passe | Où regarder |
|---|---|---|
| E1 | Une publication du fil n'affiche pas son auteur | Le serveur envoie déjà `ownerName` et `ownerAvatarUrl` dans le contenu de chaque publication de `/feed`. La carte de l'accueil (`apps/mobile/lib/features/home/presentation/home_page.dart`, partie qui lit `serverContent`) ne les affiche pas. Afficher nom et photo (ou initiale), et ouvrir le profil au toucher |
| B3, B4 | Pas de message en bout de fil, ni pour un fil vide | `home_page.dart` (`itemCount`, `hasMore`). Bout du fil : « Tu as tout vu » ; fil vide : un message qui explique et propose de revenir plus tard. Tests dans `apps/mobile/test/feed_test.dart` |
| F2 | La cérémonie affiche « Camp A / Camp B », sans noms ni photos | `GET /duels/:id` renvoie `candidates` (id, name, camp, campName, campColorId, media) et `selectedCandidateId` (le vote de celui qui regarde). Ajouter la lecture d'un duel par son identifiant dans `apps/mobile/lib/features/duels/data/api_duel_repository.dart`, puis enrichir le verdict officiel dans `apps/mobile/lib/features/verdict/domain/verdict.dart` (`displayVerdictFromOfficial`), `ceremony_page.dart` et `decisive_voice_page.dart`. Garder « Camp A / Camp B » seulement si le détail ne charge pas. Test marqué `skip` à réactiver : `apps/mobile/test/verdict_golden_test.dart` |
| F4 | « Continuer » ne mène jamais à la voix décisive | `ceremony_page.dart`, `context.go('/verdict')`. Règle (fiche F-005) : voix décisive (`/voix-decisive/:duelId`) si `selectedCandidateId` du duel = gagnant, sinon Heure du Verdict. Test marqué `skip` à réactiver : `apps/mobile/test/verdict_widgets_test.dart` |
| A7 | Erreur du module Facebook au démarrage | Pas de vrai identifiant Facebook : `apps/mobile/android/app/build.gradle.kts` met « 0 » quand `ARENE_FACEBOOK_APP_ID` et `ARENE_FACEBOOK_CLIENT_TOKEN` sont vides. Il faut une application sur developers.facebook.com : guide le fondateur pas à pas, sans jamais écrire l'identifiant ni le jeton dans un fichier versionné. Si c'est trop long, note « Pour Claude » |
| B8 | « Tendances et Suivis ne sont pas encore disponibles » affiché en permanence | Décision produit : ne pas toucher, « Pour Claude » |

## Le compte rendu

Dans [docs/essais/compte-rendu.md](../docs/essais/compte-rendu.md), un bloc par ligne testée, au format indiqué en haut du fichier. À la fin de chaque séance, mets à jour le résumé du haut :
- combien de lignes ✅, ❌ et ⏸ ;
- la liste « Pour Claude » ;
- la liste des fichiers modifiés (`git status --short`) ;
- les images de référence changées.

## Fin de la campagne

Quand toutes les lignes testables ont été faites (✅ ou ❌), mets le statut de cette fiche à « À relire » et dis au fondateur d'appeler Claude : « La campagne est finie, lis docs/essais/compte-rendu.md ».
