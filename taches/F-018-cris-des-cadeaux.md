# F-018 — Les cris des cadeaux pendant le direct

- **Statut :** À relire
- **Outil :** Copilot
- **Dépendances :** F-008 validée ; B-011 à relire. Le flux mobile doit recevoir une confirmation serveur du cadeau et le nom public de son expéditeur avant toute lecture. Si le contrat disponible ne fournit pas ce nom, arrêter et demander une décision ; ne pas modifier l’API ni les contrats dans cette fiche.
- **Fichiers autorisés :**
  - `apps/mobile/lib/features/live/` : réaction aux cadeaux confirmés, annonce et lecture audio ;
  - `apps/mobile/lib/features/settings/presentation/settings_pages.dart` : réglage permettant de couper les cris ;
  - `apps/mobile/test/` : tests du parcours, du réglage et de la file audio ;
  - `apps/mobile/assets/audio/cadeaux/` : effets sonores originaux fournis ou validés par le fondateur ;
  - `apps/mobile/pubspec.yaml` : seulement après accord explicite du fondateur pour chaque nouvelle dépendance.
- **À lire avant exécution :** `AGENTS.md` ; la section « Les moments forts » de `docs/ce-qui-est-decide.md` ; les fiches `F-008-grand-direct.md` et `B-011-grands-directs.md` ; `apps/mobile/lib/features/live/domain/live_battle.dart`, `apps/mobile/lib/features/live/data/live_repository.dart` et `apps/mobile/lib/features/live/presentation/live_page.dart` ; `apps/mobile/lib/features/settings/presentation/settings_pages.dart` ; `apps/mobile/pubspec.yaml` ; le schéma précis de l’événement serveur de cadeau confirmé dans les contrats existants.

## Objectif

Quand un cadeau est confirmé pendant un direct, faire entendre son cri distinctif et annoncer « [nom public] offre [cadeau] ! ». Le serveur reste la source de vérité : aucune annonce ni aucun son ne part au simple toucher du bouton d’envoi.

## Contenu attendu

1. **Cri propre au cadeau**
   - Jouer un effet sonore court correspondant au cadeau confirmé : roulement pour le Tambour, applaudissements pour Applaudissements, ola pour l’Ola et clameur du stade pour La Grande Arène ; définir un effet cohérent pour chaque autre cadeau du catalogue.
   - Employer uniquement des sons originaux ou dont l’usage a été validé par le fondateur. Aucun extrait repris d’une autre application ou œuvre.
   - Garder les fichiers audio courts et légers pour les téléphones Android modestes.

2. **Annonce de l’expéditeur**
   - Afficher et annoncer le nom public fourni par l’événement serveur confirmé, avec le nom du cadeau.
   - Ne jamais accepter le nom annoncé depuis une valeur locale non confirmée ni inventer de nom si le champ serveur est absent.
   - Utiliser la synthèse vocale de l’appareil si le fondateur en autorise la solution technique ; sinon, garder l’annonce visuelle et demander une décision avant de remplacer la voix par une autre approche.

3. **Lecture et réglages**
   - Traiter les cadeaux dans l’ordre des confirmations ; ne pas superposer les cris. Les annonces fréquentes ne doivent pas créer une file sans limite ni couvrir durablement la voix du créateur.
   - Respecter le mode silencieux de l’appareil et proposer dans les réglages un contrôle explicite pour couper ces cris.
   - Ne changer ni énergie, ni votes, ni scores, ni résultat : ce parcours ne fait que célébrer un cadeau confirmé.

## Décisions requises avant exécution

- Aucun lecteur audio ni moteur de synthèse vocale n’est déclaré dans `apps/mobile/pubspec.yaml`. Obtenir l’accord explicite du fondateur avant toute nouvelle dépendance ; ne pas contourner cette règle par un branchement natif non autorisé.
- Faire fournir ou valider les effets sonores originaux et leur taille maximale.
- Confirmer la limite de la file d’attente et le traitement des cris en retard ; à défaut de décision, ne pas supprimer silencieusement une annonce.
- Vérifier que l’événement confirmé accessible au mobile contient le nom public de l’expéditeur. Si ce n’est pas le cas, signaler le blocage sans modifier le contrat ni afficher un nom simulé.

## Vérification

- `cd apps/mobile && flutter analyze`
- `cd apps/mobile && flutter test --concurrency=1`
- Tester que seul un cadeau confirmé déclenche le son et l’annonce, avec le nom public serveur et le bon cadeau.
- Tester l’ordre de lecture, l’absence de chevauchement, le mode silencieux, le réglage de coupure et le comportement défini pour une file pleine.
- Vérifier qu’aucun effet ne touche l’énergie, le vote, le score ou le verdict.
- Ne pas lancer `flutter run`, de build Android/Gradle, ni d’appel à un direct réel.

## Compte rendu

- Le fondateur a autorisé `audioplayers`, `flutter_tts` et `shared_preferences`, ainsi que le fournisseur partagé dans `apps/mobile/lib/core/`. Il a demandé des sons synthétisés dans le code pour cette première version, puis des sons spécifiques pourront les remplacer.
- Le fondateur a confirmé la file proposée : un cri en cours, trois en attente ; au-delà, le cadeau reste visible avec « Son momentanément indisponible ». Les cris sont joués en série et les erreurs de lecture sont signalées sans bloquer les suivants.
- `GIFT_CONFIRMED` expose `donorName` dans le contrat existant. L’annonce visuelle et vocale utilise ce champ et le nom du cadeau ; si le nom est vide, aucune voix n’est fabriquée. Les sons synthétiques originaux sont générés en WAV à la demande, durent 0,82 s et ont un rendu distinct pour les neuf cadeaux du catalogue.
- Le réglage « Cris des cadeaux » partage et conserve sa valeur entre Paramètres et le direct. Couper le réglage arrête les sons et la voix, tout en gardant l’annonce visuelle ; l’état est revérifié après le chargement de la préférence pour éviter un démarrage audio concurrent avec la coupure. Les sessions audio iOS utilisent la catégorie ambiante ; Android utilise les attributs de sonification/navigation.
- Le direct mobile utilise encore `FakeLiveRepository` : son nom `Afiavi` est une donnée de démonstration. Le branchement à un flux réel et la vérification du nom reçu sur un direct serveur ne sont pas inclus dans F-018.
- Le fondateur a autorisé l’actualisation de `apps/mobile/test/goldens/parametres.png`. Écart visuel restant : aucun connu pour l’ajout du réglage. Une première comparaison golden en échec a laissé des images dans `apps/mobile/test/failures/parametres_*` ; elles sont conservées, aucune suppression n’a été faite.
- Vérifications : `cd apps/mobile && flutter analyze` sans problème ; `cd apps/mobile && flutter test --concurrency=1` — 158 tests réussis, goldens compris. Après le correctif de coupure, `flutter analyze` et `flutter test --concurrency=1 test/live_test.dart` réussissent aussi (11 tests). L’avertissement préexistant sur l’implémentation macOS manquante de `flutter_facebook_auth` persiste.
- Aucun `flutter run`, build Android/Gradle, direct réel ni essai sur téléphone n’a été lancé. Le respect réel du mode silencieux, la voix française et le rendu sonore restent à écouter et valider sur téléphone.
