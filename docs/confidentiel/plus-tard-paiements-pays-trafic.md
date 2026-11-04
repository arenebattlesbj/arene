# Plus tard : paiements, conquête des pays, trafic (CONFIDENTIEL)

Questions du fondateur, 4 novembre 2026. Réponses de Claude, à retravailler ensemble **après les lots 0 à 10** ([idées en attente](../idees-en-attente.md)). À relier à la [stratégie](strategie-protection-et-conquete.md), section 3 (la conquête).

---

## 1. Les paiements, notre avantage face à un concurrent

- **Notre force :** voter est gratuit. Personne n'a besoin de payer pour participer : Arène peut grandir dans un pays avant même d'y avoir un moyen de paiement. Un concurrent qui vit des votes payants ne gagne de l'argent que là où le paiement fonctionne.
- **Pour les cadeaux et les recharges :** un agrégateur qui couvre plusieurs pays avec un seul contrat.
  - **CinetPay** : de 9 à 12 pays d'Afrique francophone selon les sources, agréé par la BCEAO en août 2025.
  - **FeexPay** : entreprise béninoise, agréée par la BCEAO en septembre 2025, présente dans 6 pays.
  - **FedaPay** : entreprise béninoise, déjà retenue pour le Bénin (D-009).
  - **Flutterwave**, plus tard, pour les pays anglophones.
- **Règle :** on bat un concurrent en étant meilleur pour le public, jamais en lui nuisant.
- **À décider :** quel agrégateur pour le Bénin, puis pour l'Afrique de l'Ouest ; les frais réels, à lire sur les grilles officielles (les sources trouvées ne sont que des estimations).

## 2. Stripe et les cartes bancaires

- Stripe n'ouvre pas de compte de paiement standard aux entreprises du Bénin. Paystack, qui appartient à Stripe, couvre le Nigeria, le Ghana, l'Afrique du Sud, le Kenya et la Côte d'Ivoire. **À vérifier sur stripe.com/global avant toute décision.**
- Dans l'application, Google Play impose sa facturation pour les crédits (D-009) : Stripe en est exclu de toute façon.
- Peu de Béninois ont une carte bancaire. Les agrégateurs africains acceptent aussi Visa et Mastercard, en plus de Mobile Money.
- **Piste pour plus tard :** une entreprise ou une filiale dans un pays couvert par Stripe ou Paystack, pour encaisser les cartes de la diaspora.

## 3. Couvrir tous les pays : la méthode de Facebook

Ce qui a fait le succès mondial de Facebook :

1. **Gratuit pour l'utilisateur, payé par les annonceurs** : pas besoin de moyen de paiement local pour grandir.
2. **Facebook Lite** : une version légère pour les petits téléphones et les réseaux faibles.
3. **Plus de 100 langues**, traduites en partie par la communauté.
4. **Des accords avec les opérateurs** pour une data gratuite (Free Basics).
5. **Des équipes locales** de vente publicitaire dans les grands pays.

Ce qu'Arène fait déjà, ou prévoit :

- le vote gratuit, payé par les marques ;
- une application légère et un mode léger ;
- le fon et le yoruba (idée 2.1) ;
- la conquête pays par pays (stratégie, section 3).

**Google Play suffit-il ?** Il rend Arène téléchargeable presque partout et permet de payer par carte. Mais :

- au Bénin, il n'accepte que Mastercard, d'où Mobile Money ;
- pour les iPhone, il faudra aussi l'App Store ;
- être disponible ne veut pas dire être utilisé : il faut dans chaque pays des créateurs, un sponsor et un paiement locaux.

**À décider :**

- un accord avec un opérateur (MTN, Moov) pour une data gratuite ou réduite sur Arène ;
- quand publier sur l'App Store ;
- l'ordre des langues.

## 4. Un serveur qui tient le trafic

Aucun serveur ne supporte « n'importe quel » trafic : on le construit pour grandir en ajoutant des machines.

- **Aujourd'hui :** le PC du fondateur avec le tunnel. Il suffit pour le pilote de 100 personnes, pas pour le lancement public. Il faudra passer chez un hébergeur en ligne (choix en attente dans la stratégie, section 6).
- **Plusieurs copies du serveur** derrière un répartiteur. Le serveur ne garde rien en mémoire : tout est dans PostgreSQL et Redis. Il faut l'adaptateur Redis de Socket.IO pour le temps réel sur plusieurs machines.
- **Médias hors du serveur :** stockage S3 et CDN (déjà prévu dans [architecture.md](../architecture.md)).
- **Base de données :** un pool de connexions, puis des copies en lecture pour le fil quand la charge l'exige.
- **Le pic de 21 h est prévisible :** on ajoute des machines vers 20 h 30 et on les retire après. Le verdict part chiffré à l'avance, et seule la clé est envoyée au boum (architecture, « Cérémonie sans fuite »).
- **Mode dégradé :** en cas de surcharge, la cérémonie passe en version légère plutôt que de tomber.
- **Tests de charge :** 10 000 connexions avant la Saison 1 (déjà prévu), puis davantage avant chaque nouveau pays.
- **Surveillance et alertes** : temps de réponse, erreurs, connexions temps réel.
- **Coût :** on ne paie la puissance que lorsqu'on en a besoin.

**À décider :**

- l'hébergeur (prix, serveurs proches de l'Afrique de l'Ouest) ;
- le CDN ;
- l'outil de test de charge ;
- le seuil d'alerte.

---

## Sources (recherche du 4 novembre 2026)

- Stripe et l'Afrique : https://thecondia.com/stripe-africa-payments-tax-2025/ ; https://startupowl.com/setup/stripe-unsupported-countries
- Paystack par pays : https://mctaba.com/learn/paystack/paystack-by-country-nigeria-ghana-south-africa-kenya-rwanda-cote-d-ivoire ; https://paystack.com/blog/company-news/civ-rwanda-egypt-beta
- Agrément BCEAO de CinetPay : https://digitalmag.ci/la-fintech-cinetpay-africa-sa-obtient-son-agrement-detablissement-de-paiement/
- Agrément BCEAO de FeexPay : https://osiris.sn/services-de-paiement-feexpay-et-cinetpay-decrochent-leurs-agrements-aupres-de.html
- Agrégateurs en Afrique de l'Ouest (sources d'un intégrateur, à vérifier) : https://kolonell.com/fr/blog/choisir-agregateur-mobile-money-afrique-ouest-2026 ; https://kolonell.com/fr/blog/guide-paiement-mobile-benin-cotonou-mtn-moov-celtiis-2026
