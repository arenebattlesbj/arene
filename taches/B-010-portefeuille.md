# B-010 — Portefeuille, paiements et cadeaux

- **Statut :** À relire
- **Outil prévu :** Copilot
- **Dépendances :** B-001c, B-003, B-006, B-007, B-008 et B-009 ; le compte vérifié, les cadeaux des directs et le verdict sans influence de l'argent doivent être en place.
- **Fichiers proposés pour autorisation avant exécution :**
  - `apps/api/src/wallet/` : règles pures, service, repository, contrôleur/module et tests du portefeuille, des paiements et des cadeaux ;
  - `apps/api/migrations/014_wallet.sql` : comptes ou soldes, journal comptable append-only, opérations idempotentes, achats et cadeaux envoyés ;
  - `apps/api/src/app.module.ts` et `apps/api/src/app.module.test.ts` : branchement du module et vérification OpenAPI ;
  - `apps/api/src/config.ts` et `.env.example` : noms et lecture des réglages des fournisseurs ; aucun secret ni valeur sensible dans le dépôt ;
  - `apps/api/src/battle/battles.service.ts` et `apps/api/src/battle/battle.repository.ts` : intégration transactionnelle strictement nécessaire pour confirmer un cadeau et appliquer son énergie au direct, sans modifier le score ni le verdict ;
  - `apps/api/src/battle/battles.e2e.test.ts` et tests wallet : couverture PostgreSQL des intégrations, des paiements idempotents et des cadeaux ;
  - artefacts API générés par les commandes du projet si le contrat REST évolue ;
  - aucun écran Flutter, aucun faux dépôt mobile, aucune régie, aucun changement des décisions D-xxx, aucune modification du calcul de vote ou de résultat, aucune dépendance nouvelle sans accord explicite.
- **À lire avant exécution :** `AGENTS.md` ; `docs/backend/plan.md` (sections 1, 2, 3, 5, 6 et 7) ; D-007, D-009, D-012, D-013, D-014, D-015, D-029, D-030 et D-034 dans `docs/decisions.md` ; les contrats actuels du portefeuille dans `apps/mobile/lib/features/shop/domain/` ; le catalogue dans `apps/mobile/lib/features/shop/domain/gift_catalog.dart` ; les opérations publiques des modules `auth` et `battle` ; `taches/B-006-duels-et-fil.md` et `taches/B-007-verdict.md`.

## Objectif

Créer le portefeuille serveur comme source unique de vérité pour le solde de crédits, l'historique, les recharges et les cadeaux. Un crédit vaut toujours un FCFA. Aucun paiement ne peut acheter un vote, un pronostic, une gloire ou une influence sur le résultat.

## Questions à confirmer avant l'implémentation

- **Confirmé par le fondateur :** plafond journalier fixé à 5 000 FCFA.
- **Confirmé par le fondateur :** exclure le cadeau gratuit sponsorisé « Applaudissements » de B-010.
- **Reporté par le fondateur :** choix FedaPay/KkiaPay et branchement Mobile Money. Ne pas intégrer ni simuler un fournisseur de production ; consigner ce parcours comme restant à faire.
- Les clés et identifiants réels des fournisseurs doivent être fournis par le fondateur hors du dépôt. Un test réel de paiement et la validation juridique de la recharge web sont des prérequis au lancement public, pas à l'écriture des tests avec fournisseurs simulés.

Ne pas coder les comportements reportés sur une hypothèse.

## Contenu attendu

### 1. Solde, journal et reçus

- Conserver les montants en entiers ; appliquer partout D-030 : 1 crédit = 1 FCFA, sans bonus de crédits, retrait, transfert entre utilisateurs ni conversion flottante.
- Tenir un journal comptable append-only. Toute correction ou annulation est une écriture compensatoire traçable, jamais une modification ou suppression de l'historique.
- Le serveur calcule le solde à partir d'écritures validées ; aucune valeur de solde, de prix ou de crédit fournie par le client n'est une source d'autorité.
- Fournir la consultation authentifiée du solde, de l'historique paginé et des reçus, avec les erreurs et schémas documentés en OpenAPI.
- Une transaction du journal possède un identifiant/reçu stable et sa devise ou unité est explicite. Le solde ne peut jamais devenir négatif.

### 2. Recharges et paiements

- Implémenter les deux parcours de D-009 : achat de packs dans l'application par Google Play, et recharge Mobile Money sur le parcours web retenu. Les deux alimentent le même journal et le même solde.
- Créditer uniquement après vérification serveur auprès du fournisseur. Ne jamais faire confiance à une confirmation du client, à une capture d'écran, à un retour navigateur ou à une notification non authentifiée.
- Traiter les notifications fournisseur de manière authentifiée, idempotente et sûre en cas de doublons, d'ordre différent, de délai ou de reprise après redémarrage. Une référence de transaction fournisseur ne peut être créditée qu'une fois.
- Enregistrer les états nécessaires du paiement ; un paiement en attente, refusé ou expiré ne crédite rien. Une annulation ou un remboursement confirmé produit une écriture compensatoire, sans effacer l'écriture d'origine.
- Garantir l'idempotence des demandes : la même clé et les mêmes paramètres rendent le même résultat ; la réutilisation de la clé avec des paramètres différents est refusée.
- Le plafond journalier porte sur le montant effectivement rechargé, tous fournisseurs confondus, selon le jour civil béninois. Le contrôle doit être atomique face aux recharges concurrentes. Appliquer le montant confirmé par le fondateur avant de l'activer ; ne pas supposer que la valeur provisoire de 5 000 FCFA est définitive.
- Pour la recharge web, ne collecter que les informations nécessaires au fournisseur et au rattachement au compte. Le numéro de téléphone reste facultatif pour le compte conformément à D-028.
- Ne jamais exposer dans l'application un lien, bouton, message ou incitation vers la recharge web. Le backend ne crée pas de parcours permettant de contourner les règles de facturation Google Play.
- Les paramètres et secrets des fournisseurs viennent de l'environnement ; ils ne sont ni journalisés ni retournés par l'API.

### 3. Cadeaux

- Le serveur détient le catalogue tarifaire utilisé pour valider un achat ; le client transmet un identifiant de cadeau, jamais un prix ou un gain d'énergie faisant autorité.
- Débiter les crédits, inscrire le cadeau et appliquer son effet d'énergie dans une transaction cohérente, via les opérations publiques de `battle` sur le même contexte transactionnel.
- Vérifier l'identité authentifiée, l'existence du cadeau, le solde suffisant, la bataille active, le camp choisi et l'idempotence avant de confirmer l'envoi.
- Les cadeaux payants et gratuits ne modifient jamais les votes, les points, le gagnant, le verdict, les pronostics ou les récompenses de gloire. Leur effet se limite au soutien et à l'énergie prévus par D-012.
- Toute opération de cadeau payant est idempotente : un retry ne débite et ne diffuse pas une seconde fois.
- N'implémenter le cadeau gratuit sponsorisé qu'après confirmation de son périmètre et de ses règles par le fondateur.
- Ne pas inclure les revenus ou reversements aux créateurs : D-014 les réserve à une décision ultérieure et à l'avis du juriste.

### 4. Frontières et accès

- Garder les règles monétaires dans `wallet`, les écritures SQL dans son repository et la validation fournisseur dans des adaptateurs séparés ; ne pas ajouter de dépendance sans autorisation.
- Toute opération composée (créditer une recharge, débiter un cadeau et appliquer l'énergie) est atomique en base ; les appels publics aux autres modules participent à la transaction fournie et ne la valident pas eux-mêmes.
- Protéger les routes par l'authentification existante ; une personne ne consulte et ne dépense que son propre solde. Les webhooks ne s'appuient pas sur une identité client.
- Ne pas stocker de données de carte bancaire ni de secret de fournisseur dans la base.
- Ne pas modifier les écrans, modèles ou dépôts simulés Flutter. Ils définissent les contrats à satisfaire, mais leur remplacement relève d'une fiche front ultérieure.

## Vérification

- Construire l'API et exécuter les tests serveur avec PostgreSQL.
- Tester les soldes entiers, les dépenses concurrentes, l'insuffisance de solde, l'absence de solde négatif, l'historique append-only et les écritures compensatoires.
- Tester les paiements non vérifiés, refusés et en attente sans crédit, les paiements confirmés, les notifications répétées ou désordonnées, les reprises et l'idempotence par référence fournisseur.
- Tester la limite journalière avec plusieurs fournisseurs et des demandes concurrentes, y compris au changement du jour béninois.
- Tester que cadeaux et recharges n'altèrent jamais les votes, l'énergie des points, les pronostics ou le résultat officiel ; vérifier l'effet énergie seulement pour un cadeau confirmé.
- Tester les permissions, reçus, pagination, validations, webhooks et erreurs OpenAPI ; vérifier que les secrets n'apparaissent pas dans les réponses et journaux.
- Utiliser des fournisseurs simulés pour la suite automatisée ; ne pas prétendre avoir vérifié un paiement réel sans l'avoir effectué.
- Ne pas lancer plusieurs opérations lourdes en même temps. Aucune commande Git, construction Android, `flutter run` ni redémarrage à chaud.

## Compte rendu

- Portefeuille serveur livré : solde et journal append-only, historique paginé, achats de cadeaux en inventaire, recharge Google Play vérifiée côté serveur et contrôle atomique du plafond de 5 000 FCFA au jour béninois.
- Le fondateur a confirmé l’exclusion du cadeau gratuit « Applaudissements » et le report du choix FedaPay/KkiaPay ; aucun parcours Mobile Money ni fournisseur simulé n’a été ajouté.
- Le fondateur a réservé à B-011 l’envoi des cadeaux de l’inventaire pendant un direct. B-010 ne débite donc pas l’inventaire pour une bataille et n’applique aucun effet d’énergie ; le moteur `battle` reste inchangé.
- Les routes du portefeuille, leurs schémas de requête et de réponse, l’authentification et les erreurs HTTP sont décrits et testés dans OpenAPI.
- Vérifications : `pnpm --filter @arene/api build` réussi ; `DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test` réussi (**132 tests, 0 échec**).
- Aucun paiement Google Play réel n’a été effectué : l’identifiant produit et les identifiants du compte de service doivent être fournis hors du dépôt avant cette vérification.
- À prévoir avant lancement public : fournisseur Mobile Money et avis juridique sur la recharge web ; configuration et test réel Google Play ; intégration transactionnelle d’envoi d’un cadeau depuis l’inventaire en B-011.
