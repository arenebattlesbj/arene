# F-022 — Retours honnêtes des actions mobiles non branchées

- **Statut :** À relire
- **Outil :** Copilot
- **Dépendances :** A-002 (audit du branchement mobile)
- **Fichiers autorisés :**
  - En lecture/écriture : `apps/mobile/lib/features/help/presentation/help_page.dart`.
  - En lecture/écriture : `apps/mobile/lib/features/posts/presentation/post_pages.dart`.
  - En lecture/écriture : `apps/mobile/lib/features/settings/presentation/security_pages.dart`.
  - En lecture/écriture : les tests mobiles directement liés à ces trois écrans, dans `apps/mobile/test/`. Ajouter un test ciblé si aucun n’existe.
  - En lecture seule : les autres fichiers mobiles nécessaires pour comprendre les widgets, composants et conventions de test déjà employés.
  - En lecture/écriture : cette fiche, uniquement pour son statut et son compte rendu.
  - Tout autre fichier est hors périmètre. Si une correction exige un autre fichier ou un endpoint serveur, arrêter et demander.

## Objectif

Supprimer les confirmations qui laissent croire qu’une action a été enregistrée alors qu’elle ne quitte pas l’appareil. Les parcours restent explicitement indisponibles ou locaux jusqu’à leur véritable branchement serveur ; ne pas inventer d’API ni de lien de partage.

## Actions concernées

1. **Signalement depuis l’aide :** le formulaire ne doit plus annoncer « Signalement envoyé » ni une réussite équivalente sans transmission serveur. Indiquer clairement que l’envoi n’est pas encore disponible, ou retirer l’action de soumission si c’est le choix le plus cohérent avec les composants existants.
2. **Copie/partage d’une publication :** ne pas afficher « Lien copié » si aucun lien n’a été copié. N’implémenter une copie réelle que si un lien de publication valide est déjà disponible dans le parcours ; sinon, indiquer clairement que le partage n’est pas encore disponible.
3. **Sécurité du compte :** aucun changement d’e-mail/téléphone/mot de passe, lien de fournisseur, appareil, 2FA ou suppression de compte simulé ne doit afficher un statut de réussite serveur (« vérifié », « envoyé », « déconnecté », « restauré » ou équivalent). Présenter ces actions comme non disponibles tant qu’elles ne sont pas reliées à une API.

## Critères d’acceptation

- Une action non branchée ne donne jamais l’impression d’avoir été exécutée ou enregistrée côté serveur.
- Le texte explique explicitement, en français, si l’action est indisponible ou reste locale ; aucun faux succès ni fausse erreur réseau.
- Les confirmations des fonctions déjà réellement branchées ne sont pas modifiées.
- Les règles métier, les endpoints et les données ne sont pas changés ; aucune requête API, paiement ou vote réel n’est effectué.
- Des tests ciblés vérifient les retours visibles et empêchent le retour des faux succès pour les trois parcours concernés.
- Aucune dépendance nouvelle, aucune modification de code généré et aucun changement hors des fichiers autorisés.

## Garde-fous

- Le serveur reste la source de vérité. Ne pas remplacer un faux succès par un succès local ayant une formulation équivalente.
- Ne pas brancher de nouvelles fonctionnalités dans cette tâche : ce chantier clarifie l’état réel, il ne remplace pas les fiches de branchement.
- Conserver les règles de navigation et l’apparence générale ; suivre la palette et les composants déjà en place.
- Pas de commande Git en écriture, d’appel à une API réelle, de build Android, de `flutter run` ni d’émulateur.
- Toute commande Flutter test utilise `flutter test --concurrency=1`.

## Vérification

- Ajouter ou compléter les tests widget ciblés des parcours aide, partage et sécurité.
- Lancer uniquement les tests concernés avec `flutter test --concurrency=1`.
- Lancer `flutter analyze` sur les fichiers/sous-répertoires mobiles concernés, sans build Android.
- Si les tests existants imposent de modifier un fichier hors périmètre, arrêter et demander l’accord du fondateur.

## Compte rendu

- Les signalements depuis l’aide et depuis les publications/commentaires n’annoncent plus un envoi serveur ; le partage indique clairement qu’aucun lien n’a été copié. Le contact assistance précise qu’aucun message n’a été envoyé.
- L’écran Compte et sécurité affiche un avertissement de démonstration ; les appareils et alertes sont identifiés comme exemples, le commutateur 2FA est désactivé et les actions sensibles ne modifient plus les valeurs affichées. Le formulaire de vérification créateur indique que son statut est une démonstration et n’envoie pas la demande.
- Fichiers modifiés : `apps/mobile/lib/features/help/presentation/help_page.dart`, `apps/mobile/lib/features/posts/presentation/post_pages.dart`, `apps/mobile/lib/features/settings/presentation/security_pages.dart`, `apps/mobile/test/community_settings_test.dart`, `apps/mobile/test/posts_test.dart`, `apps/mobile/test/security_settings_test.dart`, `apps/mobile/test/goldens/securite.png`, `apps/mobile/test/goldens/verification-createur.png` et cette fiche.
- Vérifications : `cd apps/mobile && flutter test --concurrency=1 test/community_settings_test.dart test/posts_test.dart test/security_settings_test.dart` — 33 tests réussis ; `cd apps/mobile && flutter analyze lib/features/help/presentation/help_page.dart lib/features/posts/presentation/post_pages.dart lib/features/settings/presentation/security_pages.dart test/community_settings_test.dart test/posts_test.dart test/security_settings_test.dart` — aucune anomalie.
- Flutter affiche son avertissement préexistant sur l’implémentation macOS manquante de `flutter_facebook_auth`; il ne bloque pas les vérifications.
- Un premier passage avec les anciens goldens a produit des captures de comparaison sous `apps/mobile/test/failures/`. Elles sont laissées en place ; aucune suppression n’a été effectuée.
- Aucun endpoint, règle métier, dépendance ou autre fichier applicatif n’a été modifié. Aucun appel API réel, paiement, vote, build Android, `flutter run` ni émulateur n’a été lancé. Les autres changements déjà présents dans l’arbre de travail n’ont pas été traités.
