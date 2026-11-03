# F-033 — Relier portefeuille et paiements mobiles

- **Statut :** À faire
- **Fichiers autorisés :**
  - En lecture/écriture : écrans, modèles, providers et dépôts existants sous `apps/mobile/lib/features/shop/`.
  - En lecture/écriture : services réseau mobiles existants requis sous `apps/mobile/lib/core/network/` (hors fichiers générés).
  - En lecture/écriture : tests ciblés sous `apps/mobile/test/features/shop/`.
  - En lecture seule : `apps/api/src/wallet/`, ses contrats et la fiche `B-010-portefeuille.md`. Vérifier les fournisseurs réellement implémentés dans ces fichiers ; ne pas supposer l’existence d’un module paiement séparé.
  - En lecture/écriture : cette fiche, uniquement pour son statut et son compte rendu.
  - Tout autre fichier est hors périmètre ; si le besoin dépasse ces fichiers, arrêter et demander.

## Objectif

Remplacer progressivement la simulation du portefeuille par le solde et le journal réels, puis connecter les paiements seulement selon les parcours fournisseur validés.

## Travail attendu

1. Première étape : lecture du solde et du journal comptable serveur, sans créer de transaction.
2. Préserver les montants entiers en unités mineures ; les écritures sont en ajout seul et l’interface ne calcule pas de solde autoritatif.
3. Les paiements restent explicitement indisponibles tant que fournisseur, configuration et vérification serveur ne sont pas confirmés.
4. Dans toute étape ultérieure autorisée, vérifier idempotence, reçu fournisseur et confirmation API avant tout crédit.

## Critères d’acceptation

- Aucune recharge, aucun achat réel ni crédit local dans cette fiche sans environnement de test explicitement autorisé.
- Le solde et l’historique affichés proviennent du serveur ; les erreurs n’affichent pas de réussite.
- Tests sur unité monétaire, états vides, données serveur et erreurs.
- Aucune modification du journal comptable serveur ou du processus fournisseur dans cette fiche.

## Garde-fous et vérification

- Ne jamais effectuer un achat, paiement ou remboursement réel.
- Pas de commande Git en écriture, d’API réelle, de build Android, de `flutter run` ni d’émulateur.
- Tests Flutter avec `--concurrency=1` ; analyser uniquement les fichiers modifiés.

## Compte rendu

À compléter lors de l’implémentation.
