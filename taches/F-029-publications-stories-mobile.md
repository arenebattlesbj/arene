# F-029 — Brancher publications, stories et interactions mobiles

- **Statut :** À relire
- **Fichiers autorisés :**
  - En lecture/écriture : les écrans, modèles, providers et dépôts existants sous `apps/mobile/lib/features/posts/`.
  - En lecture/écriture : `apps/mobile/lib/features/home/presentation/home_page.dart` et `apps/mobile/test/feed_test.dart`, ajoutés au périmètre avec l’accord du fondateur pour brancher et tester la rangée de stories.
  - En lecture/écriture : `apps/mobile/pubspec.yaml` et `apps/mobile/pubspec.lock`, ajoutés au périmètre avec l’accord du fondateur uniquement si un sélecteur médias est nécessaire.
  - En lecture/écriture : les services réseau mobiles existants nécessaires sous `apps/mobile/lib/core/network/` (hors fichiers générés).
  - En lecture/écriture : tests existants et nouveaux tests sous `apps/mobile/test/features/posts/` et `apps/mobile/test/posts_test.dart`.
  - En lecture seule : `apps/api/src/posts/`, `apps/api/src/media/`, `apps/api/src/moderation/` et les contrats générés pour vérifier les routes disponibles.
  - En lecture/écriture : cette fiche, uniquement pour son statut et son compte rendu.
  - Tout autre fichier est hors périmètre ; si le besoin dépasse ces fichiers, arrêter et demander.

## Objectif

Remplacer progressivement les parcours factices de publication par les opérations API disponibles : choix réel d’un média, téléversement sécurisé, finalisation, publication, interactions, stories, signalements et partage.

## Travail attendu

1. Cartographier les routes serveur déjà disponibles et les opérations couvertes par les dépôts mobiles ; ne pas supposer qu’un type généré est déjà branché.
2. Implémenter les opérations prises en charge côté serveur avec des modèles typés, erreurs explicites et états d’interface honnêtes.
3. Utiliser le parcours d’upload signé puis finalisation ; n’afficher une publication comme créée qu’après confirmation serveur.
4. Les interactions non prises en charge restent clairement indisponibles, jamais simulées comme réussies.

## Critères d’acceptation

- Les tests vérifient succès confirmé, erreurs/réseau, contenu vide et opérations non prises en charge.
- Aucun média ne provient du faux dépôt lorsqu’un écran présente une publication serveur.
- Aucun faux « envoyé », « enregistré », « aimé », partage copié ou story vue sans confirmation réelle.
- Aucun changement de règle métier ni de contrat API dans cette fiche.

## Garde-fous et vérification

- Ne jamais téléverser vers un service externe différent du stockage configuré par le serveur ; ne pas utiliser de données réelles.
- Pas de commande Git en écriture, d’API réelle, de build Android, de `flutter run` ni d’émulateur.
- Tests Flutter avec `--concurrency=1` ; analyser uniquement les fichiers modifiés.

## Compte rendu

- Dépôt API mobile branché aux publications, enregistrements, commentaires, stories, réactions, signalements et statuts média. Les actions ne sont confirmées dans l’interface qu’après réponse du serveur.
- Téléversement signé HTTPS avec les en-têtes fournis par le serveur, finalisation et vérification du statut avant publication. Les interactions non prises en charge (abonnement, partage externe, réponses libres) restent explicitement indisponibles.
- La rangée de stories est rebranchée dans l’accueil. Les captures dorées `stories`, `story-visionneuse`, `publication-fil` et `publier` ont été mises à jour après accord du fondateur.
- Les réponses API fournissent `ownerId`, mais pas le nom ni la photo du créateur ; l’interface utilise donc un libellé générique. Il reste à confirmer si l’ajout ultérieur d’une source d’identité est souhaité. Le contrat ne permet pas non plus de distinguer de façon fiable les stories de l’utilisateur dans la liste.
- Vérifications : `flutter test --concurrency=1 test/features/posts/api_post_repository_test.dart test/posts_test.dart test/feed_test.dart` (réussi) ; `flutter analyze` sur les 10 fichiers Dart modifiés (aucun problème). Avertissement de dépendance préexistant pour `flutter_facebook_auth` sur macOS.
- Différences visuelles restantes : identité générique des créateurs faute de données dans la réponse API ; rendu sur téléphone réel non vérifié (aucun lancement Android effectué).
