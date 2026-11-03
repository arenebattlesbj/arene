# B-014 — Envoi des e-mails d’authentification avec Brevo

- **Statut :** À relire
- **Outil :** Copilot
- **Décision du fondateur :** Brevo ; une adresse d’expédition vérifiée est disponible (2 novembre 2026).
- **Dépendances :** B-001 (comptes), F-017 (connexion mobile), F-021 (récupération mobile).
- **Fichiers autorisés :**
  - En lecture/écriture : `apps/api/src/auth/mailer.ts`, `apps/api/src/auth/auth.module.ts`, `apps/api/src/config.ts`.
  - En lecture/écriture : `apps/api/src/auth/auth.service.ts`, `apps/api/src/auth/auth.controller.ts`.
  - En lecture/écriture : `apps/api/src/auth/auth.test.ts`, `apps/api/src/auth/auth.e2e.test.ts` et ajout de `apps/api/src/auth/mailer.test.ts` pour les tests unitaires ciblés.
  - En lecture seule : `apps/api/src/auth/auth.repository.ts`, `apps/api/src/app.module.test.ts`, `apps/api/package.json`.
  - En lecture/écriture : `apps/mobile/lib/features/auth/presentation/password_recovery_screen.dart`, uniquement pour rendre le message cohérent avec la réponse publique neutre.
  - En lecture/écriture : `apps/mobile/test/features/auth/password_recovery_screen_test.dart`, uniquement pour tester le message neutre.
  - En lecture/écriture : `apps/mobile/test/features/auth/goldens/password-recovery.png`, uniquement pour actualiser la référence visuelle après ce changement de texte.
  - En lecture seule : `apps/mobile/lib/features/auth/data/password_recovery_gateway.dart`.
  - En lecture/écriture : `.env.example`, uniquement pour documenter les noms des variables et des valeurs d’exemple non secrètes.
  - En lecture/écriture : cette fiche, uniquement pour son statut et son compte rendu.
  - Tout autre fichier est hors périmètre. Si une correction exige un autre fichier, arrêter et demander.

## Objectif

Remplacer le mailer indisponible en production par un adaptateur Brevo pour livrer les codes d’authentification et de sécurité déjà envoyés par `AuthService`, sans exposer de code, d’adresse ni de secret dans les journaux.

## Contenu attendu

1. Utiliser l’API transactionnelle Brevo via `fetch` natif, sans nouvelle dépendance.
2. Configurer explicitement la clé API, l’adresse d’expédition vérifiée et le nom affiché au moyen de variables d’environnement ; ne jamais inscrire de secret dans le dépôt.
3. Sélectionner le mailer configuré selon l’environnement. Une configuration absente/incomplète ne doit jamais simuler un envoi : conserver l’erreur explicite de service indisponible. Le mailer console ne doit être utilisé qu’en développement/test sans configuration Brevo.
4. Rédiger des messages français transactionnels adaptés aux usages d’authentification existants (inscription, récupération, double vérification, sécurité, changement d’adresse, suppression), en envoyant le code uniquement au destinataire concerné.
5. Traiter les erreurs HTTP, réseau et délai d’attente du fournisseur avec des erreurs explicites non sensibles ; ne pas journaliser ni propager de corps fournisseur susceptible de contenir données personnelles ou secrets.
6. Documenter les variables sans valeur réelle dans `.env.example`.

## Critères d’acceptation

- Les demandes d’inscription, récupération du mot de passe, 2FA et autres codes déjà orchestrées par `AuthService` utilisent Brevo en environnement configuré.
- En l’absence de configuration, aucun code n’est déclaré envoyé. Les flux autres que la demande de récupération renvoient l’erreur de service appropriée.
- La route « mot de passe oublié » garde sa réponse 202 et son texte neutre même en cas d’échec e-mail, afin de ne pas révéler l’existence d’un compte ; l’échec est signalé côté serveur sans donnée personnelle. L’interface ne promet pas que l’e-mail a été effectivement délivré.
- Les tests unitaires simulent `fetch`, vérifient l’URL, les en-têtes non secrets dans les assertions, le destinataire, le sujet/contenu et les erreurs fournisseur sans réseau réel.
- Les tests de sélection de configuration couvrent développement/test/production, configuration complète et incomplète.
- Aucun secret, code de test réel ni adresse personnelle n’est ajouté aux fichiers ou aux journaux.
- Aucune migration, route API, modification de contrat, dépendance ou changement du comportement de validation des comptes.

## Garde-fous

- Ne pas appeler Brevo, envoyer d’e-mail ou demander au fondateur de coller la clé API dans la conversation.
- La clé Brevo sera configurée localement par le fondateur via `BREVO_API_KEY`; valeurs d’expédition via `BREVO_SENDER_EMAIL` et `BREVO_SENDER_NAME`.
- Ne jamais journaliser le code, la clé API, le corps de la requête/réponse, ni des détails d’adresse.
- Ne pas modifier le `.env` local, les configurations de déploiement, ni un fichier non listé.
- Pas de commande Git en écriture. Lancer uniquement les tests API ciblés nécessaires ; aucune suite de tests lourde combinée à une construction Android.

## Vérification

- Tests Node ciblés de `mailer.ts` et de la sélection du fournisseur avec `fetch` simulé.
- `pnpm --filter @arene/api typecheck` et les tests API ciblés correspondants, si les dépendances sont déjà disponibles.
- Ne lancer aucun appel réseau fournisseur ni test de délivrabilité ; la délivrabilité réelle sera validée séparément par le fondateur après configuration locale.

## Compte rendu

Adaptateur Brevo natif et sélection par configuration implémentés ; les envois d’authentification configurés utilisent l’API transactionnelle. Les erreurs fournisseur restent génériques et ne contiennent ni données fournisseur ni secrets. Pour la récupération, l’API conserve la réponse 202 et le même message public en cas d’adresse inconnue ou d’échec Brevo ; la panne est signalée côté serveur sans détail sensible. L’écran mobile n’affirme plus qu’un code a été livré.

Fichiers modifiés : `.env.example`, `apps/api/src/auth/auth.module.ts`, `apps/api/src/auth/auth.test.ts`, `apps/api/src/auth/auth.controller.ts`, `apps/api/src/auth/auth.e2e.test.ts`, `apps/api/src/auth/auth.service.ts`, `apps/api/src/auth/mailer.ts`, ajout de `apps/api/src/auth/mailer.test.ts`, `apps/api/src/config.ts`, `apps/mobile/lib/features/auth/presentation/password_recovery_screen.dart`, `apps/mobile/test/features/auth/password_recovery_screen_test.dart` et son golden `apps/mobile/test/features/auth/goldens/password-recovery.png`.

Vérifications exécutées :
- `pnpm --filter @arene/api typecheck` : réussi.
- `pnpm --filter @arene/api test -- auth.e2e.test.ts` : compilation réussie ; 97 tests passés, aucun échec. Les scénarios PostgreSQL, dont l’E2E de récupération, ne sont pas exécutés car `DATABASE_URL_TEST` est absent.
- `pnpm --filter @arene/api build && pnpm --filter @arene/api exec node --test dist/auth/auth.test.js` : compilation et 10 tests ciblés réussis.
- `cd apps/mobile && flutter test --concurrency=1 --update-goldens test/features/auth/password_recovery_screen_test.dart` : 3 tests réussis et golden actualisé.

Avertissements et limites : Flutter signale le plugin macOS manquant préexistant `facebook_auth_desktop`. Aucun appel Brevo réel ni test de délivrabilité n’a été effectué ; le fondateur devra configurer les variables localement puis valider la livraison. La vérification PostgreSQL de l’égalité exacte des réponses reste à rejouer avec `DATABASE_URL_TEST`.
