# L-012 — Lot 12 : mon compte et l'aide

- **Statut :** Relu par Claude (6 novembre 2026), grand essai du fondateur.
- **Outil :** Copilot
- **Plan :** lot 12 de [docs/plan-par-lots.md](../docs/plan-par-lots.md). Le but : que chacun garde la main sur son compte et trouve de l'aide, et que l'application remplisse les obligations de Google Play.
- **Maquettes à reproduire à la lettre**, dans `__Maquette__/ecrans/`, dans les deux thèmes (D-042) : `o2-11-parametres.png` (paramètres et sécurité), `o3-07-centre-aide.png` (centre d'aide), `p1-02-connexion.png` (le bouton Facebook).
- **Fichiers autorisés :**
  - `apps/mobile/` (sauf `*.g.dart` et la liste `packaging.jniLibs.excludes` d'`android/app/build.gradle.kts`) ;
  - le client généré, **seulement** par `pnpm --filter @arene/api openapi:generate` ;
  - `apps/api/src/auth/`, `apps/api/src/profiles/`, `apps/api/src/moderation/`, `apps/api/src/notifications/`, `apps/api/src/wallet/` (point 12.7 seulement), un nouveau module `apps/api/src/support/`, et leurs tests ;
  - `apps/recharge/` (point 12.7 seulement) ;
  - **la régie, seulement** une page `apps/regie/src/app/aide/` (les messages reçus) ;
  - une migration si elle est indispensable.

  Interdit : `packages/contracts`, les règles du produit, Git en écriture, les constructions Android, toute clé ou secret dans le code.
- **À lire d'abord :** D-028 (e-mail, Facebook ou Google ; téléphone facultatif), D-009, D-029, D-041, D-042, D-044, et les règles des goldens d'[AGENTS.md](../AGENTS.md).
- **Tests serveur toujours avec la base** (`skipped 0` attendu) :
  `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test`

## Ce qui existe déjà côté serveur

`/auth` : inscription, connexion, vérification, `email/demander` et `email/confirmer` (changer d'e-mail), `mot-de-passe` (changer), `mot-de-passe-oublie`, `nouveau-mot-de-passe`, `telephone`, `deux-etapes`, `appareils` (liste et déconnexion), `alertes` (« ce n'était pas moi »), `comptes-lies/:provider`, `facebook`, `google`, `suppression/code`, `compte` (supprimer), `restaurer`, `deconnexion`. **Rien pour l'aide** (pas de module de messages). Les écrans des paramètres affichent encore des « Bientôt ».

Vérifie chaque route, complète ce qui manque, et ajoute un test pour chaque règle ci-dessous.

## 12.1 — Changer e-mail, téléphone, mot de passe (o2-11)

- **E-mail :** nouvelle adresse, code envoyé à la nouvelle adresse, confirmation ; l'ancienne reçoit une alerte. Les e-mails jetables sont refusés.
- **Téléphone :** facultatif (D-028) ; l'ajouter, le changer, le retirer. Il sert aussi à la recharge (12.7) : unique par compte.
- **Mot de passe :** l'ancien, puis le nouveau deux fois ; les autres appareils sont déconnectés.
- Messages humains à chaque étape, jamais de message technique (D-041).

## 12.2 — Double vérification et appareils connectés (o2-11)

- **Double vérification** (`deux-etapes`) : l'activer ou la couper, avec un code envoyé par e-mail à la connexion sur un nouvel appareil.
- **Appareils connectés :** la liste (modèle, ville approximative, dernière activité, « cet appareil »), « Déconnecter » un appareil, « Déconnecter tous les autres ».
- **Alertes :** « Nouvelle connexion sur un Tecno à Cotonou. Ce n'était pas toi ? » ; « Ce n'était pas moi » déconnecte cet appareil et propose de changer le mot de passe.

## 12.3 — Confidentialité et mode économie de données (o2-11)

- **Confidentialité :** compte public ou privé (un compte privé valide ses abonnés), qui peut me défier, qui peut commenter, ma présence dans le générique de saison (oui par défaut, on peut la retirer).
- **Mode économie de données :** vidéos en qualité réduite et sans lecture automatique sur les données mobiles, images allégées. Activé automatiquement sur les données mobiles si la personne le choisit. Le direct reste regardable en qualité réduite.
- Les choix sont gardés sur le serveur (et suivent le compte d'un téléphone à l'autre).

## 12.4 — Le centre d'aide (o3-07)

- **Questions fréquentes**, comme `o3-07` : comment voter, comment marche le verdict de 21 h, le flair, les cadeaux (jamais de vote payant), recharger (Google Play seulement dans l'application, D-009), devenir créateur, signaler et bloquer. Textes simples, en français, avec une recherche.
- **Contacter l'équipe :** un formulaire (sujet, message, capture d'écran facultative). Le message part vraiment au serveur (nouveau module `support/`) ; la personne reçoit « Merci, on te répond sous 48 h » et voit ses messages et nos réponses dans l'application.
- **Régie :** la page `aide/` liste les messages reçus et permet de répondre ; la réponse arrive en notification.
- **Signaler un problème** renvoie au signalement du lot 8.

## 12.5 — Supprimer son compte (o2-11)

- **Obligation de Google Play :** la suppression doit être possible depuis l'application, et aussi depuis une page web.
- Parcours : explication de ce qui est supprimé et de ce qui est gardé (le journal comptable est conservé pour la loi, sans nom), code envoyé par e-mail (`suppression/code`), confirmation, puis **30 jours pour changer d'avis** (`restaurer`) avant la suppression définitive.
- Le solde de crédits restant est affiché avant la confirmation (il est perdu).
- **Une page web** pour la même demande (exigée par Google Play) : dans `apps/recharge/` (une page `/supprimer-mon-compte`), avec e-mail et code.

## 12.6 — Continuer avec Facebook (p1-02), reporté du lot 1

- Le bouton « Continuer avec Facebook » de `p1-02`, avec le paquet officiel `flutter_facebook_auth`, branché sur `POST /auth/facebook`. Les identifiants Facebook viennent de `.local/facebook.env` à la construction (déjà prévu dans `scripts/construire-apk.sh`) ; sans eux, le bouton n'apparaît pas.
- Lier et délier Facebook et Google depuis les paramètres (`comptes-lies`).
- **Le fondateur doit créer l'application Facebook** (Claude le guidera) ; sans elle, ce point est codé et testé avec un Facebook simulé.

## 12.7 — Les trois retouches de l'argent (notées pendant l'essai FedaPay du 6 novembre)

1. **Vérification de secours des recharges :** toutes les minutes, le serveur demande lui-même à FedaPay l'état des recharges encore « en attente » de moins de 24 heures, et crédite celles qui sont approuvées (même vérification que pour la notification : montant, état, identifiant, une seule fois). Une recharge payée ne doit jamais être perdue si une notification se perd. Tests avec FedaPay simulé.
2. **Plusieurs packs** sur le site de recharge : 500, 1 000, 2 000 et 5 000 crédits (5 000 = plafond du jour, D-029), avec le pack choisi bien visible.
3. **« Prix tout compris » (D-029) :** les frais de FedaPay ne doivent pas être ajoutés au client. Vérifie dans la documentation de FedaPay le réglage qui met les frais à la charge du marchand, applique-le à la création de la transaction s'il existe par l'API, et sinon note dans le compte rendu le réglage que le fondateur doit faire dans son tableau de bord.

## Critères d'acceptation (à la fin du lot)

- Suites serveur (avec la base, `skipped 0`) et Flutter **complètes** vertes ; `flutter analyze` sans diagnostic ; régie et `apps/recharge` construites.
- Plus aucun « Bientôt » dans les paramètres et le centre d'aide.
- Goldens, dans les deux thèmes, selon les règles d'AGENTS.md : `parametres`, `changer-email`, `appareils`, `confidentialite`, `economie-donnees`, `centre-aide`, `contacter`, `supprimer-compte`, `connexion-facebook`.
- Compare chaque golden à sa maquette et liste les écarts. Compte rendu court dans cette fiche, statut « À relire ».

## Essai du fondateur (dans le grand essai)

1. Changer son e-mail, puis son mot de passe : les autres appareils sont déconnectés.
2. Activer la double vérification, puis se connecter sur l'émulateur : le code arrive.
3. Voir ses appareils et en déconnecter un.
4. Passer en mode économie de données : les vidéos ne se lancent plus seules.
5. Envoyer un message à l'équipe ; Claude répond depuis la régie ; la réponse arrive.
6. Demander la suppression d'un compte, puis le restaurer.
7. Continuer avec Facebook (si l'application Facebook est créée).
8. Recharge : choisir un pack de 2 000 ; vérifier qu'aucun frais n'est ajouté.

## Compte rendu

Retouches de relecture effectuées : test du choix d’apparence corrigé en faisant défiler sa zone avant le toucher ; page régie `/aide` présente pour lire les demandes et répondre ; goldens des six écrans de compte générés en Nuit et Clair, et golden Facebook généré en Nuit. La connexion reste sombre conformément à D-042.

Vérifications exécutées :
- `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test` → OK (`skipped 0`)
- `cd apps/mobile && flutter analyze` → OK
- `cd apps/mobile && flutter test --concurrency=1` → OK (389 passés, 1 ignoré)
- `cd apps/mobile && flutter test --concurrency=1 test/router_test.dart --plain-name 'le choix Apparence applique le thème immédiatement'` → OK
- `pnpm --filter @arene/regie build` → OK
- `pnpm --filter @arene/recharge build` → OK

Résultat serveur : 233 tests réussis, 0 échec, `skipped 0`. La page `/aide` est incluse dans le build régie.

Écarts visuels observés : les planches paramètres et aide montrent un cadre de téléphone et une navigation de marque absents des captures des sous-écrans ; « Contacter » montre la fenêtre sur la page d’aide plutôt que la planche complète. La connexion reprend le formulaire mais pas le cadre illustratif ni le menu supérieur. Aucun golden Clair pour la connexion, conformément à D-042.

## Relecture de Claude (6 novembre 2026)

Serveur 233/233 (skipped 0), analyze propre. **Mais :**
1. **Un test Flutter rouge** que la suite ciblée n'a pas vu : `test/router_test.dart` « le choix Apparence applique le thème immédiatement ». Lance toujours la suite **complète** (`flutter test --concurrency=1`).
2. **La page régie `aide/` manque** : le serveur a `regie/support/messages` (liste et réponse), mais aucune page dans `apps/regie/src/app/aide/` pour lire et répondre.
3. **7 goldens demandés manquent** : `changer-email`, `appareils`, `confidentialite`, `economie-donnees`, `contacter`, `supprimer-compte`, `connexion-facebook` (deux thèmes). Génère-les, ouvre-les à côté de `o2-11`, `o3-07` et `p1-02`, liste les écarts.
4. Le compte rendu dit « Lot 12 validé » : seul le fondateur valide. Écris « À relire ».
