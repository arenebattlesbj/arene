# A-001 — Audit des branchements API et des actions frontend

- **Statut :** À relire
- **Outil :** Copilot
- **Dépendances :** Aucune. Audit en lecture seule ; ne pas commencer une correction sans une fiche distincte.
- **Fichiers autorisés :**
  - En lecture seule : `apps/api/src/`, `apps/api/test/`, `apps/mobile/lib/`, `apps/mobile/test/`, `apps/regie/`, `packages/contracts/src/` et les fichiers de configuration/manifeste de ces applications nécessaires à comprendre leurs scripts et dépendances.
  - En lecture seule : `docs/architecture.md`, `docs/decisions.md`, `docs/ce-qui-est-decide.md` et les fiches de tâches qui précisent les parcours audités.
  - En écriture : cette fiche uniquement, pour son statut et son compte rendu. Ne modifier aucun code, contrat, test, configuration, autre fiche ou index.
- **À lire avant exécution :** `AGENTS.md` ; `docs/decisions.md` ; `docs/architecture.md` ; `docs/ce-qui-est-decide.md` ; les contrats d’API existants ; les fiches `B-*` et `F-*` correspondant aux domaines parcourus.

## Objectif

Établir l’état réel des échanges entre l’API et les interfaces utilisateur, et repérer les actions frontend qui ne déclenchent pas le comportement annoncé. Distinguer clairement les parcours connectés au serveur, simulés, partiels, volontairement indisponibles et sans action.

Cet audit est un diagnostic, pas une tâche de branchement ni de correction.

## Contenu attendu

1. **Couverture API → frontend**
   - Inventorier les routes HTTP et événements temps réel réellement exposés par l’API, regroupés par domaine.
   - Pour chaque route/événement pertinent, relever le ou les consommateurs frontend, le service/repository utilisé et les états de chargement, succès et erreur.
   - Classer chaque parcours : branché et utilisé ; branché mais non utilisé ; simulé ou local ; partiel ; volontairement réservé au backend ; ou non couvert.
   - Vérifier les contrats et la cohérence des données échangées sans déduire qu’une route doit nécessairement avoir un écran.
   - Signaler les appels qui contournent les couches prévues, les divergences de payload et les interfaces qui affichent des données de démonstration comme si elles étaient réelles.

2. **Actions frontend**
   - Parcourir les boutons, liens, menus et autres contrôles interactifs de l’application mobile et de la régie.
   - Repérer ceux qui n’ont aucun effet, ont seulement un retour visuel/local, ouvrent un placeholder, ne sont pas reliés au parcours annoncé ou échouent sans retour explicite.
   - Distinguer les contrôles réellement inactifs des éléments désactivés volontairement, des choix de maquette et des parcours encore bloqués par une dépendance serveur ou une configuration absente.
   - Pour chaque constat, fournir le écran/composant et le fichier avec les lignes concernées, l’action observée dans le code, l’impact utilisateur et le niveau de confiance.

3. **Compte rendu exploitable**
   - Donner un résumé chiffré du périmètre examiné : routes/événements recensés, branchements évalués, actions interactives examinées et constats.
   - Fournir des tableaux distincts pour la couverture API/frontend et les actions manquantes ou incomplètes.
   - Classer les constats par priorité utilisateur et bloquants, sans proposer de changements de règles métier ni modifier les décisions existantes.
   - Pour chaque point incertain, indiquer les éléments manquants et poser la question dans le compte rendu au lieu de supposer.

## Garde-fous

- Le serveur reste la source de vérité pour votes, résultats, scores, paiements et confirmations.
- Ne pas présenter l’énergie ou les cadeaux comme influençant le résultat ; ne pas révéler de tendance de vote interdite.
- Ne pas appeler de service externe, envoyer de requête à une API de production, effectuer de paiement, changer de données, ni lancer un direct.
- Ne pas lancer de build Android/Gradle ni `flutter run`. Si une vérification automatisée est nécessaire, utiliser uniquement les commandes ciblées documentées dans `CLAUDE.md` et `flutter test --concurrency=1`.
- N’effectuer aucune correction pendant cet audit. Toute correction demandera une fiche séparée et l’accord requis.

## Vérification

- Relever les routes et événements à partir des contrôleurs, gateways, services et contrats ; vérifier les consommateurs à partir des clients, providers, repositories, composants et appels d’actions.
- Utiliser des recherches ciblées et les tests existants comme éléments de confirmation, sans conclure qu’un parcours est réellement fonctionnel uniquement parce qu’un test simulé réussit.
- Citer les fichiers et lignes pour rendre chaque constat vérifiable.
- Ne lancer aucune commande lourde ou connexion à un environnement réel.

## Compte rendu

### Résumé du périmètre et méthode

- Audit statique en lecture seule des sources API, contrats, mobile et régie ; aucun code, contrat ni test modifié, aucune requête à un service réel et aucun test/build lancé.
- API : **130 routes HTTP** recensées dans 14 groupes de domaines ; `apps/api/test/` n’existe pas, les tests backend sont rangés sous `apps/api/src/`.
- Temps réel : **7 noms d’événements Socket.IO** (4 entrants, 3 sortants) ; le contrat `packages/contracts/src/schema.ts` définit **23 types d’événements**.
- Mobile : **94 fichiers dans `lib/` et 166 dans `test/`** examinés, soit 260 fichiers (116 Dart). Dans le code source mobile hors client généré, une recherche exhaustive des propriétés de callbacks d’interaction usuelles a recensé **268 occurrences dans 34 fichiers Dart**. Ce nombre compte les sites de callback écrits, pas les instances générées en boucle ni les contrôles qui délèguent l’interaction à un widget partagé. Chaque résultat de recherche des handlers vides et des callbacks explicitement nuls a été vérifié ; les parcours métier importants ont été suivis jusqu’aux providers/repositories.
- Régie : **9 fichiers**, dont 3 pages et 4 routes Next internes ; recensement exhaustif des contrôles écrits dans les trois pages : **32 sites JSX** (4 liens, 9 champs, 18 boutons, 1 sélecteur) et 8 fonctions de requête/action. Les occurrences runtime répétées par bataille ou campagne ne sont pas comptées.
- État observé à la date de l’audit. La fiche backend B-004 Médias est encore « En cours » ; les constats relatifs aux médias peuvent donc évoluer.

### Couverture des routes API et des interfaces

| Domaine API | Routes | Mobile | Régie | Conclusion de l’audit |
|---|---:|---|---|---|
| Authentification, compte et sécurité | 31 | **Partiel, réel** pour inscription, connexion, vérification, défi, Google/Facebook et `/moi` via `auth_gateway.dart`. Les parcours de sécurité de l’écran Paramètres restent locaux. | Aucune page de compte observée ; une route admin de vérification existe côté API. | Les parcours courants d’authentification sont branchés ; la gestion de compte n’est pas raccordée malgré les routes API disponibles. |
| Batailles | 18 | **Non branché** pour les actions du direct : `FakeLiveRepository`; aucune intégration Socket.IO trouvée. | **Partiel, réel** : création/liste, journal d’événements, commandes et moment de vérité par requêtes HTTP. | Les commandes de régie utilisent l’API ; le direct mobile, les votes, le tambour et les cadeaux restent simulés localement. |
| Publications, stories et modération de contenu | 20 | **Non branché** : repositories de démonstration ; publications, interactions et pièces jointes ne sont pas envoyées au serveur. | Aucune page observée dans le périmètre. | Routes API présentes, mais aucun parcours frontend réel identifié. |
| Duels et campagnes sponsorisées | 8 | **Non branché** pour les duels et pronostics ; données/réponses locales. | **Partiel, réel** pour lire/créer/changer l’état d’une campagne. | La régie couvre les campagnes, pas le parcours du duel quotidien. |
| Défis | 11 | **Non branché** : dépôts factices, dont rejoindre un camp en mémoire. | Aucune page observée. | Les routes de défis et de régie n’ont pas de consommateur frontend identifié. |
| Saisons | 5 | **Non branché** : classements et matchs statiques/factices. | Aucune page observée. | API non consommée. |
| Profils | 7 | **Non branché** : données de profil, abonnements et actions locaux. | Aucune page observée. | API non consommée par les interfaces auditées. |
| Médias | 5 | **Non branché** : le choix média du formulaire ne réalise pas un téléversement. | Aucune page observée. | Les routes existent ; l’envoi mobile est incomplet. |
| Modération et blocages | 6 | Le signalement mobile affiche une confirmation locale sans appel API. | Aucune page de modération observée. | Routes présentes sans parcours de modération branché dans les deux interfaces. |
| Notifications | 7 | **Partiel, réel** : boîte, lecture, « tout lire » et préférences. L’enregistrement/révocation de jeton push n’est pas fait. | Aucune page observée. | Les actions de boîte/préférences sont raccordées ; la réception push n’est pas intégrée. |
| Fil | 1 | **Non branché** : le fil actif utilise un repository factice. | Aucune page observée. | `/feed` non consommé par l’application mobile. |
| Gloire et flair | 4 | **Non branché** : verdicts/profils d’exemple et état local. | Aucune page observée. | API non consommée. |
| Verdicts | 3 | **Non branché** : données de démonstration, aucun flux de verdict serveur dans le mobile. | **Partiel, réel** : déclenchement de `/verdicts/battles/:id/truth` depuis la régie. | Le mobile n’est pas raccordé à la révélation serveur ; la régie expose cette commande. |
| Portefeuille | 4 | **Non branché** : `FakeWalletRepository`; recharge explicitement annoncée comme simulée. | Aucune page observée. | Les routes de solde, cadeaux et Google Play ne sont pas consommées par le mobile. |
| **Total HTTP** | **130** | Authentification et notifications seulement, avec les limites ci-dessus. | Batailles et campagnes seulement, avec les limites ci-dessus. | L’API n’est pas entièrement branchée aux interfaces. |

#### Événements temps réel

| Sens | Événements recensés | Consommateur frontend |
|---|---|---|
| Entrants | `battle:join`, `battle:watching`, `battle:vote`, `battle:drum` | Aucun client Socket.IO mobile trouvé. |
| Sortants | `event`, `VERDICT_SEALED`, `VERDICT_REVEALED` | Aucun client Socket.IO mobile trouvé ; la régie recharge les événements de bataille en HTTP. |

Les cadeaux et votes locaux du direct ne sont donc pas des confirmations serveur. Le schéma d’événements existe bien, mais la présence du contrat généré ne signifie pas que le mobile écoute ou émet ces événements.

### Contrôles incomplets, locaux ou sans effet serveur

Priorité élevée = interaction présentée comme une action importante mais non confirmée par le serveur ; priorité moyenne = parcours incomplet ou limité ; priorité basse = indisponibilité clairement annoncée ou contrôle conditionnel.

| Priorité | Écran / contrôle | Évidence source | Constat et impact |
|---|---|---|---|
| Élevée | Duels — vote quotidien | `apps/mobile/lib/features/duels/presentation/duel_providers.dart:52-59`, `apps/mobile/lib/features/duels/data/fake_duel_repository.dart:109-140` | L’action enregistre via le repository factice et renvoie un reçu local ; elle n’appelle pas `/duels/:id/votes`. L’utilisateur ne doit pas interpréter ce vote de démonstration comme un vote réel. |
| Élevée | Grand direct — vote, tambour, cadeaux et événements | `apps/mobile/lib/features/live/presentation/live_providers.dart:16-23`, `apps/mobile/lib/features/live/data/fake_live_repository.dart:82-106,118-184`, `apps/mobile/lib/features/live/presentation/live_page.dart:335-402` | Les actions et événements sont simulés ; aucun Socket.IO n’est branché. Les sons de cadeaux F-018 ne sont déclenchés que par ce flux de démonstration, pas par une confirmation d’un direct serveur. |
| Élevée | Paramètres — compte et sécurité | `apps/mobile/lib/features/settings/presentation/security_pages.dart:160,279-280,343-364,481-493,648,680` | Modifications d’e-mail, mot de passe, 2FA, comptes liés, suppression et demande de vérification créateur changent l’état local et affichent des confirmations sans appel API. Plusieurs routes correspondantes existent côté serveur. |
| Élevée | Assistance et signalement | `apps/mobile/lib/features/help/presentation/help_page.dart:109,145-158,184-187` | « Signalement envoyé » et « Prépare ton message » sont des retours locaux ; le contenu n’est pas transmis, alors que l’API possède des routes de signalement. |
| Élevée | Boutique et portefeuille | `apps/mobile/lib/features/shop/presentation/shop_pages.dart:92-160,327-336,449-458`, `apps/mobile/lib/features/shop/data/fake_wallet_repository.dart:4-5,42-90` | Les recharges sont identifiées comme simulées ; les achats de cadeaux modifient le portefeuille en mémoire et affichent un succès local. Aucun achat ni paiement réel ne passe par les routes API. |
| Moyenne | Publication, médias et interactions | `apps/mobile/lib/features/posts/data/fake_post_repository.dart:143-200`, `apps/mobile/lib/features/posts/presentation/post_pages.dart:944-956,1009-1023,1203-1232` | Publications, likes/commentaires/sauvegardes sont locaux. Le sélecteur média est un booléen, la position affiche un message et « Signaler » n’envoie rien. « Copier le lien » affiche « Lien copié » sans copie visible dans le handler ; WhatsApp est annoncé « bientôt disponible ». |
| Moyenne | Défis et communautés | `apps/mobile/lib/features/challenges/presentation/challenges_page.dart:553-568`, `apps/mobile/lib/features/challenges/presentation/challenge_providers.dart:6-8`, `apps/mobile/lib/features/communities/data/community_repository.dart:17-18,87-95,127-186` | Le provider de défi injecte un repository factice ; rejoindre un camp ou suivre/rejoindre une communauté modifie un état en mémoire, pas l’API. |
| Moyenne | Pronostic d’un duel | `apps/mobile/lib/features/duels/presentation/pronostic_card.dart:46-60,93-99,193-201` | Le choix est enregistré par `setState`; aucun appel réseau. Le bouton désactivé avant le choix est un garde d’état normal, pas un bouton cassé. |
| Basse | Composer — puce « Publication » déjà sélectionnée | `apps/mobile/lib/features/posts/presentation/post_pages.dart:826-830` | Son callback `onSelected: (_) {}` ne fait rien ; appuyer sur la puce active ne change pas l’écran. C’est une interaction inerte de faible impact, contrairement aux puces « Duel » et « Répondre à un défi » qui naviguent. |
| Moyenne | Régie — commande « jury » | `apps/regie/src/app/api/batailles/[id]/[...action]/route.ts:3-17`, `apps/regie/src/app/batailles/page.tsx:88-108,220-245` | Le proxy autorise l’action `jury`, mais aucun contrôle de page ne l’appelle. Il reste à confirmer si l’absence est volontaire pour le périmètre actuel des événements spéciaux. |
| Moyenne | Notifications — destinations | `apps/mobile/lib/features/notifications/presentation/notification_destination.dart:1-13`, `notifications_page.dart:178-185` | Seules les destinations duel, profil, publication, défi et bataille sont mappées ; les autres affichent un message d’indisponibilité. C’est une dégradation explicite, mais la navigation n’est pas complète. |
| Basse | Mot de passe oublié | `apps/mobile/lib/features/auth/presentation/login_screen.dart:125-130` | Le contrôle affiche que la récupération sera bientôt disponible ; il ne déclenche pas la route API de récupération existante. |
| Basse | Rappel de saison et couverture de profil | `apps/mobile/lib/features/seasons/presentation/seasons_page.dart:100-101`, `apps/mobile/lib/features/profile/presentation/profile_page.dart:214-220` | Le rappel annonce une programmation sans action visible ; la modification de couverture est explicitement annoncée comme indisponible. |
| Régie — observation | Actualisation / confirmation de commande | `apps/regie/src/app/batailles/page.tsx:36-37,52-55,106-107,134-136` | Pas d’actualisation périodique observée. Après qu’une commande a répondu avec succès, l’actualisation efface le message et peut le remplacer par une erreur de chargement ; la commande n’est pas pour autant un faux succès. |

### Fonctionnement de la régie

Les trois pages observées disposent de handlers : liste et création des batailles, commandes, journal d’événements, création de campagnes et changement d’état passent par `fetch` vers des routes API internes puis vers l’API NestJS. Les messages de succès métier sont posés après la réponse serveur. Les champs qui changent localement avant la soumission sont des formulaires normaux ; les boutons désactivés sans jeton ou pendant une opération sont des gardes explicites. Aucun bouton sans handler ni handler vide n’a été identifié dans ces trois pages.

#### Complément de l’inventaire mobile

- La recherche porte sur les callbacks Flutter d’interaction usuels (`onPressed`, `onTap`, `onChanged`, `onSelected`, `onRefresh`, etc.) dans `apps/mobile/lib/features/`, `apps/mobile/lib/core/widgets/` et `apps/mobile/lib/app/` ; elle trouve **268 occurrences dans 34 fichiers Dart**. Ce relevé est exhaustif pour ces propriétés de callback dans ces dossiers, mais ne compte pas les occurrences d’un widget créé dynamiquement à l’exécution.
- Un unique callback strictement vide a été confirmé : la puce déjà active « Publication » du composeur (`post_pages.dart:826-830`). Les autres résultats de callback nul sont des désactivations conditionnelles de vote/pronostic ou de sélection selon l’état ; aucune action vide supplémentaire n’a été trouvée dans la recherche.
- Des interactions qui ont une réaction visuelle, mais restent locales ou simulées, sont déjà recensées dans le tableau ci-dessus : votes et pronostics, rejoindre un camp, profil/communautés, likes et publication, direct, portefeuille, compte et sécurité. Un handler présent ne signifie donc pas que l’action est reliée au serveur.
- Le composeur simule aussi l’ajout de média par un booléen et la localisation par un message (`post_pages.dart:944-956`) ; publier enregistre ensuite dans le repository factice et affiche une confirmation de vérification (`post_pages.dart:1009-1023`).

La régie ne présente pas de page de modération, même si des endpoints de modération existent. Cette observation décrit le périmètre frontend actuel ; elle ne conclut pas que chaque route backend doit avoir un bouton.

### Questions et limites à conserver

- **Jury en régie :** faut-il exposer la commande API `jury` dans la régie pour les événements spéciaux, ou l’absence de contrôle est-elle intentionnelle pour la version actuelle ?
- Le décompte exhaustif de tous les contrôles Flutter reste à faire si un chiffre exact par bouton est requis ; les constats mobiles ci-dessus sont documentés et représentatifs, pas une preuve que chaque contrôle a été inspecté.
- Aucun environnement API réel n’a été configuré ni sollicité. L’audit établit le branchement visible dans le code ; il ne confirme ni l’accessibilité d’un déploiement, ni les secrets/configurations d’exécution, ni le comportement réel des fournisseurs de paiement, vidéo, push ou OAuth.
- Les fichiers d’échec golden déjà présents n’ont pas été supprimés ni modifiés ; aucune donnée réelle n’a été consultée.
