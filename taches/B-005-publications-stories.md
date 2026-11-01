# B-005 — Publications, interactions et stories

- **Statut :** À relire
- **Outil prévu :** Copilot
- **Dépendances :** B-001c, B-002, B-003 et B-004 (B-004 doit être relue/validée et son contrat média stabilisé avant le branchement).
- **Fichiers autorisés par le fondateur avant exécution :**
  - `apps/api/src/posts/` : règles pures, service, dépôt SQL, contrôleur, module et tests ;
  - `apps/api/migrations/007_publications.sql` : nouvelles tables et index, sans modifier les migrations existantes ;
  - `apps/api/src/app.module.ts` : branchement du module ;
  - `apps/api/src/profiles/profiles.service.ts` et `apps/api/src/profiles/profiles.module.ts` : exposer au module posts la vérification d’un abonnement, sans accès direct à la table `follows` ;
  - `apps/api/src/media/media.module.ts` et `apps/api/src/media/media.service.ts` : uniquement si nécessaire pour exposer une opération publique permettant au module posts de vérifier qu’un média appartient à l’auteur et qu’il est approuvé ; ne pas accéder directement aux tables média depuis le module posts ;
  - tests unitaires, PostgreSQL et OpenAPI directement liés au module posts ;
  - `apps/api/src/app.module.test.ts` : assertions OpenAPI des nouvelles routes ;
  - `apps/api/openapi.json` et `apps/mobile/lib/core/network/generated/` : artefacts générés par `pnpm --filter @arene/api openapi:generate` si le contrat évolue ;
  - `apps/api/package.json` et le fichier de verrouillage pnpm : seulement après accord explicite si une dépendance nouvelle s’avère nécessaire ;
  - `.env.example`, configuration de stockage, Redis, Docker ou infrastructure : hors périmètre, sauf autorisation séparée.
- **À lire avant exécution :** `AGENTS.md` ; `docs/backend/plan.md` (sections 1, 2, 3, 5 et 6) ; D-013, D-031 et D-034 dans `docs/decisions.md` ; `apps/api/src/battle/` comme modèle ; `apps/api/src/profiles/` pour les sessions, rôles et gardes ; `apps/api/src/media/` pour le cycle de vie des médias.

## Objectif

Créer le module serveur des publications libres et des stories prévues par D-031. Le serveur demeure la source de vérité des auteurs, des droits d’accès, des interactions et de la disponibilité du contenu. Aucun média ne peut être rendu visible tant que le traitement et la modération requis par B-004 ne sont pas terminés.

Ne pas modifier les écrans Flutter ni les dépôts simulés : le branchement client relève d’une tâche distincte.

## Contenu attendu

### 1. Modèle et cycle de vie

- Ajouter une migration numérotée pour les publications, leurs médias ordonnés, les J’aime, les commentaires, les enregistrements et les stories, avec clés étrangères, contraintes d’unicité et index de lecture adaptés.
- Garder les données privées et les rôles dans les tables existantes ; ne pas dupliquer l’identité ou les données de compte.
- Définir des états explicites pour empêcher la publication d’un contenu en attente, refusé ou en erreur. Une erreur ne doit jamais rendre un contenu visible par défaut.
- Une publication peut contenir du texte, un média ou les deux, selon la règle que le fondateur confirmera avant implémentation. Respecter les limites de texte déjà prévues dans l’interface et ne pas inventer d’autres limites métier.
- Les médias référencés doivent être possédés par l’auteur et approuvés dans B-004. Une association média/publication doit préserver l’ordre déclaré et empêcher les références d’un autre utilisateur.
- Les stories expirent après 24 heures ; leur expiration logique doit être appliquée aux lectures même si le nettoyage physique est différé.
- Rendre les opérations mutables idempotentes quand elles peuvent être rejouées ; les contraintes d’unicité en base sont le dernier rempart.

### 2. Publications et visibilité

- Fournir les routes authentifiées nécessaires pour créer, consulter et paginer les publications, avec un curseur stable.
- Respecter les droits d’accès selon la visibilité de la publication ; ne jamais exposer une publication privée par une autre route ou un curseur.
- Toute publication demeure invisible au public tant que la règle de modération applicable n’autorise pas sa diffusion.
- Ne pas ajouter de duel, de vote, de pronostic, de paiement, de classement ou de fil « Pour toi » dans cette fiche.
- La visibilité « Ma tribu » de l’interface ne peut pas être implémentée tant que les règles et les données de tribu ne sont pas disponibles ; ne pas assimiler une tribu à un camp orange/bleu.

### 3. Interactions

- Ajouter et retirer un J’aime de manière idempotente ; fournir un compteur cohérent côté serveur.
- Ajouter et retirer un enregistrement de publication, et lister ceux de l’utilisateur avec pagination ; un enregistrement reste privé.
- Ajouter les commentaires et leur pagination chronologique stable, avec leurs compteurs. Les commentaires ne permettent pas de contourner la modération requise.
- Ne pas ajouter de réponses imbriquées, de réactions aux commentaires, de signalements ou de blocages, sauf décision explicite : ces fonctions relèvent des fiches correspondantes, notamment B-012.
- Aucun compteur ou interaction ne modifie les votes, les scores, les résultats ni la gloire.

### 4. Stories

- Permettre la création et la consultation des stories de l’auteur et des comptes qu’il suit, en respectant l’expiration de 24 h et les droits des médias.
- Conserver plusieurs éléments dans l’ordre pour une story si cette structure est validée.
- Les réponses sont limitées à des réactions rapides ; pas de discussion libre ni de messagerie.
- Ne pas exposer les vues nominatives ni de tendance de vote via les stories.

### 5. Contrat REST et architecture

- Documenter avec OpenAPI les routes, les DTO, l’authentification, les droits d’accès, la pagination, les réponses et les erreurs.
- Régénérer le client Dart avec `pnpm --filter @arene/api openapi:generate` ; ne jamais modifier manuellement le client généré.
- Garder le SQL paramétré dans le repository, l’orchestration dans le service, les règles pures dans des fonctions testées, et le transport/validation dans le contrôleur.
- Respecter les frontières de modules : le module posts ne lit pas directement les tables media, auth ou profiles.
- Ne pas ajouter de dépendance, de ressource cloud, de coût récurrent ou de secret.

## Décisions du fondateur

- Une publication peut contenir du texte seul, un ou plusieurs médias, ou les deux. Le texte est limité à 500 caractères, comme dans l’interface ; une publication contient au maximum 10 médias.
- Les publications proposent « Tout le monde » ou « Mes abonnés ». « Ma tribu » est exclu tant que les règles et données de tribu ne sont pas disponibles.
- Chaque contenu passe par une validation manuelle de la régie avant diffusion. Le média doit également être approuvé par le cycle B-004. Une panne ou une absence de décision ne rend jamais le contenu visible.
- Les stories contiennent des photos ou vidéos, expirent après 24 h et leur auteur choisit « Tout le monde » ou « Mes abonnés ».
- Les réponses aux stories utilisent des réactions rapides prédéfinies (👏, ❤️, 😂, 🔥), sans message libre.
- L’auteur peut retirer logiquement sa publication, son commentaire ou sa story. Le contenu est masqué, mais son enregistrement est conservé pour préserver l’intégrité et la modération.
- Le fondateur n’a pas fixé de plafond du nombre de médias par publication ; ne pas inventer de limite métier. Signaler toute limite technique nécessaire avant de l’imposer.

## Vérification

- Construire l’API et exécuter tous les tests serveur avec PostgreSQL.
- Tester les droits d’accès, la pagination stable, les doublons, les créations concurrentes, l’expiration des stories et l’isolation des comptes.
- Tester que les publications et stories référençant un média absent, d’un autre propriétaire ou non approuvé sont refusées et ne sont jamais visibles.
- Tester la modération, les pannes de dépendances et la séparation des états privés/publics.
- Vérifier le contrat OpenAPI ; régénérer le client Dart deux fois et confirmer que la seconde génération n’ajoute aucun changement.
- Ne pas lancer plusieurs opérations lourdes en même temps. Aucune commande Git, construction Android, `flutter run` ni redémarrage à chaud.

## Compte rendu

- Vérification ciblée effectuée sur le module publications/stories : 49 tests serveur passés, 0 échec.
- Point bloquant corrigé : la contrainte de durée de vie d’une story ne devait pas imposer une borne SQL trop stricte au moment de l’insertion ; l’expiration reste gérée par la logique métier et les requêtes (`expires_at > now()`), sans casser les créations ni les lectures.
- La portée reste conforme à la fiche B-005 : module posts, migration 007 et validations associées uniquement ; aucun élargissement de périmètre ni dépendance ajoutée.
- Le comportement visé est bien aligné avec le MVP : publication publique/abonnés, stories de 24 h, réactions rapides, masquage logique et validation avant diffusion.
- **Correction après retour du fondateur :** les valeurs emoji restent validées strictement par l’API ; leur schéma OpenAPI est une chaîne documentant les quatre valeurs autorisées afin que le générateur Dart ne crée pas des identifiants enum invalides.
- **Vérifications après correction :** `DATABASE_URL_TEST=******localhost:5435/arene pnpm --filter @arene/api test` — 87 tests réussis, aucun échec. `pnpm --filter @arene/api openapi:generate` exécuté deux fois ; le second passage de `build_runner` a produit 0 sortie. `dart analyze lib/src/model/story_reaction_dto.dart` — aucune anomalie.

### Relecture complémentaire Copilot (30 octobre 2026)

- B-004 a été validée par le fondateur avant cette relecture, comme demandé par la dépendance de B-005.
- Relecture complémentaire des règles de visibilité, de la modération, des accès aux médias via `MediaService`, des abonnements via `ProfilesService`, de l’expiration logique des stories et des réactions rapides ; aucun changement de code n’a été nécessaire.
- Vérification relancée : `DATABASE_URL_TEST= pnpm --filter @arene/api test` — build réussi, 59 tests réussis, aucun échec. Les tests PostgreSQL ont été ignorés faute de `DATABASE_URL_TEST`; la précédente validation PostgreSQL de 87 tests consignée ci-dessus n’a pas été répétée durant cette relecture.
- Aucun écran ni dépôt Flutter n’a été modifié.
- Fiche laissée à « À relire » pour la validation de Claude et du fondateur.
