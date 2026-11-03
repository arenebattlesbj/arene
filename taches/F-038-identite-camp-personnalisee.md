# F-038 — Identité de camp personnalisée

- **Statut :** À relire
- **Outil :** Copilot
- **Fichiers autorisés :**
  - `apps/mobile/lib/features/profile/` ;
  - `apps/mobile/lib/features/duels/` ;
  - `apps/mobile/lib/features/live/` ;
  - `apps/mobile/lib/core/design/` : nouveau fichier de palette partagée seulement ;
  - `apps/api/src/profiles/` ;
  - `apps/api/src/duels/` ;
  - `apps/api/src/battle/` ;
  - `apps/api/migrations/` : nouvelle migration numérotée seulement ;
  - `apps/api/openapi.json` et `apps/mobile/lib/core/network/generated/` : fichiers générés uniquement ;
  - `packages/contracts/src/schema.ts` et les fichiers générés par la commande documentée ;
  - `docs/decisions.md` : mise à jour ciblée de D-027/D-033, conformément à la demande explicite du fondateur ;
  - les tests correspondants dans `apps/mobile/test/` et `apps/api/src/`.
- **À lire avant de coder :**
  - `AGENTS.md` ;
  - `docs/ce-qui-est-decide.md` ;
  - `docs/decisions.md`, notamment D-027 et D-033 ;
  - les fichiers des périmètres autorisés qui seront modifiés.

## Objectif
Permettre à un créateur de choisir dans son profil un nom de camp et une couleur parmi une palette Arène d'au moins huit couleurs, puis afficher cette identité sans compromettre l'équité du vote. L'identité du créateur (nom public et photo) reste distincte de celle de son camp.

## Préalable obligatoire
Le fondateur demande explicitement d'implémenter maintenant la personnalisation jusque dans les duels, sans attendre Claude. Mettre à jour D-027 et D-033 pour documenter cette évolution, en conservant l'orange pour les actions d'Arène, l'or pour la gloire, l'équité du vote et la règle selon laquelle le serveur décide de tout. Signaler dans le compte rendu que Claude et le fondateur doivent relire l'évolution ensemble.

À trancher avec Claude et le fondateur :
- si le nom et la couleur choisis sont permanents au profil, modifiables quand le créateur le souhaite, ou soumis à une limite de fréquence ;
- comment traiter deux adversaires ayant choisi la même couleur (choix temporaire pour le duel, couleur de remplacement, ou autre règle) ;
- les huit couleurs exactes et leur contraste avec les textes et surfaces ;
- les règles d'affichage pendant le vote et dans les archives.

## Contenu attendu

1. Ajouter au profil du créateur un nom de camp et une couleur choisie uniquement dans une palette contrôlée d'au moins huit couleurs. Ne pas ajouter de package Flutter pour le sélecteur : utiliser des choix prédéfinis.
2. Valider et enregistrer ces choix côté serveur ; le mobile ne devient jamais source de vérité.
3. Afficher le nom et la couleur dans l'espace de profil/modification, en complément du nom public et de la photo du créateur.
4. Appliquer l'identité personnalisée aux duels et directs, en conservant une copie de l'identité retenue au moment de la création afin que les archives ne changent pas après modification du profil.
5. Afficher les deux créateurs avec le même poids visuel : photo et nom public, nom et couleur du camp. La couleur ne doit jamais être le seul repère.
6. Garder le bouton de vote neutre avant le choix, puis le nommer avec le camp choisi et lui appliquer la couleur correspondante. Ne jamais révéler la tendance avant le vote individuel, ni changer les règles du résultat.
7. Garder l'orange d'Arène pour ses actions et l'or pour la gloire ; la couleur d'un camp ne modifie ni le vote, ni le score, ni l'énergie.
8. Ajouter les tests du domaine/API et du rendu nécessaires. Ajouter ou adapter les goldens concernés si l'écran est modifié.

## Vérification
- Vérifier les règles pures et les contrats avec les commandes du projet.
- Flutter : analyse ciblée et `flutter test --concurrency=1` sur les tests concernés.
- API : tests ciblés du profil et des duels.
- Confirmer que les couleurs de duel et de vote restent inchangées.
- Ne pas lancer de construction Android/Gradle.

## Compte rendu
- Le fondateur a demandé l'implémentation complète dès maintenant, y compris les duels, et une note de relecture pour Claude.
- Profil créateur : modification du nom et de la couleur parmi huit choix contrôlés ; validation côté serveur. Les identités sont affichées sous la tribu pour éviter tout chevauchement dans les en-têtes.
- Duels : le serveur copie le nom et la couleur au moment de la création ; un test vérifie que la modification ultérieure du profil ne change pas l'identité archivée.
- Grands directs : `BATTLE_CONFIGURED` contient les noms publics et les identités de camp figées. Le vote, la tendance et le résultat restent contrôlés par le serveur ; le bouton reste neutre avant le choix.
- Décision D-035 consignée, avec couleurs d'action et or de gloire préservés. Deux créateurs peuvent utiliser la même couleur. Le nom et la couleur sont modifiables depuis le profil ; l'absence de limite de fréquence reste à valider avec Claude et le fondateur.
- Vérifications : API avec PostgreSQL local, 166 tests réussis (dont migration, snapshot du duel et configuration du direct) ; contrats, 14 tests et `check` réussis ; Flutter profil, 9 tests réussis avec goldens actualisés ; duels et directs, 33 tests réussis ; analyse Flutter ciblée sans anomalie.
- Rendu : identité du camp déplacée sous la tribu pour supprimer le chevauchement ; goldens actualisés pour la vitrine, le profil, les votes et le profil créateur. Pas d'autre différence visuelle connue.
- La génération des contrats a aussi actualisé `apps/arena/Assets/Arena/Scripts/Contracts/ArenaEvents.g.cs` ; à vérifier avec Claude, l'arène Unity restant en pause. Aucun build Android/Gradle lancé.
- Relecture conjointe demandée à Claude et au fondateur pour D-035, notamment la fréquence de modification et le fichier Unity généré.
