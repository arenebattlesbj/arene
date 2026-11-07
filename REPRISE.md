# REPRISE — à lire en premier

Ce fichier permet à n'importe quelle IA (Claude, Copilot ou une autre) ou à un développeur de **reprendre le projet Arène sans rien perdre**, même si les conversations ont disparu.

**Règle :** à chaque fin d'étape, mets à jour la section « État actuel » ci-dessous, dans le même enregistrement que le travail.

---

## 1. Lire dans cet ordre

1. **Ce fichier.**
2. [CLAUDE.md](CLAUDE.md) : le projet, la charte graphique, les règles non négociables et toutes les commandes.
3. [AGENTS.md](AGENTS.md) : les règles de travail du code (dont les règles des goldens).
4. [docs/plan-par-lots.md](docs/plan-par-lots.md) : les lots 0 à 12, avec un lien vers la fiche de chacun.
5. La fiche du lot en cours dans [taches/](taches/) (`L-00X-…`) : ce qui est demandé, l'essai du fondateur et les comptes rendus.
6. [docs/decisions.md](docs/decisions.md) : les décisions, qui priment sur tout le reste.

## 1 bis. Vision et stratégie (en bref)

- **Le produit :** le réseau social où le public décide. Des défis et des votes qui comptent, des duels, des grands directs entre créateurs, une cérémonie du verdict vécue par tous à la même seconde (21 h). Résumé dans [CLAUDE.md](CLAUDE.md) ; détail dans [docs/specs/proposition-reseau-du-vote.md](docs/specs/proposition-reseau-du-vote.md) et [docs/specs/vision-v1.1.md](docs/specs/vision-v1.1.md) ; prototype cliquable : [docs/prototypes/arene-app.html](docs/prototypes/arene-app.html).
- **L'ambition :** devenir une icône mondiale, en partant de l'Afrique (Bénin d'abord, Android d'entrée de gamme, Mobile Money).
- **La stratégie (confidentielle) :** [docs/confidentiel/strategie-protection-et-conquete.md](docs/confidentiel/strategie-protection-et-conquete.md) (protection, conquête, indicateurs du pilote) et [docs/confidentiel/plus-tard-paiements-pays-trafic.md](docs/confidentiel/plus-tard-paiements-pays-trafic.md) (paiements, pays, trafic, Facebook). Jamais publiées.
- **Le modèle d'argent :** cadeaux pendant les directs (jamais de vote payant, jamais d'argent dans les pronostics), sponsors, recharge Google Play dans l'appli et Mobile Money sur un site à part (D-009). Les créateurs touchent un cachet et des prix (D-014) ; la part des cadeaux attend l'avis d'un juriste.
- **Ce qui attend un avis extérieur :** le juriste (vente de crédits hors appli, part des cadeaux, contrat des créateurs) ; l'hébergement définitif (aujourd'hui, le PC du fondateur et un tunnel).

## 2. Le fondateur et la façon de travailler avec lui

- **Toujours en français**, avec le tutoiement, en réponses courtes et en phrases simples, y compris entre deux commandes.
- **Il répond d'abord par une question ?** Réponds, puis demande s'il faut agir. Ne touche aucun fichier avant un feu vert clair (« vas-y », « fais-le »).
- **Il juge au ressenti, pas à la technique.** Il valide l'expérience vécue et délègue les choix techniques : tranche-les toi-même et note-les dans `docs/decisions.md`. Recentre toujours sur le cœur : **des défis et des votes**.
- **Il comprend par l'image.** Pour expliquer, préfère une page visuelle ou interactive à une longue liste.
- **Garde ce qu'il aime.** Un écran qu'il a validé ne se refait pas : un changement s'annonce comme un ajout.
- **C'est lui qui fait les essais**, sur l'émulateur ou son téléphone, avec de vrais comptes. Il envoie des captures ; on corrige.
- **Toute nouvelle idée** va dans [docs/idees-en-attente.md](docs/idees-en-attente.md). On n'y touche pas avant la fin des lots 0 à 10.
- **Ne jamais dire qu'un test passe sans l'avoir lancé.** Ne jamais annoncer une correction comme confirmée avant l'essai réel.
- **La stratégie est confidentielle** ([docs/confidentiel/](docs/confidentiel/)) : ne jamais la publier ni la mettre dans une page partagée.

## 3. La méthode (depuis le 4 novembre 2026)

- **Par lots de 5 fonctionnalités**, rangés par priorité ([plan](docs/plan-par-lots.md)). On ne passe au lot suivant que quand le fondateur dit « lot X validé ».
- **Les maquettes sont reproduites à la lettre** (`__Maquette__/ecrans/`), dans les deux thèmes (D-042). Une décision qui contredit une maquette est écrite dans la fiche.
- **Répartition :**
  - **Copilot** (VS Code) écrit le code et les tests en suivant la fiche ;
  - **Claude** (ou l'IA qui relit) écrit les fiches, relit chaque étape, lance lui-même les suites complètes, regarde les goldens à côté des maquettes, corrige les petits défauts, enregistre (Git) et prépare les données d'essai ;
  - **le fondateur** fait l'essai et valide.
- **Gros lot = petites étapes** (A serveur, puis B1, B2…). Copilot en fait une, s'arrête, et la relecture vient avant la suivante.
- **Fin d'un lot :** le PDF des fonctionnalités qui marchent est mis à jour ([docs/fonctionnalites/](docs/fonctionnalites/), procédure dans la fiche L-001).

## 4. État actuel

_Mis à jour le 7 novembre 2026 (passation : la limite de Claude se termine)._

**Les 12 lots sont codés, relus et enregistrés.** Le **grand essai** par le fondateur est en cours, avec un ami testeur sur une **vieille tablette** (Android 7.0, processeur 32 bits).

| Lot | Grand essai (6 et 7 novembre) |
|---|---|
| 1 — Entrer dans Arène | ✅ marche (téléphone et tablette) |
| 2 — Le fil | ✅ marche |
| 3 — Les duels | **À faire le 7 novembre** : 2 duels ouverts à 7 h, vote jusqu'à 20 h 55 |
| 4 — Publier et mon profil | Corrigé pendant l'essai (voir plus bas) ; à refaire avec le dernier APK |
| 5 — Le soir du verdict | **À faire le 7 novembre à 21 h** (cérémonie) |
| 6 — Découvrir | ✅ (notifications : voir les défauts ouverts) |
| 7 — Les défis | À faire : lancer un défi flash quand les deux testeurs sont prêts |
| 8 — Créateurs et communautés | À faire : la demande « Devenir créateur » de l'ami (l'accepter depuis la régie) |
| 9 — Saisons et gloire | À faire : créer une saison d'essai par la régie |
| 10 — Le grand direct | À faire : fondateur créateur, ami spectateur, l'IA conduit le direct depuis la régie |
| 11 — L'argent | ✅ recharge FedaPay (test) de bout en bout, portefeuille, historique, plafond, boutique |
| 12 — Mon compte et l'aide | À finir (aide, appareils, économie de données) |

**Corrigé pendant le grand essai (enregistré) :**
- mon profil montrait les publications des autres (cache) ;
- « Format indisponible » pour les vidéos de la galerie : détection du vrai type (`lib/core/media/type_media.dart`) ;
- impossible de revoir sa propre story : choix « Voir ma story / Ajouter une story » ;
- « Publier » demandait de recliquer pendant la préparation de la vidéo : l'appli attend toute seule ;
- vieille tablette : certificat Let's Encrypt (ISRG Root X1) ajouté dans l'appli (`certificats_racines.dart`) et dans Android (`res/xml/network_security_config.xml`) ;
- recharge : compte trouvé par e-mail, pseudo ou numéro ; vérification de secours FedaPay chaque minute ; vraie signature FedaPay.

**Prochaine action exacte :**
1. Installer le dernier APK tablette (`apk/arene-ancien-appareil.apk`, construit le 6 novembre au soir, **pas encore installé** : la tablette s'était débranchée) ; vérifier que la vidéo se lit sur la tablette.
2. Continuer le grand essai : duels (lot 3), cérémonie à 21 h (lot 5), défi flash (7), créateur (8), saison (9), direct (10), aide (12).
3. Ensuite, la **phase « Éclat »** (fin de [docs/plan-par-lots.md](docs/plan-par-lots.md)) : navigation en onglets en haut comme Facebook, stories en cartes modernes, cris et cadeaux personnalisés, interface vivante. **Commencer par une page de démonstration** à faire choisir au fondateur.

**Défauts ouverts :**
- **Notifications sur la tablette :** le jeton Firebase n'arrive jamais (« Le jeton de notification n'a pas été reçu »), sans doute des Services Google Play trop anciens. Sur les téléphones récents, à vérifier : le serveur n'a reçu aucun jeton depuis le 5 novembre 13 h (table `push_tokens`). Demander le message exact au fondateur.
- **« Il y a 16 h » sur une publication récente :** le serveur enregistre la bonne heure ; vérifier l'heure du téléphone. Option recommandée : calculer les durées avec l'heure du serveur (beaucoup de téléphones africains ont une heure fausse).
- **FedaPay :** le fondateur doit activer dans son tableau de bord le réglage où le marchand paie les frais (sinon le client paie 42 FCFA de plus, contraire à D-029).
- La croix bleue sur l'écran Publier.

## 5. Où sont les choses

| Quoi | Où |
|---|---|
| Serveur (NestJS, PostgreSQL, Socket.IO) | `apps/api/` (migrations dans `apps/api/migrations/`) |
| Application (Flutter) | `apps/mobile/` (goldens dans `apps/mobile/test/goldens/`) |
| Régie (Next.js) | `apps/regie/` |
| Fiches de travail | `taches/` (`L-00X` = lots) |
| Maquettes du fondateur | `__Maquette__/ecrans/` |
| Thèmes validés | `docs/maquette/themes-choisis.html` |
| PDF des fonctionnalités | `docs/fonctionnalites/Arene-fonctionnalites.pdf` |
| Stratégie (confidentiel) | `docs/confidentiel/` |
| Secrets, comptes d'essai, médias d'essai, photos des profils, journaux | `.local/` et `.env` (**jamais sur GitHub**, voir la section 8) |

## 6. Lancer et vérifier

Toutes les commandes sont dans [CLAUDE.md](CLAUDE.md), section « Commandes ». L'essentiel :

- **Serveur complet** (base, Redis, stockage, serveur, vidéos, régie, tunnel) : `scripts/arene-pc.sh demarrer` (puis `etat`, `arreter`). À relancer après chaque redémarrage du PC et après chaque changement du serveur : les migrations s'appliquent au démarrage.
- **Tests serveur :** `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test`
- **Tests application :** `cd apps/mobile && flutter test --concurrency=1` ; `flutter analyze` (aucun diagnostic attendu).
- **Construire et installer :** `scripts/construire-apk.sh emulateur --installer` (ou `telephone`).
- **Données d'essai** (serveur lancé), avec `node scripts/essai/donnees.mjs` :
  - `--publications N` : des publications ;
  - `--photos-reelles` : des publications avec de vraies photos ;
  - `--videos` : des publications vidéo ;
  - `--stories` : des stories ;
  - `--photos-profil` : les photos de profil et de couverture ;
  - `--demain` : les duels du lendemain ;
  - `--sans-duels` et `--sans-publications` : pour ne pas créer de duels ou de publications.

  Les médias se fabriquent avec `scripts/essai/medias.sh`, et les comptes avec `node scripts/essai/comptes.mjs` (nouveaux mots de passe).

## 7. Comptes d'essai

- **Orion** et **Nova** : créateurs vérifiés, candidats des duels d'essai, avec de vraies photos (générées par le fondateur).
- **Votant_Essai** : un votant.
- **Essai_Claude** : la régie. Il valide les médias, publications et stories par l'API (`/media/:id/moderation`, `/posts/moderation/:type/:id`).
- **CarracheSodjino_e52c35** : le compte du fondateur.
- Les mots de passe sont dans `.local/comptes-essai.txt`. Ne jamais les recopier ailleurs.
- **Règle du serveur :** un duel ferme au plus tard à 20 h 55, heure du Bénin, et le verdict tombe à 21 h. Le soir, il faut utiliser `--demain`.

## 8. Les pièges déjà rencontrés (à ne pas refaire)

- **Copilot lance souvent la suite serveur sans `DATABASE_URL_TEST`** : les tests PostgreSQL sont alors ignorés et des erreurs 500 passent inaperçues (lot 6). Lance-la toujours avec la base.
- **Copilot dit souvent « tout est vert » ou « conforme » alors que non.** Relance toujours toi-même les deux suites complètes. Vérifie que le code de l'écran a vraiment changé. Ne valide pas une étape sur son seul résumé.
- **Ne jamais enregistrer (Git) si un test est rouge** : vérifie le résultat avant le `git commit`.
- **Goldens :**
  - régénère-les avec le fichier de test complet ;
  - charge les polices (`test/support/polices.dart`) et précharge les images ;
  - pas de bandeau « DEBUG » ;
  - jamais l'heure réelle dans un golden ;
  - seulement de vrais écrans, et pas de version claire d'un écran toujours sombre ;
  - ouvre chaque image avant de la valider.
- **Chaque `POST` vers le serveur** (publications, médias, votes, paiements) doit porter une en-tête `idempotency-key`.
- **Les écrans de spectacle restent sombres** (`ToujoursNuit`) : lancement, connexion, duel en plein écran, onglet Duels, pronostic, Heure du Verdict, cérémonie, voix décisive, direct, stories, médias en plein écran.
- **Aucun message de développeur à l'écran (D-041)** : `areneErrorMessage()` filtre les messages techniques.
- **Les nombres abrégés** passent tous par `formatCompact` (« 2,4 k »).
- **Les liens des médias** sont signés : 1 heure pour un média validé. L'application recharge le fil quand un lien expire.
- **Le cache des publications du fil** se remplace à chaque rechargement (`cacheFeedPost`), sinon les photos de profil restent anciennes.
- **L'aperçu d'une vidéo** est `thumbnail` (640 px), jamais `preview` (miniature floue de 48 px).
- **APK :** un APK par processeur (`--split-per-abi`) et options d'Agora retirées dans `android/app/build.gradle.kts` ; sans ça, l'APK passe de 40 à 250 Mo.
- **Le golden du direct lit une photo de `.local/medias-essai/`** : il ne passe que sur le PC du fondateur.
- **Ne jamais lancer `pkill -f "motif"` dans une commande qui contient elle-même ce motif** : la commande se tue elle-même. Utilise `scripts/arene-pc.sh arreter`.
- **Après chaque construction Android, arrête Gradle** (`cd apps/mobile/android && ./gradlew --stop`) : il garde plusieurs Go de mémoire. Construis en priorité basse (`nice -n 19`), une version à la fois, Chrome fermé.
- **APK d'essai :** dans `apk/` (ignoré par Git) : `arene-telephone.apk` (64 bits) et `arene-ancien-appareil.apk` (32 bits, tablette). Commande : `flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symboles --target-platform android-arm64` (ou `android-arm`) `--dart-define-from-file=config/tunnel.json`.
- **Le serveur journalise les requêtes refusées** (`Requête refusée : … → code` dans `.local/journaux/serveur.log`) : c'est le premier endroit où regarder quand une action échoue sur un téléphone.
- **Tablette branchée :** `adb -d logcat -d | grep E/flutter` montre l'erreur exacte de l'appli.
- **Après un redémarrage du PC**, rien ne tourne : `scripts/arene-pc.sh demarrer`, puis `etat`.
- **PC de 14 Go :** une seule tâche lourde à la fois (une construction Gradle, ou une suite de tests).
- **Le dossier temporaire de Claude** (scratchpad) est effacé à chaque redémarrage du PC : n'y garde rien d'important.

## 9. Secrets et sauvegarde

Ces fichiers ne sont **jamais** sur GitHub, et ils sont perdus si le PC tombe en panne :

- `.env` : les clés du serveur ;
- `.local/` : les comptes d'essai, `facebook.env`, les médias d'essai, les photos générées, le dossier pour l'oncle, les journaux ;
- la clé Firebase.

**Sauvegarde chiffrée** sur une clé USB, à refaire après chaque changement de secret :

```
cd ~/arene && tar czf - .env .local | gpg -c -o /media/$USER/<CLE_USB>/arene-secrets-$(date +%F).tar.gz.gpg
```

Le mot de passe demandé par `gpg` est à garder dans un gestionnaire de mots de passe. **Pour restaurer :** `gpg -d arene-secrets-….tar.gz.gpg | tar xzf -` dans le dossier du projet.

## 10. Git

- **Le travail est poussé sur GitHub** (dépôt privé), branche `main`, ou la branche de l'étape en cours.
- **Messages de commit :** en anglais, au format Conventional Commits (`feat:`, `fix:`, `docs:`…).
- Copilot n'écrit jamais dans Git ; c'est la relecture qui enregistre.
