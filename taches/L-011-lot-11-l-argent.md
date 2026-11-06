# L-011 — Lot 11 : l'argent

- **Statut :** Relu par Claude (6 novembre 2026), grand essai du fondateur à la fin.
- **Outil :** Copilot
- **Plan :** lot 11 de [docs/plan-par-lots.md](../docs/plan-par-lots.md). Le but : que les supporters puissent offrir des cadeaux aux créateurs pendant les directs, et que les créateurs gagnent de l'argent, **sans jamais toucher au vote ni au score**.
- **Maquettes à reproduire à la lettre**, dans `__Maquette__/ecrans/`, dans les deux thèmes (D-042) : `p1-10-portefeuille.png`, `p3-10-boutique.png`, `o1-07-portefeuille.png` (revenus du créateur).
- **Fichiers autorisés :**
  - `apps/mobile/` (dont `pubspec.yaml` pour `in_app_purchase`) ; sauf `*.g.dart` et la liste `packaging.jniLibs.excludes` d'`android/app/build.gradle.kts` ;
  - le client généré, **seulement** par `pnpm --filter @arene/api openapi:generate` ;
  - `apps/api/src/wallet/`, `apps/api/src/battle/` (cadeaux du direct), `apps/api/src/notifications/` et leurs tests ;
  - **un nouveau petit site** `apps/recharge/` (Next.js), pour la recharge Mobile Money (11.2) ;
  - **la régie, seulement** une page `apps/regie/src/app/retraits/` (11.5) ;
  - une migration si elle est indispensable.

  Interdit : `packages/contracts`, les règles du produit, Git en écriture, les constructions Android, **toute clé ou secret dans le code** (tout passe par `.env`, avec un exemple vide dans `.env.example`).
- **À lire d'abord :** **D-009** (deux chemins de paiement), D-013, D-025, D-026, D-041, la fiche B-010, [docs/regles-bataille.md](../docs/regles-bataille.md) (énergie et cadeaux), et les règles des goldens d'[AGENTS.md](../AGENTS.md).
- **Tests serveur toujours avec la base** (`skipped 0` attendu) :
  `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test`

## Règles non négociables (CLAUDE.md)

- **Pas de vote payant.** Jamais d'argent dans les pronostics (jeux d'argent interdits au Bénin).
- **Score officiel, énergie et cadeaux sont trois systèmes séparés.** Un cadeau ne change jamais le score.
- **Montants en entiers** (unités mineures), jamais en nombres à virgule.
- **Journal comptable en ajout seul** : jamais de modification ni de suppression ; une correction = une écriture compensatoire.
- **Toute opération de paiement est idempotente** (`idempotency-key`) : rejouée, elle n'est jamais comptée deux fois.
- **Un achat n'est crédité qu'après vérification par le serveur** auprès de son fournisseur (Google Play ou l'agrégateur).
- Emblèmes, badges, coupes et titres **ne s'achètent jamais** (D-026).

## Ce qui existe déjà

- **Serveur :** `wallet/` : `GET /wallet`, `GET /wallet/transactions`, `POST /wallet/gifts`, `POST /wallet/recharges/google-play` (vérification par `google-play-publisher.ts`), le journal comptable. Variables `GOOGLE_PLAY_*` dans `.env.example`.
- **Application :** la boutique et le portefeuille affichent une **simulation** (`fake_wallet_repository.dart`) : à remplacer par le vrai serveur.

Vérifie chaque route, complète ce qui manque, et ajoute un test pour chaque règle.

## 11.1 — Le portefeuille et le plafond du jour (p1-10)

- Le solde en crédits Arène, comme `p1-10` ; l'équivalent en francs CFA affiché à titre indicatif.
- **Plafond de dépense par jour** (protection des personnes) : valeur par défaut réglée sur le serveur ; chacun peut la **baisser** dans ses paramètres, jamais la monter au-dessus du maximum. Au-delà : « Tu as atteint ta limite du jour. Elle se remet à zéro à minuit. »
- Serveur : le plafond est vérifié dans la même transaction que la dépense.

## 11.2 — Recharger

- **Dans l'application : Google Play seulement** (D-009), avec le paquet `in_app_purchase`. Les packs de crédits sont des produits Google Play ; l'achat est envoyé à `POST /wallet/recharges/google-play`, vérifié par le serveur, puis crédité et « consommé ». Un achat interrompu (application fermée, réseau coupé) est repris au prochain lancement, sans double crédit.
- **Hors de l'application : Mobile Money** (MTN MoMo, Moov Money) sur le petit site `apps/recharge/`, par **FedaPay** (agrégateur béninois, recommandé par Claude : API et notifications serveur, mode test, MTN et Moov). Une seule saisie : le pseudo ou le numéro du compte Arène, le pack, puis la confirmation MoMo habituelle. Le serveur crédite **seulement après** la notification signée de FedaPay **et** une vérification de la transaction auprès de FedaPay ; idempotent.
- **L'application ne mentionne jamais la recharge web** : ni lien, ni bouton, ni message (D-009, règle de Google Play).
- Clés FedaPay et Google Play dans `.env` (`FEDAPAY_SECRET_KEY`, `FEDAPAY_WEBHOOK_SECRET`, `FEDAPAY_ENV=sandbox`), exemples vides dans `.env.example`.

## 11.3 — La boutique des cadeaux (p3-10)

- La boutique comme `p3-10` : les cadeaux (images de `art/images/` déjà préparées), leur prix en crédits, et **l'effet de chaque cadeau sur l'énergie affiché avant l'achat** (règlement).
- Envoyer un cadeau pendant un direct : choix du créateur, confirmation, débit idempotent, puis l'animation et le cri dans l'arène (lot 10.5).
- Le cadeau ajoute de l'énergie à l'équipe, **jamais au score**. L'écran ne laisse jamais croire le contraire.
- Les cadeaux légendaires en or (rares).

## 11.4 — L'historique et les reçus (p1-10)

- La liste des opérations : recharges, cadeaux envoyés, cadeaux reçus (pour un créateur), retraits ; chacune avec sa date, son montant et son état.
- Un **reçu** par opération (numéro, date, montant, moyen de paiement), à partager.

## 11.5 — Les revenus des créateurs (o1-07)

- Le créateur voit, comme `o1-07` : ses cadeaux reçus, sa part (le pourcentage est réglé sur le serveur et affiché), son solde retirable.
- **Retrait vers Mobile Money** : le créateur demande un retrait (montant, numéro MoMo) ; la régie le valide dans `apps/regie/src/app/retraits/` ; le paiement lui-même est fait à la main pendant le pilote, puis marqué « payé » dans la régie. Chaque étape est une écriture du journal.
- Seuil minimal de retrait, et un seul retrait en cours à la fois.

## Critères d'acceptation (à la fin du lot)

- Suites serveur (avec la base, `skipped 0`) et Flutter **complètes** vertes ; `flutter analyze` sans diagnostic ; `pnpm --filter @arene/regie build` et la construction de `apps/recharge` réussis.
- Plus aucune simulation dans le portefeuille et la boutique (`fake_wallet_repository.dart` n'est plus utilisé par l'application).
- Tests du serveur pour chaque règle : plafond du jour, idempotence (recharge et cadeau rejoués), vérification avant crédit (Google Play et FedaPay simulés), notification FedaPay mal signée refusée, cadeau sans effet sur le score, journal en ajout seul, retrait.
- Goldens, dans les deux thèmes, selon les règles d'AGENTS.md : `portefeuille`, `boutique`, `cadeau-confirmation`, `historique`, `recu`, `revenus-createur`, `plafond-atteint`.
- Compare chaque golden à sa maquette et liste les écarts. Compte rendu court dans cette fiche, statut « À relire ».

## Ce que le fondateur doit préparer (avant l'essai, pas avant le code)

- **FedaPay :** créer un compte sur fedapay.com, puis copier les clés **de test** (sandbox) dans `.env` lui-même. Ne jamais les envoyer à Claude ni à Copilot.
- **Google Play :** un compte développeur Google Play (25 $, une seule fois), l'application envoyée en « test interne », les packs de crédits créés, et un compte de service pour la vérification. Claude guide pas à pas le moment venu.

## Essai du fondateur

1. Construire et installer : `scripts/construire-apk.sh telephone` (l'achat Google Play ne marche pas sur l'émulateur sans compte Google).
2. **Recharge Mobile Money** (mode test FedaPay) sur le petit site : le solde monte dans l'application.
3. **Recharge Google Play** (test interne, carte de test) : le solde monte, une seule fois.
4. **Cadeau** pendant un direct : le solde baisse, l'animation part, l'énergie monte, le score ne bouge pas.
5. **Plafond :** baisser son plafond, puis le dépasser : le message s'affiche.
6. **Historique et reçu**, puis **retrait** d'un créateur validé dans la régie.

## Correction de Claude (6 novembre 2026) : priment sur le reste de la fiche

La fiche contredisait trois décisions. Elles priment :
- **D-014 :** pas de part des cadeaux pour les créateurs tant que le juriste n'a pas donné son avis ; rien ne la promet à l'écran. 11.5 devient **les revenus du créateur = ses cachets par bataille et ses prix de saison**, payés par Arène (sponsor) : la régie enregistre un cachet ou un prix (écriture du journal), le créateur le voit dans `o1-07`, demande son versement par Mobile Money, la régie le valide puis le marque « payé » (paiement à la main pendant le pilote). La part des cadeaux reste prévue dans le code **désactivée** (réglage serveur à 0, rien d'affiché).
- **D-029 :** le plafond du jour porte sur les **recharges** (argent réel mis dans la journée, tous moyens confondus), 5 000 FCFA par défaut (réglage serveur) ; chacun peut le baisser. Les cadeaux se paient avec les crédits déjà rechargés. La boutique affiche « Prix tout compris, en FCFA ».
- **D-030 :** 1 crédit = 1 FCFA.
- **Google Play dans nos écrans :** aucun logo Google Play ni Google Pay dans nos propres écrans (règles de marque de Google). Sous le bouton « Recharger », une petite ligne grise en texte simple : « Paiement sécurisé par Google Play ». La fenêtre officielle de Google affiche elle-même son logo.

## Compte rendu

- Lot 11 réalisé : portefeuille, plafond, cadeaux, historique et reçus, achats Google Play côté mobile, recharge Mobile Money sur le site, revenus et retraits créateur/régie. Les cadeaux ne génèrent aucun revenu créateur ; ils ne changent ni le score ni le plafond des recharges.
- Prix des cadeaux affichés en FCFA, selon D-029/D-030. Aucun lien de recharge web dans l'application ; aucun logo Google Play dans ses écrans.
- Goldens 390 × 844 générés et ouverts dans les thèmes Nuit et Clair. Écarts visuels : les cartes du portefeuille et de la boutique ajoutent les informations et contrôles du lot (plafond, équivalence FCFA, historique) ; les cadeaux utilisent les visuels préparés du projet ; l'écran revenus n'affiche que cachets et prix de saison, conformément à D-014. Aucun texte manquant ni bannière DEBUG constatés.
- Vérifications : API 229 réussis, 0 échec, `skipped 0` ; Flutter complet réussi (376 réussis, 1 ignoré) ; `flutter analyze` sans diagnostic ; builds régie et recharge réussis.
- Le paiement réel Google Play/FedaPay reste à valider en environnement de test avec les comptes et clés du fondateur. Aucune construction Android lancée.

## Relecture de Claude (6 novembre 2026)

- **Corrigé :** la notification FedaPay attendait un en-tête inventé (`x-arene-fedapay-secret`) que FedaPay n'envoie jamais : aucune recharge Mobile Money n'aurait été créditée. Le serveur vérifie maintenant la vraie signature `X-FEDAPAY-SIGNATURE` (`t=…,s=…`, HMAC-SHA256 de « t.corps brut », 5 minutes de tolérance), sur le corps brut (`rawBody: true` dans `main.ts`). Tests : bonne signature, mauvaise signature, signature expirée, corps modifié.
- **Corrigé :** l'historique affichait « Mobile Money » pour une recharge du site, ce qui révèle la recharge web (D-009) : libellé neutre « Recharge ». Plus jamais de code technique brut (D-041).
- Suites : serveur 229/229 (skipped 0), Flutter 376 (+1 ignoré), analyze propre, régie et site de recharge construits.
- **À faire au grand essai :** clés FedaPay de test dans `.env` ; dans le tableau de bord FedaPay, l'adresse de notification `https://carrache.tail823b96.ts.net/wallet/recharges/fedapay/webhook` (tunnel) ; compte Google Play.
