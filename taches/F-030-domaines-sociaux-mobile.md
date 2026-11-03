# F-030 — Brancher les domaines sociaux mobiles

- **Statut :** À relire
- **Fichiers autorisés :**
  - En lecture/écriture : les écrans, modèles, providers et dépôts existants sous `apps/mobile/lib/features/profile/`, `apps/mobile/lib/features/communities/`, `apps/mobile/lib/features/challenges/` et `apps/mobile/lib/features/seasons/`.
  - En lecture/écriture : services réseau mobiles existants requis sous `apps/mobile/lib/core/network/` (hors fichiers générés) et routes mobiles nécessaires dans `apps/mobile/lib/app/router.dart`.
  - En lecture/écriture : tests correspondants sous `apps/mobile/test/features/profile/`, `communities/`, `challenges/` et `seasons/`.
  - En lecture seule : `apps/api/src/profiles/`, `apps/api/src/challenges/`, `apps/api/src/seasons/` et les contrats API disponibles. Vérifier si une API communautés/camps existe avant d’autoriser un branchement ; ne pas créer de route serveur dans cette fiche.
  - En lecture/écriture : cette fiche, uniquement pour son statut et son compte rendu.
  - Tout autre fichier est hors périmètre ; si le besoin dépasse ces fichiers, arrêter et demander.

## Objectif

Connecter les parcours sociaux actuellement locaux aux capacités serveur disponibles : profils et abonnements, communautés/camps, défis/quêtes, saisons et classements.

## Travail attendu

1. Pour chaque parcours, identifier d’abord une route serveur existante et son contrat ; les données générées seules ne prouvent pas qu’une route est disponible.
2. Remplacer les faux dépôts par des dépôts API typés seulement pour les actions réellement supportées.
3. Conserver un état explicite « indisponible » lorsqu’une action ou donnée n’a pas d’API utilisable.
4. Maintenir les frontières entre fonctionnalités et l’état Riverpod ; ne pas ajouter de dépendance sans accord.
5. Si un domaine ne dispose pas de route serveur, laisser ce parcours explicitement indisponible et demander une fiche API distincte.

## Critères d’acceptation

- Aucun exemple local ne se présente comme donnée de compte ou résultat serveur.
- Les mutations ne s’affichent comme réussies qu’après confirmation du serveur.
- Les erreurs et états vides sont testés ; aucun état local ne survit comme prétendu résultat après échec.
- Pronostics, verdict/flair et notifications restent hors périmètre de cette fiche.

## Garde-fous et vérification

- Ne pas modifier les règles métier, les scores, les résultats ni les contrats serveur.
- Pas de commande Git en écriture, d’API réelle, de build Android, de `flutter run` ni d’émulateur.
- Tests Flutter avec `--concurrency=1` ; analyser uniquement les fichiers modifiés.

## Compte rendu

- Profils et abonnements : chargement serveur du profil connecté et des profils publics, suivi/désabonnement confirmés par la réponse serveur, listes d’abonnés paginées. Les badges, titres, flair, votes, publications de profil et statistiques non fournis restent indiqués comme indisponibles.
- Communautés : les camps hebdomadaires et le choix d’un camp sont reliés aux routes existantes ; les communautés génériques restent indisponibles faute de route serveur.
- Défis : quêtes prises en charge (hors pronostics), défis actifs et camps chargés depuis l’API. Les séries, gels et actions de participation non servis ne sont plus présentés comme des données serveur.
- Saisons : le serveur n’expose pas de découverte de la saison active ; Saison et Classement affichent donc un état indisponible. Le générique est chargé par identifiant UUID et paginé depuis l’API.
- Routes à prévoir dans une fiche API distincte : découverte des communautés génériques et liste/découverte de la saison active. Aucun contrat serveur n’a été ajouté ici.
- Différences visuelles : aucune image de référence n’était jointe à cette fiche. Saison et Classement affichent un message d’indisponibilité au lieu des exemples ; le générique présente les votants reçus du serveur par pages.
- Vérifications : `flutter analyze` ciblé sur les quatre domaines et leurs tests — aucune erreur ; `flutter test --concurrency=1 test/profile_test.dart test/community_settings_test.dart test/challenges_test.dart test/seasons_test.dart` — 32 tests réussis. Flutter a émis un avertissement de configuration préexistant concernant `flutter_facebook_auth` sur macOS.
