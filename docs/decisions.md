# Journal des décisions

Une décision par entrée, la plus récente en bas. Statuts : **Prise**, **Proposée** (à confirmer), **Remplacée** (par une autre entrée).

## D-001 — Monorepo unique
**Statut :** Prise — 2026-10-28

API, régie, application mobile, arène Unity, contrats d'événements et scripts 3D vivent dans un seul dépôt (`~/arene`). Une seule source de vérité pour Claude et pour le fondateur.

## D-002 — Pas de recrutement, Claude Code couvre les rôles de production
**Statut :** Prise — 2026-10-28

Le fondateur code avec Claude Code. Achats ponctuels uniquement là où Claude ne peut pas agir : modèles 3D de créatures sous licence commerciale, banque de sons puis séance d'enregistrement de percussions, consultation juridique avant le lancement public.

## D-003 — Unity pour l'écran de bataille, Flutter pour le reste
**Statut :** Proposée — à confirmer par le test du sprint 1

Flutter gère l'application ; Unity gère l'écran de bataille en plein écran (arène, foule, cadeaux, caméra cinématique). Les vidéos des créateurs sont des textures dans la scène Unity, donc le SDK vidéo tourne dans Unity.
Si le téléphone de référence ne tient pas 30 images/s : Unity reste pour les téléphones moyens et puissants, un mode léger est prévu pour les plus faibles.

## D-004 — Fournisseur vidéo choisi après le test Unity
**Statut :** Proposée

Agora (SDK Unity mûr) part favori. LiveKit reste en lice si son SDK Unity passe le test du sprint 1.

## D-005 — Le serveur est la source de vérité
**Statut :** Prise — 2026-10-28

Voir « Règles non négociables » dans `CLAUDE.md`.

## D-006 — Format émission pour le lancement
**Statut :** Prise — 2026-10-28

L'équipe est le seul organisateur au départ : batailles programmées (objectif : une par semaine), créateurs choisis, modération depuis la régie. Le parcours « promoteur externe » sort du MVP.

## D-007 — Pas de votes payants
**Statut :** Prise — 2026-10-28

Les votes sont gratuits (un par compte vérifié et par manche). Les cadeaux n'influencent que l'arène.

## D-008 — Projet dans un chemin sans accents
**Statut :** Prise — 2026-10-28

Le projet vit dans `~/arene`, pas dans `Dossier_complet_Arène_Battles` : Gradle, le NDK Android et Unity gèrent mal les accents et les espaces dans les chemins.

## D-009 — Deux chemins de paiement dès le lancement
**Statut :** Prise — 2026-10-28

Constat : au Bénin, Google Play n'accepte que Mastercard. Ses règles imposent sa propre facturation pour les crédits vendus dans l'application et interdisent à l'application d'orienter vers un autre moyen de paiement ; le Bénin n'est pas éligible à la facturation alternative.

1. **Dans l'application : facturation Google Play.** Payable par carte, y compris la MoMo Card de MTN (Mastercard virtuelle rechargée depuis MoMo, créée avec \*880#) si le test confirme qu'elle passe dans Google Play.
2. **Hors de l'application : recharge Mobile Money** (MTN MoMo, Moov Money) sur un site web très simple, via un agrégateur béninois (FedaPay ou KkiaPay). Une seule saisie : le numéro de téléphone du compte Arène, puis la confirmation MoMo habituelle.

Pourquoi le second chemin dès le lancement : créer une carte virtuelle et la saisir dans Google Play est un obstacle pour les personnes peu à l'aise avec la lecture et la technologie, notamment hors des villes. Le dossier exige que l'application ne soit pas conçue uniquement pour les personnes à l'aise avec la technologie.

Conditions :
- L'application ne mentionne jamais la recharge web : ni lien, ni bouton, ni message, ni annonce à l'oral pendant un direct. Elle se fait connaître hors de l'application.
- Les deux chemins aboutissent au même journal comptable. Chaque paiement est vérifié par le serveur auprès de son fournisseur avant d'être crédité, de façon idempotente.
- Avis du juriste sur la vente de crédits hors de l'application avant le lancement public.

## D-010 — Vote caché et moment de vérité
**Statut :** Prise — 2026-10-28

Pendant une manche, la barre qui bouge en direct est l'énergie des équipes, pas le vote. Le vote officiel reste caché jusqu'au « moment de vérité », où le résultat est révélé avec une mise en scène. Le suspense remplace la barre de score de TikTok, et un vote caché évite que le public vote pour celui qui mène.

## D-011 — Protéger le score de la seule popularité
**Statut :** Prise — 2026-10-28

- Les batailles opposent des créateurs de notoriété comparable, comme les catégories de poids en boxe.
- Un vote ne compte que si le spectateur était présent pendant les deux passages de la manche.
- Contre les campagnes organisées : ancienneté minimale du compte avant de voter (proposé : 3 jours), un vote par numéro et par téléphone.
- Jury indépendant : aucun juré lié à un créateur ou à son sponsor.
- Les notes du jury sont converties en part des points (note de A ÷ (note de A + note de B)).
- 50 % public / 50 % jury pendant le pilote ; on mesure l'écart entre public et jury manche par manche avant de changer les poids.

## D-012 — Énergie et Coupe des supporters
**Statut :** Prise — 2026-10-28

Chaque bataille décerne deux trophées :
- **Vainqueur de la bataille** : le meilleur talent, désigné par le jury et le vote gratuit (score officiel).
- **Coupe des supporters** : l'équipe de fans qui a produit le plus d'énergie (tambour, cadeaux gratuits, cadeaux et soutiens payants).

Règles :
- L'effet de chaque cadeau sur l'énergie est affiché avant l'achat (« ce cadeau fait passer ton équipe au palier suivant »).
- Le dernier palier (100 %) ne s'ouvre que si assez de supporters différents ont participé : l'argent fait monter, la foule ouvre la transformation finale.
- Le classement des supporters affiché à l'écran compte la participation (tambour, votes, présence), pas seulement la dépense.
- On parle de « soutien », jamais de « vote payant ». L'énergie et la Coupe ne modifient jamais le score officiel.

## D-013 — Protection du public
**Statut :** Prise — 2026-10-28

- Gages du perdant : liste fermée validée par la régie, choisie par le vote du public, jamais dangereuse ni humiliante.
- Pas de batailles pays contre pays, ethnie ou religion ; la régie peut couper un direct à tout moment.
- Achats transparents : prix affichés en FCFA, aucune fenêtre qui pousse à acheter, plafond de dépense par jour (montant à fixer), commission d'Arène annoncée.

## D-014 — Rémunération des créateurs au lancement
**Statut :** Prise — 2026-10-28

Un cachet par bataille et un prix pour le vainqueur de la saison, payés par Arène grâce au sponsor, comme une prestation artistique. Le cachet ne dépend pas des cadeaux : le créateur n'a aucune raison de les réclamer. Une part des cadeaux reçus, versée par Mobile Money, viendra seulement après l'avis du juriste, et n'est pas promise publiquement d'ici là. Contrat de prestation à faire valider par le juriste.

## D-015 — Revenus au lancement
**Statut :** Prise — 2026-10-28

Ordre d'importance : sponsors d'abord (ils financent la Saison 1), puis cadeaux et soutiens payants. Plus tard : éléments décoratifs, abonnement supporter, location de l'arène aux promoteurs. Jamais de votes payants, jamais de publicité qui coupe un moment décisif. Indicateurs à prouver pendant le pilote : part des spectateurs qui reviennent la semaine suivante, part qui paient.

## D-016 — Choix de modélisation du MVP
**Statut :** Prise — 2026-10-28

- On peut regarder une bataille sans compte ; voter, encourager et envoyer un cadeau exigent un compte vérifié par SMS.
- L'équipe de supporters appartient au créateur et persiste d'une bataille à l'autre ; on la rejoint pour une bataille donnée.
- Les invitations sont un statut sur les participants et les jurés, pas une table séparée.
- Les scores sont des entiers sur 10 000, jamais des flottants.

## D-017 — Palette « nuit de stade »
**Statut :** Prise — 2026-10-28

Interface sombre et neutre ; la couleur appartient aux camps. Fond `#10121B`, surface `#1A1D2A`, ligne `#2C3042`, ivoire `#F5F0E6`, texte secondaire `#A3A6B5`, camp A orange `#F29A38`, camp B bleu `#4BA3F2`, or `#F2C14E`, succès `#3FBF8F`, erreur `#FF6B5E`. Règles d'usage dans `CLAUDE.md`.

Pourquoi : un stade de nuit fait ressortir la vidéo des créateurs et les lumières des fans ; orange et bleu se distinguent bien, y compris pour les daltoniens, et ne rappellent aucun drapeau (D-013) ; des boutons ivoire gardent l'interface neutre entre les deux camps ; le contraste reste fort au soleil sur un écran d'entrée de gamme.

## D-018 — Unity 6.6 pour le prototype, puis la prochaine LTS
**Statut :** Prise — 2026-10-28

Le prototype du sprint 1 utilise Unity 6.6 (6000.6.7f1), version « Supported » installée par Unity Hub. On passe à la prochaine version LTS (annoncée comme 6.7 LTS) dès sa sortie : le saut depuis 6.6 est petit, alors que revenir à la 6.3 LTS imposerait un nouveau téléchargement puis un gros saut plus tard. D-003 (Unity pour l'écran de bataille) reste à confirmer par le test sur téléphone.

## D-019 — Règles complémentaires du moteur de bataille
**Statut :** Prise — 2026-10-28

Ces cas n'étaient pas tranchés par le règlement v0.1 ; ils entrent dans le règlement v0.2 et le moteur (`apps/api/src/battle`) les applique :

1. **Manche à score égal** : elle revient au camp qui a le plus de voix du public, puis au plus de points du jury ; sinon elle est nulle et ne rapporte aucun point.
2. **Manche décisive nulle** : on la rejoue. Jamais de vainqueur tiré au sort.
3. **Manche rejouée** : ses votes et ses notes du jury sont effacés, puisque les passages recommencent.
4. **Créateurs et jurés** ne votent pas dans leur propre bataille.
5. **Coupe des supporters à égalité d'énergie** : au camp qui a le plus de supporters différents ; sinon, pas de Coupe.
6. **Pause pendant un vote** : aucun vote n'est accepté pendant la pause ; à la reprise, la fenêtre rouvre pour le temps qui restait (les votes déjà reçus sont conservés, comme le prévoit le règlement).
7. **Tambour** : 2 points d'énergie sur 10 000 par coup, limite de fréquence appliquée en amont (valeur à régler pendant le pilote).

Le vainqueur d'une manche est décidé par un calcul exact en entiers ; les scores affichés sont arrondis sans jamais contredire le vainqueur.

## D-020 — Le serveur temps réel du MVP
**Statut :** Proposée — 2026-10-28

1. **Enregistrer d'abord, diffuser ensuite.** Un événement officiel part vers les écrans seulement après son écriture dans PostgreSQL. Un vote n'est confirmé au spectateur qu'une fois écrit ; si la base le refuse (contrainte d'unicité) ou ne répond pas, il est retiré et ne compte pas.
2. **Une seule instance du serveur pour le MVP.** Les batailles en direct vivent en mémoire dans ce serveur, la base garde le journal. Conséquence : un redémarrage pendant une bataille la coupe, jusqu'à ce que la reprise depuis le journal soit faite (tâche ajoutée au sprint 2). Plusieurs instances viendront si l'audience l'exige (adaptateur Redis pour Socket.IO).
3. **Accès provisoires, à remplacer avant tout public.** La régie utilise un jeton partagé (`REGIE_TOKEN`) ; les téléphones déclarent leur identité seulement si `ARENE_DEV_IDENTITY=1`. Les deux disparaissent avec la connexion par code SMS et les comptes de la régie.
4. **Base de développement** : PostgreSQL 17 dans Docker, port 5435.

## D-021 — Plan du MVP : périmètre et calendrier de la Saison 1
**Statut :** Proposée — 2026-10-29

Le MVP vise une Saison 1 de 8 créateurs, une bataille chaque samedi soir du 6 mars au 17 avril 2027, financée par un sponsor. Sept sprints mènent à une répétition et à un test fermé Google Play à partir du 15 février. Le périmètre, les dates, les actions du fondateur, les cibles et les plans B sont dans [plan-mvp.md](plan-mvp.md).

Choix de périmètre proposés : pas de chat libre (réactions prédéfinies seulement, pour une modération à la portée de l'équipe), pas de promoteurs externes, pas d'iPhone, pas de rediffusions vidéo avant la fin du pilote.

## D-022 — Le créateur en plein écran, l'arène en cadre
**Statut :** Prise — 2026-10-29

Pendant un passage, la vidéo du créateur occupe tout l'écran du téléphone, comme sur TikTok. L'arène 3D devient le cadre (tribunes lumineuses, énergie, score) et ne prend tout l'écran que quelques secondes pour les grands moments : entrée des créateurs, moment de vérité, cadeau légendaire.

Pourquoi : le fondateur veut qu'on voie vraiment la personne qui danse ou chante ; dans un stade 3D, la vidéo paraissait petite. Applique le principe « le spectacle sert la bataille » de la vision.

## D-023 — Le réseau social où le public décide
**Statut :** Prise pour la direction — 2026-10-29 (le fondateur valide la direction et l'interface du prototype ; restent ouverts : Duels dès la Saison 1 ou à l'été, votes payants)

Arène s'élargit : ce n'est plus seulement une application de batailles, mais un réseau social dont chaque format est un vote qui compte. Cinq formats : Duels (fil quotidien de vidéos courtes en duel), Grands directs (les batailles, D-022), Flair (réputation gagnée par les bons pronostics, sans argent en jeu), Concours (sur plusieurs jours, pour des organisateurs), Votes officiels (organisations, vote secret avec reçu). Quatre règles d'or : une personne, une voix ; l'argent fait vibrer l'arène, jamais gagner ; chaque voix a son reçu ; l'humain d'abord.

Détail, constats du marché et sources : [specs/proposition-reseau-du-vote.md](specs/proposition-reseau-du-vote.md). Trois choix restent au fondateur : valider le concept ; Duels dès la Saison 1 (début avril 2027 au lieu du 6 mars) ou à l'été ; votes payants (recommandation : jamais pour décider d'un résultat).

## D-024 — Flutter partout, Unity en pause
**Statut :** Prise — 2026-10-29 (le fondateur laisse le choix de la technologie : « peu importe la technologie »)

Toute l'application est en Flutter, y compris le grand direct et la cérémonie du verdict : vidéo plein écran (D-022) et animations dessinées par Flutter. Unity est mis en pause ; son intégration dans Flutter a pourtant été validée sur l'émulateur.

Pourquoi : avec le créateur en plein écran, la 3D devient un cadre et des moments, que Flutter dessine très bien. Unity alourdissait tout : APK de test de 175 Mo, environ 10 s d'ouverture sur l'émulateur, deux mondes à maintenir. Le public visé utilise des données mobiles et des téléphones de 3 Go. Remplace D-003. Architecture cible : [architecture.md](architecture.md).
