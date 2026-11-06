# Journal des décisions

Une décision par entrée, la plus récente en bas. Statuts : **Prise**, **Proposée** (à confirmer), **Remplacée** (par une autre entrée).

## D-001 — Monorepo unique
**Statut :** Prise — 2026-10-28

API, régie, application mobile, arène Unity, contrats d'événements et scripts 3D vivent dans un seul dépôt (`~/arene`). Une seule source de vérité pour Claude et pour le fondateur.

## D-002 — Pas de recrutement, Claude Code couvre les rôles de production
**Statut :** Prise — 2026-10-28

Le fondateur code avec Claude Code. Achats ponctuels uniquement là où Claude ne peut pas agir : modèles 3D de créatures sous licence commerciale, banque de sons puis séance d'enregistrement de percussions, consultation juridique avant le lancement public.

## D-003 — Unity pour l'écran de bataille, Flutter pour le reste
**Statut :** Remplacée par D-024 — 2026-10-29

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
**Statut :** Prise — 2026-10-28 ; le poids du jury (50 %) est remplacé par D-025

- Les batailles opposent des créateurs de notoriété comparable, comme les catégories de poids en boxe.
- Un vote ne compte que si le spectateur était présent pendant les deux passages de la manche.
- Contre les campagnes organisées : un vote par compte et par téléphone. L'ancienneté minimale de 3 jours est abandonnée (D-038).
- Jury indépendant : aucun juré lié à un créateur ou à son sponsor.
- Les notes du jury sont converties en part des points (note de A ÷ (note de A + note de B)).
- 50 % public / 50 % jury pendant le pilote ; on mesure l'écart entre public et jury manche par manche avant de changer les poids.

## D-012 — Énergie et Coupe des supporters
**Statut :** Prise — 2026-10-28 ; depuis D-025, le vainqueur est désigné par le vote du public seul (avec le jury lors d'un événement spécial)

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
**Statut :** Prise — 2026-10-28 ; la vérification par SMS est remplacée par D-028 (e-mail, Facebook ou Google)

- On peut regarder une bataille sans compte ; voter, encourager et envoyer un cadeau exigent un compte vérifié par SMS.
- L'équipe de supporters appartient au créateur et persiste d'une bataille à l'autre ; on la rejoint pour une bataille donnée.
- Les invitations sont un statut sur les participants et les jurés, pas une table séparée.
- Les scores sont des entiers sur 10 000, jamais des flottants.

## D-017 — Palette « nuit de stade »
**Statut :** Prise — 2026-10-28 ; couleurs remplacées par D-027 (palette « néon de Cotonou »), règles d'usage toujours valables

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

## D-025 — Le public décide seul ; le jury pour les événements spéciaux
**Statut :** Prise — 2026-10-29 (remplace le poids du jury de D-011)

Un jury qui pèse 50 % contredit la promesse « le réseau social où le public décide » et attire les soupçons de favoritisme dans un petit milieu où les jurés connaissent les créateurs.

- **Résultat officiel = vote du public, à 100 %**, pour les Duels et les Grands directs ordinaires. Une manche à égalité de voix est nulle (D-019) ; la manche décisive reste au public seul.
- **Jury seulement pour un événement spécial** (finale de saison, concours d'un organisateur) : 2 ou 3 jurés indépendants, poids de 50 % annoncé avant l'événement et jamais modifié ensuite.
- **Arène invite les jurés** : l'équipe pour ses événements ; pour un concours, l'organisateur propose et Arène valide ou refuse. Le juré accepte avec un compte vérifié et signe une charte (indépendance, aucun contact avec les candidats, notes publiques). Les noms sont annoncés avant l'événement ; un créateur peut contester un juré pour une bonne raison, Arène tranche.
- **Mode juré dans la même application**, ouvert seulement pour l'événement : il note A et B sur 10 après les deux passages et peut corriger jusqu'au moment de vérité. Il note seul, sans voir les autres notes ni communiquer avec les autres jurés ou les créateurs. Notes scellées (la régie voit seulement qui a noté), révélées avec le nom du juré pendant la cérémonie. Il ne vote pas avec le public.
- **Cérémonie** : le Jury du Peuple remplace les « notes du jury » ; ses 7 membres montrent leur choix juste avant le boum, et leur voix compte comme les autres.
- **Conséquence** : sans jury, rien n'amortit la triche. Avant toute bataille ouverte au public : connexion vérifiée (depuis D-028 : e-mail, Facebook ou Google) avec un plafond de comptes par appareil, Google Play Integrity, détection des votes anormaux avec quarantaine selon des règles publiées, disqualification pour achat de votes, bilan publié après chaque bataille.
- Le code garde le jury en option (aucun juré, ou 2 à 3) ; la table `jury_scores` est conservée. Modification du moteur à faire (étape 2.5 de [mvp-v1-etapes.txt](mvp-v1-etapes.txt)).

## D-026 — La gloire se mérite : emblème, badges, coupes et titres
**Statut :** Prise — 2026-10-29 (idée du fondateur : un emblème personnalisé devant le nom, des coupes sur le profil)

- **Emblème à côté du nom**, partout (profil, commentaires, fil, cérémonie) : un signe propre à Arène qui montre le plus haut rang, sans copier un autre réseau. Formes provisoires : bouclier (créateur), médaille (votant), couronne d'or (champion).
- **Vitrine éclairée sur le profil** pour les coupes et les badges gagnés.
- **Trois niveaux** : les coupes, rares (Vainqueur de bataille, Coupe des supporters, Champion de saison) ; les badges, une forme par famille (créateurs, votants, tribus) ; le titre à côté du nom, choisi parmi ceux qu'on a gagnés.
- **Règles** : tout se gagne, rien ne s'achète (la boutique vend du style, jamais de la gloire) ; une vingtaine de badges au départ ; rareté affichée ; daté par saison et gardé pour toujours ; perdu seulement en cas de triche. Gagner un badge est un petit moment (ombre, lumière, vibration).
- Coupes et trophées en images préparées avec Blender, pas en 3D calculée en direct (téléphones de 3 Go).

## D-027 — Palette « néon de Cotonou » (remplace les couleurs de D-017)
**Statut :** Prise — 2026-10-29 ; évolution demandée par le fondateur le 2026-11-02, voir D-035

| Rôle | Code |
|---|---|
| Fond (nuit bleu marine) | `#020C18` |
| Fond profond | `#01070F` |
| Surface (cartes) | `#071A2C` |
| Surface en relief | `#0D2540` |
| Ligne | `#173352` |
| Texte principal (presque blanc) | `#F5F7FA` |
| Texte secondaire | `#93A4B8` |
| Orange d'Arène : actions, onglet actif, bouton + | `#F25F14` |
| Couleurs de camp | Palette personnalisable définie par D-035 |
| Or : gloire seulement (coupes, verdict, titres de champion) | `#FFC23D` |
| Succès | `#3FBF8F` |
| Erreur | `#FF5A4E` |

- L'orange des maquettes (`#FC6014`) est approfondi en `#F25F14` : du texte blanc sur l'orange des maquettes n'a que 2,8:1 de contraste, illisible au soleil. Le texte blanc sur orange ou sur bleu est réservé aux boutons, en gras et en grand (3,3:1 au moins) ; ailleurs, texte foncé sur orange.
- **Équité au moment du vote.** L'orange étant aussi la couleur du camp A, un bouton « Voter » orange pousserait vers ce camp. Sur un écran de vote, les deux candidats ont le même poids visuel ; le bouton reste neutre (« Choisis ton favori ») tant qu'on n'a pas choisi, puis prend la couleur du camp choisi et nomme le créateur (« Voter pour Nova », en bleu).
- Restent valables de D-017 : une couleur n'est jamais seule (un camp = couleur + nom et photo), l'or est rare, contraste du texte de 4,5:1 au moins, un seul thème sombre, le sponsor garde ses couleurs dans ses emplacements.
- Appliqué au socle de la maquette (`docs/maquette/socle/`) et au thème Flutter (`apps/mobile/lib/theme.dart`). Le prototype `docs/prototypes/arene-app.html` garde l'ancienne palette ; la référence visuelle devient les maquettes de `__Maquette__/`, corrigées par les règles d'Arène (voir `docs/maquette/GUIDE.md`).

## D-028 — Connexion par e-mail, Facebook ou Google ; téléphone facultatif
**Statut :** Prise — 2026-10-29 (le fondateur refuse le numéro de téléphone obligatoire ; remplace la vérification par SMS de D-016)

- Pour créer un compte : **e-mail obligatoire** (vérifié par un lien ou un code), ou **Facebook**, ou **Google**. Le numéro de téléphone est un champ facultatif.
- Regarder reste possible sans compte ; voter, encourager et envoyer un cadeau exigent un compte vérifié.
- Conséquence : une adresse e-mail se crée plus facilement qu'un numéro. « Une personne, une voix » repose donc sur l'appareil et le comportement : un vote par appareil et par manche (déjà en base), un plafond de comptes par appareil, Google Play Integrity, les e-mails jetables refusés (l'ancienneté de 3 jours est abandonnée, D-038), la détection des votes anormaux avec quarantaine.
- Pour un vote à fort enjeu (concours avec prix, votes officiels), l'organisateur pourra exiger une vérification de plus (téléphone ou liste de votants) : à décider avec ces formats.

## D-029 — Le plafond du jour porte sur les recharges ; « prix tout compris »
**Statut :** Prise — 2026-10-30 (complète D-013)

- Le plafond de dépense du jour (5 000 FCFA, valeur provisoire) s'applique aux **recharges**, c'est-à-dire à l'argent réel mis dans l'application dans la journée, tous moyens de paiement confondus. Les cadeaux se paient avec les crédits déjà rechargés.
- Tant que les créateurs ne reçoivent pas de part des cadeaux (D-014, après l'avis du juriste), la boutique affiche « Prix tout compris, en FCFA » : la part de Google Play est incluse et il n'y a aucun frais caché. Le partage avec les créateurs sera annoncé quand il existera.

## D-030 — 1 crédit = 1 FCFA
**Statut :** Prise — 2026-10-30 (le fondateur a choisi l'option 1 après avoir vu les trois scénarios)

- Le portefeuille compte en **crédits**, et **1 crédit vaut 1 FCFA**, partout et toujours. Un Tambour coûte 50 crédits, soit 50 FCFA ; un solde de 4 250 crédits vaut 4 250 FCFA. Il n'y a aucun calcul à faire.
- Une recharge de 1 000 FCFA donne 1 000 crédits. Les crédits restent une monnaie de jeu : ils ne se retirent pas et ne sont pas un compte d'argent (D-009, D-014).
- Pas de bonus qui casserait l'égalité (« +10 % offerts ») : un geste commercial se fait par un cadeau gratuit.
- Écartées : « seulement des FCFA » (un solde en francs ressemble à de la monnaie électronique, réglementée par la BCEAO) et « deux unités » (deux nombres à chaque écran).

## D-031 — Les publications libres, pour parler à ses fans
**Statut :** Prise — 2026-10-30 (demande du fondateur)

- Les créateurs, et tout membre, peuvent publier librement : une vidéo, une photo ou un simple texte, sans vote. Par exemple, un créateur qui dit à ses fans : « Ce n'est pas encore fini, on prépare du lourd ! ».
- Une publication porte J'aime, Commenter et Partager (dont WhatsApp). Pour un créateur, elle porte aussi « Rejoindre sa tribu ». « Défier » devient une action en plus, pas obligatoire.
- Le bouton + propose trois choix : Publication, Duel, Répondre à un défi.
- **Les stories** (ajout du 30 octobre) : une rangée en haut de l'accueil (« Mon story », puis les créateurs suivis), des photos et vidéos qui durent 24 h, une visionneuse plein écran, et des réponses par réaction rapide seulement. Une publication peut contenir plusieurs photos, et on peut l'enregistrer.
- Le vote reste le cœur par le mélange du fil (F-012) : les publications libres sont entourées de duels, de défis et de pronostics. Elles suivent les mêmes règles que le reste : modération avant mise en ligne, jamais de contenu sur le physique d'une personne pour un vote, D-013.

## D-032 — Le bouclier d'Arène vaut vérification
**Statut :** Prise — 2026-10-30 (précise D-026)

Le bouclier orange à côté du nom n'est donné qu'aux créateurs dont Arène a **vérifié l'identité**. Il remplace la coche bleue des autres réseaux, que l'on ne copie pas, et protège des faux comptes de stars. La couronne dorée s'y ajoute pour un champion de saison. Un membre non vérifié n'a pas de bouclier.

## D-033 — Les couleurs de camp le temps d'un duel ; les tribus pour toujours ; les camps de la semaine
**Statut :** Prise — 2026-10-30 (tranche l'étape 1.8 du MVP)

- **Dans un duel**, chaque créateur affiche le nom et la couleur de camp choisis dans son profil, selon D-035. L'identité de camp reste distincte de l'appartenance permanente à sa tribu.
- **L'appartenance permanente, c'est la tribu du créateur** : « Tribu Zenith · 12 418 supporters ». Un profil affiche sa tribu, jamais « Camp Orange ».
- **Les camps de la semaine** : « Choisis ton camp » oppose chaque semaine deux équipes (par exemple Team Afrobeats en orange contre Team Zinli en bleu). Les communautés « Camp Orange » et « Camp Bleu » des maquettes deviennent ces deux camps de la semaine. On peut en changer la semaine suivante. Jamais pays, ethnie ni religion (D-013).

## D-034 — L'architecture du backend
**Statut :** Prise — 2026-10-30 (choix technique délégué à Claude ; plan dans `docs/backend/plan.md`)

- Un monolithe modulaire NestJS (un service à déployer, des modules par domaine aux frontières strictes), PostgreSQL comme source de vérité, Redis pour la limite de fréquence, Socket.IO sur plusieurs serveurs et les files de tâches (BullMQ), stockage d'objets compatible S3 derrière un CDN avec envoi direct par URL signée, un processus ouvrier FFmpeg.
- L'API REST est décrite en OpenAPI et le client Dart est généré à partir d'elle ; les événements temps réel restent dans `packages/contracts`.
- **Un verdict = une seule transaction** : le résultat, le tableau de la saison, les coupes, les titres, les badges « Voix décisive », le flair et les tribus changent ensemble, puis sont diffusés. Le verdict part chiffré à l'avance et la clé arrive au boum.
- Ordre de réalisation : fiches B-001 (comptes) à B-012 (notifications et modération). Restent au fondateur : l'hébergement, le stockage, l'envoi d'e-mails, le fournisseur vidéo et le juriste.

## D-035 — Identité de camp personnalisable
**Statut :** Prise — 2026-11-02 ; relue avec Claude le 2026-11-03, complétée et corrigée par D-036

- Chaque créateur peut définir dans son profil un nom de camp et choisir une couleur dans une palette Arène d'au moins huit couleurs. Ces réglages identifient son camp pendant les duels et restent distincts de son nom public, de sa photo et de sa tribu.
- Palette initiale : Lagon `#35C8FF`, Bleu électrique `#4D8DFF`, Jade `#54D6A4`, Violet `#C084FC`, Rose `#FF74B8`, Corail `#FF7474`, Turquoise `#35D6C1`, Citron `#C3E86D`. Contraste mesuré avec le fond nuit `#020C18` : au moins 6:1.
- L'orange `#F25F14` reste la couleur des actions d'Arène et l'or `#FFC23D` reste réservé à la gloire ; ils ne sont pas dans la palette de camp.
- À la création du duel, le serveur enregistre une copie du nom et de la couleur du camp. Une modification ultérieure du profil ne change pas les duels existants ni leurs archives.
- Deux créateurs peuvent choisir la même couleur : elle n'est jamais un repère unique ; le nom de camp, le nom public et la photo identifient aussi chaque personne.
- Les deux candidats gardent le même poids visuel. Le bouton de vote reste neutre jusqu'au choix, puis reprend la couleur du camp choisi et nomme ce camp. Aucune tendance avant le vote individuel. Les votes sont gratuits ; la couleur ne touche ni le score ni l'énergie. Le serveur valide et enregistre toutes les données.
- Cette décision fait évoluer D-027 et D-033. Le fondateur demande que Claude la relise avec lui après l'implémentation.

## D-036 — Identité de camp : ce que la relecture ajoute à D-035
**Statut :** Prise — 2026-11-03 (recommandations de Claude, acceptées par le fondateur)

- **Palette de six couleurs :** Lagon `#35C8FF`, Bleu électrique `#4D8DFF`, Violet `#C084FC`, Rose `#FF74B8`, Turquoise `#35D6C1`, Citron `#C3E86D`. Jade et Corail sont retirés : trop proches du vert de succès et du rouge d'erreur. Cela remplace le minimum de huit couleurs de D-035.
- **Texte sur une couleur de camp :** toujours nuit `#020C18` (contraste de 6,1:1 à 14,1:1). Le blanc y est illisible : 1,3:1 sur Citron.
- **Même couleur dans un duel :** chacun peut la choisir dans son profil, et choisit aussi une couleur de secours. Si les deux adversaires ont la même couleur à la création du duel, le serveur tire au sort celui qui la garde ; l'autre prend sa couleur de secours, ou à défaut la première couleur libre de la palette. Le résultat est figé avec la copie du duel.
- **Nom de camp :** de 1 à 30 caractères, contrôlé par le serveur. Refusés : pays, ethnies, religions (D-013), insultes, « officiel », « Arène », « admin ». Une modification par mois au plus. Il peut être signalé. La régie peut remplacer un nom abusif, même dans la copie d'un duel archivé, avec une trace dans le journal d'audit : c'est la seule exception aux archives inchangées de D-035.
- **Les couleurs fixes orange et bleu** ne restent que pour les camps de la semaine (D-033), avec le même poids visuel pour les deux.

## D-037 — Pronostics et votes des créateurs
**Statut :** Prise — 2026-11-03 (recommandation de Claude, acceptée par le fondateur)

- **Le pronostic se ferme dès qu'on a voté sur ce duel.** Sinon, on pourrait voir la tendance, qui apparaît après le vote, puis pronostiquer le camp en tête pour gagner du flair sans risque. Un pronostic fait avant le vote reste valable.
- **Un créateur ne vote pas et ne pronostique pas sur son propre duel**, comme pour une bataille (`docs/regles-bataille.md`).

## D-038 — On vote dès que son compte est vérifié
**Statut :** Prise — 2026-11-03 (le fondateur : « 3 jours avant de voter, ce n'est pas bon ») ; remplace l'ancienneté de 3 jours de D-011 et D-028

- **Plus d'attente de 3 jours.** On vote dès que le compte est vérifié (e-mail, Google ou Facebook), pour les duels, les défis et les grands directs. Raison : un ami qui arrive par un lien WhatsApp doit pouvoir voter tout de suite, sinon le bouche-à-oreille s'arrête.
- **Ce qui protège toujours le vote :** une voix par compte et par téléphone (garanti par la base) ; un nombre de comptes limité par téléphone ; les e-mails jetables refusés ; dans un grand direct, la présence pendant les deux passages (D-011).
- **Ce qui s'ajoute avant la sortie sur Google Play :** Google Play Integrity, qui vérifie que l'application et le téléphone sont authentiques, à la création d'un compte et à l'enregistrement d'un appareil. C'est ce qui arrête les fermes de faux comptes.
- **Les concours avec prix et les votes officiels** pourront exiger une vérification de plus (D-028), décidée avec ces formats.

## D-039 — « Défier » : les créateurs lancent les duels
**Statut :** Prise — 2026-11-03 (proposée par Claude, acceptée par le fondateur) ; construite avant le pilote

- **Qui :** seul un créateur vérifié (bouclier, D-032) peut défier, et seulement un autre créateur vérifié. Plus tard, les duels ouverts à tous viendront avec la modération (phase 2).
- **Le défi :** celui qui défie choisit sa vidéo ou sa photo, la question et la catégorie. L'autre accepte en envoyant sa propre vidéo ou photo, ou refuse.
- **Délai :** 48 heures pour répondre, sinon le défi expire.
- **Contre les abus :** 3 défis en attente au plus par créateur ; après un refus, pas de nouveau défi à la même personne avant 7 jours.
- **La régie garde la main :** elle vérifie la question (D-013 : jamais le physique d'une personne, jamais de politique, jamais pays, ethnie ni religion), approuve les deux vidéos, puis choisit le jour et l'heure d'ouverture. Les deux créateurs sont prévenus de la date.
- **Un refus reste discret :** personne d'autre que celui qui a défié ne le sait.
- La régie peut toujours composer un duel elle-même, par exemple pour un sponsor.

## D-040 — Sur un duel, toucher montre, « Choisir » choisit, « Voter pour… » vote
**Statut :** Prise — 2026-11-03 (demandée par le fondateur après ses essais : « toucher un candidat vote ou sélectionne au lieu de montrer le média ») ; précise la ligne « on touche ou on glisse vers son préféré » de D-023

- **Toucher la photo ou la vidéo d'un candidat l'ouvre en grand** (photo agrandissable, vidéo lue). Ce n'est jamais un choix ni un vote.
- **Le bouton « Choisir » sous chaque candidat sélectionne son camp.** Sur l'écran plein écran, glisser vers un candidat le sélectionne aussi ; rien de plus.
- **Le vote ne part qu'avec « Voter pour [nom] »**, aux couleurs du camp choisi (D-027). Après le vote, l'autre candidat n'a plus de bouton.
- Le compteur dit « 1 votant » au singulier et compte sa propre voix dès que le serveur l'a confirmée par un reçu.

## D-041 — Pas de message d'erreur permanent pour une fonction pas encore branchée
**Statut :** Prise — 2026-11-03 (Claude, après les essais du fondateur : « des messages d'erreur bizarres »)

- L'accueil n'affiche le bandeau du grand direct que lorsque le serveur annonce un direct (F-045). En attendant, rien ne s'affiche, au lieu de « Grand direct indisponible » en rouge.
- Les textes destinés aux développeurs (« fournis par le serveur », « le fournisseur vidéo reste à choisir ») ne sont pas montrés aux utilisateurs ; ils sont remplacés par le texte décidé ou retirés au fil des corrections.
- Une fonction inachevée reste visible dans les tests : son test est marqué « défaut connu » avec sa raison, jamais supprimé ni maquillé.

## D-042 — Deux thèmes : « Nuit » (sombre) et « Clair »
**Statut :** Prise — 4 novembre 2026 (le fondateur, sur la page `docs/maquette/comparaison-palettes.html` : « je prends A, mais utilise les cartes de B », et garder D) ; remplace « un seul thème, sombre » de D-027

- **Thème sombre « Nuit », par défaut :** l'ambiance actuelle d'Arène (variante A) : onglet actif et « Suivre » en orange, bouton du duel à contour orange, textes ivoire et gris bleuté. **Avec les cartes de la variante B** : plus de contours lourds autour des cartes, une surface un peu plus claire que le fond, des séparateurs fins.
- **Thème clair (variante D) :** fond blanc cassé, cartes blanches avec une ombre légère, texte bleu nuit, « Suivre » en orange, bouton du duel bleu nuit.
- **Le choix :** Paramètres → Apparence : Sombre, Clair ou Comme le téléphone. Gardé sur le téléphone. Sombre par défaut.
- **Les moments de spectacle restent toujours sombres**, quel que soit le thème : lancement et écrans de connexion (fond du stade), cérémonie du verdict, Heure du Verdict, voix décisive, grand direct, écran plein écran d'un duel et du pronostic. C'est l'ambiance « arène la nuit » (recommandation de Claude, à confirmer par le fondateur à l'essai).
- **Règles qui ne changent pas :** contraste du texte d'au moins 4,5:1 dans les deux thèmes ; une couleur de camp n'est jamais un texte sur fond blanc (trop pâle) : en thème clair, elle sert de pastille ou de liseré, avec le texte nuit dessus ; l'or reste rare ; une couleur n'est jamais seule.

## D-043 — Les commentaires apparaissent tout de suite
**Statut :** Prise — 4 novembre 2026 (le fondateur, après son essai du lot 2 : « les commentaires ne fonctionnent pas encore » ; chaque commentaire attendait la validation de la régie et restait invisible, même pour son auteur)

- **Un commentaire est publié dès l'envoi**, visible par tous, et compté aussitôt.
- **Filtre automatique :** un commentaire qui contient un mot de la liste interdite (insultes, attaques sur l'ethnie, la religion ou le pays, D-013) n'est pas publié. Il part en modération à la régie, et son auteur voit « En attente de validation ».
- **Signalement :** tout le monde peut signaler un commentaire (`POST /moderation/reports`). La régie traite les signalements.
- **Chez soi :** l'auteur d'une publication peut supprimer n'importe quel commentaire sous sa publication. Chacun peut supprimer les siens.
- **Les publications ne changent pas :** elles restent validées par la régie avant d'apparaître.
- Pourquoi : une conversation qui attend un modérateur meurt. La protection passe par le filtre, le signalement et la suppression, comme sur les grands réseaux.

## D-044 — On publie librement ; la régie n'intervient que sur les grandes choses
**Statut :** Prise — 6 novembre 2026 (le fondateur, après son essai du défi flash : sa vidéo a attendu la régie, et la fenêtre de 10 minutes s'est fermée avant l'envoi. « Imagine des millions de personnes : il faut laisser les gens publier librement. »)

- **Publié tout de suite, sans validation préalable :** publications (photo, vidéo, texte), stories, réponses aux défis (flash et dimanche), photos de profil et de couverture, commentaires (D-043). Un média passe seulement par le traitement automatique (formats, vignette), puis il est visible.
- **Protections automatiques :**
  - le filtre de mots interdits de D-043 s'applique aussi aux textes des publications, stories et réponses aux défis : un texte touché part en modération, et son auteur voit « En attente de validation » ;
  - **signalement :** au 3ᵉ signalement de personnes différentes, le contenu est caché automatiquement jusqu'à la décision de la régie ;
  - blocage (lot 8) ;
  - plus tard, une vérification automatique des images et vidéos choquantes (exigée par Google Play pour les contenus publiés par les utilisateurs).
- **La régie intervient seulement sur :** les duels officiels du soir et les défis qu'elle lance, la vérification des créateurs (8.1), les défis entre créateurs avant leur programmation, les campagnes des sponsors, les contenus signalés, la suspension des comptes.
- **Remplace** la phrase de D-043 « Les publications ne changent pas : elles restent validées par la régie avant d'apparaître ».
- Pourquoi : la validation à la main ne tient pas à grande échelle et tue les moments en direct (défi de 10 minutes). Les grands réseaux publient d'abord et retirent ensuite.
