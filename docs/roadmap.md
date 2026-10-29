# Roadmap

Sprints de 2 semaines. Chaque sprint se termine par une démo sur un vrai téléphone.

## Sprint 0 — Mise en place (2 à 3 jours)

- [x] Créer le dépôt `~/arene`, `CLAUDE.md`, docs, décisions, brouillon du règlement
- [x] Installer pnpm (`corepack enable pnpm`)
- [x] Installer Git LFS
- [x] Installer Unity Hub + Unity 6.6 avec le module Android (SDK 36, NDK r27, OpenJDK 17) (D-018)
- [x] Installer Blender (5.2.2 LTS)
- [x] Vérifier `flutter doctor` : aucun problème
- [x] Créer le dépôt GitHub privé et pousser (arenebattlesbj/arene)
- [ ] Brancher un téléphone Android d'entrée de gamme (3 Go de RAM) en débogage USB
- [x] Ouvrir un compte développeur Agora (et LiveKit Cloud) pour le test (clés dans `.env`)

## Sprint 1 — Test décisif Unity

Sur le téléphone de référence :
- [x] Arène simple générée par script, URP, 3 niveaux de qualité (Blender → FBX → Unity, captures sur PC)
- [ ] 2 flux vidéo 360p affichés en textures dans la scène
- [x] Un cadeau légendaire (particules + caméra) — Lion royal provisoire, sans modèle 3D (D-002)
- [ ] Unity intégré dans Flutter, messages dans les deux sens
- [ ] Mesures : images/s, RAM, chauffe après 30 min, temps d'ouverture (< 4 s)
- [ ] Décision D-003 et D-004 confirmées ou révisées

## Sprint 2 — Fondations backend

- [x] `packages/contracts` : schéma des événements, génération Dart et C# (vérificateur et 12 tests)
- [ ] `apps/api` : connexion par numéro de téléphone (code SMS), comptes, rôles
- [x] Moteur de bataille : états, manches, événements numérotés, resynchronisation (moteur en mémoire et 24 tests)
- [x] Votes (fenêtre serveur, unicité) et jury : contraintes `unique(battle_id, round, user_id)` et `unique(battle_id, round, device_id)` en base
- [x] Moteur branché dans NestJS : régie en HTTP (jeton), spectateurs en Socket.IO, journal officiel en ajout seul dans PostgreSQL, diffusion seulement après enregistrement (4 tests de bout en bout, D-020)
- [ ] Reprise d'une bataille en direct après un redémarrage du serveur (relire le journal en base)
- [ ] Jetons vidéo
- [ ] `apps/regie` v0 : créer une bataille, lancer les manches, ouvrir les votes (squelette Next.js 16 en place, branché sur les contrats ; maquette interactive validée)

## Sprint 3 — Une bataille complète de bout en bout

- [ ] `apps/mobile` : accueil, liste des batailles, profil
- [ ] Entrée dans l'écran de bataille Unity, score, temps, votes
- [ ] Résultat officiel
- [ ] Démo : une vraie bataille entre deux téléphones, 10 spectateurs

## Sprint 4 — L'arène vivante

- [ ] Arène v1 générée dans Blender, importée dans Unity
- [ ] Tribunes vivantes (une lumière par spectateur, ola)
- [ ] Tambour collectif et énergie par équipe, paliers d'arène, Coupe des supporters (D-012)
- [ ] Son de stade piloté par l'activité réelle

## Sprint 5 — Les moments

- [ ] Cadeaux gratuits et file d'attente des animations
- [ ] Cadeau légendaire (modèle acheté + effets)
- [ ] Entrée des créateurs et « moment de vérité »
- [ ] Carte de légende personnelle et partage WhatsApp

## Sprint 6 — Prêt pour le public

- [ ] Signalement, blocage, modération depuis la régie
- [ ] Test de charge k6 : 1 000 connexions
- [ ] Tests sur téléphones d'entrée de gamme et réseau instable
- [ ] Conditions d'utilisation et politique de confidentialité (brouillons)
- [ ] Achat de crédits : facturation Google Play dans l'app, recharge Mobile Money sur le web (D-009)

## Piste business (fondateur, en parallèle)

- [ ] Choisir le nom définitif
- [ ] Saison 0 sans l'application : une bataille en direct sur TikTok ou Facebook, jury et vote gratuit par WhatsApp, pour mesurer l'intérêt et convaincre un sponsor
- [ ] Faire un vrai achat test Google Play depuis le Bénin, payé avec la MoMo Card (\*880#)
- [ ] Obtenir par écrit les grilles tarifaires de FedaPay et KkiaPay
- [ ] Recruter les 8 créateurs de la Saison 1
- [ ] Trouver un sponsor principal
- [ ] Créer la société et demander le numéro D-U-N-S (compte Google Play organisation)
- [ ] Consultation juridique avant le lancement public (dont la recharge Mobile Money hors application, D-009)
