# Tycoon Investisseur v13.1 ⚡

Jeu tycoon immobilier inspiré de « Ville des Investisseurs » (Investor City) sur Roblox.
Le fichier **`TycoonInvestisseur.rbxlx`** est une place Roblox complète, prête à ouvrir.

## Installation (2 minutes)

1. Ouvre **Roblox Studio**.
2. `File` → `Open from File...` et choisis `TycoonInvestisseur.rbxlx`.
3. Appuie sur **Play** pour tester.
4. Pour publier : `File` → `Publish to Roblox As...`.

> 💾 Pour que la sauvegarde fonctionne, active `Game Settings` → `Security` → **Enable Studio Access to API Services** (nécessite que la place soit publiée). Sans ça, le jeu marche quand même mais sans sauvegarde.

## Le gameplay

Tu commences avec **500 $** et deviens le plus gros investisseur de la ville :

| Touche | Action |
|--------|--------|
| **E** | Acheter une parcelle libre → ensuite, collecter le loyer qui s'accumule (ou entrer en co-propriété) |
| **T** | Améliorer un bâtiment (+50 % de loyer par niveau, 5 niveaux max) |
| **Q** | Revendre un bâtiment (60 % de l'investissement récupéré) |
| **F** | Co-propriété : ouvre ton bâtiment à un ami (il paie 40 %, revenus 50/50) |

- Les loyers s'accumulent automatiquement jusqu'à **10 minutes** d'avance.
- Les loyers du **soir (18 h–23 h)** sont multipliés par **1,5**.
- **Sauvegarde automatique** (DataStore) : argent, banque, crédit, assurance, bâtiments, phases, boutiques, co-propriétés, réincarnations et codes.

## Nouveautés v13.1 — Grandes rues, quartiers distinctifs et flèche de tutoriel 🛣️

- **🛣️ Grandes routes élargies** avec **marquages pointillés** et **passages piétons blancs** à chaque carrefour.
- **🎨 Quartiers très distinctifs** : chaque quartier a désormais son **sol coloré géant**, des **arches d'entrée** au-dessus des routes (Populaire, Affaires, Premium, Industriel, Aéroport, Champ d'énergie, Centre d'affaires) et des **drapeaux géants** aux coins de la ville.
- **➡️ Flèche de tutoriel 3D** : un faisceau lumineux + une flèche néon qui **flotte et rebondit au-dessus de ta cible** (la parcelle à acheter, puis ton bâtiment à collecter/améliorer) — plus jamais perdu ! Elle disparaît quand le tutoriel est terminé.
- **🏢 Bâtiments aux silhouettes plus marquées** : fenêtres en étages réguliers (jusqu'à 5 bandes lumineuses), **étage en retrait + héliport** sur les grands bâtiments, **blocs techniques** sur les toits des petits.

## Nouveautés v13 — Réseau électrique, publicité, OVNI et ponton balnéaire ⚡

- **⚡ Réseau électrique** (nouveau quartier au nord-est) : **3 nouvelles centrales**, chacune rapporte **+2 % de loyer sur tous tes bâtiments** en plus de son propre revenu :
  - **Éolienne géante** 500 000 $ (3 000 $/loyer) — mât, nacelle et 3 pales
  - **Centrale solaire** 1 200 000 $ (8 000 $/loyer) — rangées de panneaux inclinés
  - **Centrale nucléaire** 4 000 000 $ (20 000 $/loyer) — tours de refroidissement et dôme
- **📺 Campagnes publicitaires** (bouton *Pub 50k*) : paie 50 000 $ et gagne **+20 % de loyers pendant 3 minutes**.
- **🛸 Invasion d'OVNI** : toutes les 7 minutes, un disque volant traverse la ville en lâchant **5 gemmes extraterrestres** (5 000–15 000 $ + 30 XP chacune) !
- **🏖️ Ponton balnéaire** : plateforme en bois sur le lac (téléporteur près du quai) avec palmiers, parasols, plongeoir et 2 nouvelles parcelles :
  - **Club de plage** 900 000 $ (5 000 $/loyer) — parasols, palmiers et piscine
  - un **terrain vide** constructible
- **⚙️ 3 nouvelles commandes admin** : centrales gratuites, pub gratuite (5 min), invasion d'OVNI.

## Nouveautés v12 — Course, marché noir, cirque, dividendes et vote de la ville 🏁

- **🏁 Circuit de course** : ligne de départ au sud de la ville, **5 checkpoints néon** à traverser dans l'ordre puis sprint retour ! Récompenses selon ton temps (jusqu'à **35 000 $ + 10 000 $ de bonus record**, +40 XP). Ton meilleur temps est sauvegardé.
- **🕵️ Marché noir** : une ruelle secrète (sud-ouest, lanterne violette) où un receleur vend des objets rares :
  - **Aimant à loyers** 100 000 $ — encaisse un loyer pour toi chaque minute, pour toujours
  - **Montre dorée** 250 000 $ — +5 % de loyer sur TOUS tes bâtiments, pour toujours
  - **Coffre mystérieux** 75 000 $ — un pari entre 10 000 $ et 200 000 $, à rejouer !
- **🎪 Cirque itinérant** : toutes les 10 minutes, le cirque s'installe dans un quartier au hasard → **+25 % de loyer** dans ce quartier pendant 3 minutes.
- **💰 Dividendes de bourse** : chaque action détenue rapporte **0,4 % de sa base toutes les 2 minutes**, automatiquement.
- **🗳️ Vote de la ville** : toutes les 8 minutes, la ville vote (panneau en haut à droite) entre 3 bonus collectifs : *Nuit des loyers x2*, *Pluie de 8 coffres cadeaux* ou *Averse de météorites*. Le gagnant s'applique à tout le monde !
- **⚙️ 3 nouvelles commandes admin** : installer le cirque, lancer un vote, objets du marché noir offerts.

## Nouveautés v11 — Centre d'affaires, agents immobiliers, objectifs et météorites 🏢

- **🏢 Centre d'affaires** : nouvelle esplanade à l'est de la ville (téléporteur près du spawn) avec **4 nouveaux bâtiments très chers** :
  - **Palais des congrès** 6 000 000 $ (20 000 $/loyer) — dôme, sphère néon et drapeaux
  - **Banque d'investissement** 10 000 000 $ (35 000 $/loyer) — colonnes de marbre et coffre géant
  - **Mégapole de cristal** 18 000 000 $ (52 000 $/loyer) — constructible sur un terrain vide via le menu Construire
  - **Tour Infinity** 30 000 000 $ (80 000 $/loyer) — le bâtiment le plus cher du jeu, sections tournantes et pointe laser
- **👔 Agents immobiliers** (bouton Agents ou téléphone) : embauche jusqu'à 3 agents (Stagiaire 25 000 $ / 45 s, Agent junior 150 000 $ / 30 s, Courtier d'élite 600 000 $ / 15 s) qui **encaissent automatiquement tous tes loyers prêts**, même quand tu es loin. Sauvegardés.
- **🎯 Objectifs de progression** (bouton Objectifs) : 10 objectifs (premier achat, 5 bâtiments, millionnaire, niveau 5, revente, bourse, contrat, pêche, 10 000 000 $…) avec des récompenses en $ et XP à réclamer. Sauvegardés.
- **🌠 Pluie de météorites** : toutes les 6 minutes, 6 météores tombent sur la ville — cours les attraper pour 2 000–9 000 $ + 25 XP chacun !
- **📰 Bandeau d'actualités économiques** : les gros titres défilent sous le bandeau principal.
- **⚙️ 3 nouvelles commandes admin** : pluie de météorites, embaucher les 3 agents, accomplir tous les objectifs.

## Nouveautés v10 — Usines avancées, nouvelles villes et admin étendu 🏭

- **🏭 2 usines avancées** avec production plus rentable :

  | Usine | Prix | Article produit |
  |-------|------|-----------------|
  | Raffinerie (cuves, flamme) | 1,5M $ | 400 $/article |
  | Usine high-tech (cube de verre, néons) | 3,5M $ | 800 $/article |

  3 nouvelles parcelles d'usines dans le quartier Industriel (65–67). À 800 $/article × 60 articles = **48 000 $ par vente** (× niveau !).
- **🌆 Ville Futura** (3 réincarnations) : ville flottante high-tech à l'ouest (y = 60) avec tours néon cyan, 2 villas premium + 1 terrain. Portail d'accès près du spawn.
- **🚀 Colonia** (5 réincarnations) : cité spatiale au loin (y = 100) sous un dôme étoilé — tour dorée, résidences royales + 1 terrain. La ville ultime !
- **👑 5 nouvelles commandes admin** (code `*Mmmmm@19Lllll@14`) : **Boost x2** (10 min), **Remplir mes usines** (60 articles chacune), **Bourse +20 %** (tous les cours montent), **10 cristaux** dans le désert, **Basculer jour/nuit**.
- Mini-carte élargie avec les 10 nouvelles parcelles (usines + Futura + Colonia).

## Nouveautés v9 — Téléphone, entreprises, pêche et cristaux 📱

- **📱 Téléphone in-game (touche P)** : heure du jeu, météo en direct, ton argent, et des raccourcis vers tous les panneaux (Banque, Bourse, Contrats, Stats, Carte, Classement, Progression, Codes).
- **💼 Rue des Commerçants** : 5 entreprises à acheter avec **revenu passif** payé chaque minute, améliorables jusqu'au niveau 5, avec **clients PNJ** qui entrent dedans :

  | Entreprise | Prix | Revenu/min |
  |------------|------|------------|
  | Boulangerie | 25k $ | 400 $ |
  | Café | 60k $ | 900 $ |
  | Salle de sport | 150k $ | 2 000 $ |
  | Salon de coiffure | 300k $ | 3 800 $ |
  | Garage auto | 800k $ | 9 000 $ |

- **🎣 Pêche au lac** : un quai de pêche au bord de l'eau — lance la ligne (E) et attends 3 s : Petit poisson (250 $), Poisson (800 $), Gros poisson (2 500 $) ou **POISSON LÉGENDAIRE (15 000 $ + 50 XP)**. Record personnel sauvegardé !
- **💎 Cristaux du désert** : des cristaux néon (3 000–8 000 $) apparaissent toutes les 90 s dans la zone déserte — cours-y vite pour les extraire !

## Nouveautés v8 — Bourse, saisons, taxi aérien, hôtels, industrie et aéroport 🏦

- **🏦 Bourse immobilière** : nouveau bouton **Bourse** — achète/vend des actions des **10 quartiers** (Populaire, Affaires, Premium, Gratte-ciel, Culturel, Commerce, Village, Loisirs, Industriel, Aéroport). Les cours changent toutes les 10 s avec le marché : achète bas, vend haut ! Portefeuille sauvegardé.
- **🏆 Saisons complètes** : Hiver (+8 %), Printemps (+5 %), Été (+12 %), Automne (+6 %) — décor changeant (bonhommes de neige, fleurs, parasols, feuilles), panneau de saison à l'entrée, et un **événement de saison toutes les 4 min** : Pluie de fleurs (+15 %), Vague de chaleur (+25 %), Nuit d'Halloween (citrouilles à 15 000 $), Marché de Noël (cadeaux à 12 000 $).
- **🚁 Taxi aérien** : 4 héliports (Centre-ville, Plateau Est, Île de Luxe, Quartier des Loisirs) — 500 $ le vol instantané vers l'arrêt suivant.
- **🏢 Hôtels avec clients PNJ** : toutes les 15 s, des clients marchent jusqu'à tes Hôtels, prennent une chambre et **paient 150 $ × niveau** directement dans ta poche.
- **🏢 2 nouveaux quartiers (10 au total !)** :

  | Quartier | Emplacement | Parcelles |
  |----------|-------------|-----------|
  | Industriel (nord-est) | usines + entrepôts + terrain | 53–58 |
  | Aéroport (sud-est) | hangar, tour, concession + 3 terrains | 59–64 |

- **4 nouveaux bâtiments** : Entrepôt (40k/1 500), **Hangar d'avion** (600k/5 000), Tour de contrôle (300k/3 000), **Concession de voitures** (200k/4 000).
- **🏭 Usines qui produisent** : chaque Usine ou Entrepôt produit **+1 article toutes les 8 s** (max 60). Appuie sur **R** devant pour **vendre la production** (150 $ × articles × niveau) !
- **✈️ Hangar → Boutique d'avion** : achète un Hangar d'avion et une **boutique d'avion apparaît automatiquement** à côté — un client y achète un avion toutes les 4 min (**+100 000 $**).
- **🔧 Décor unique par quartier** : jardinet fleuri (Populaire), bannière bleue (Affaires), fontaine (Premium), parvis doré (Gratte-ciel), statue (Culturel), totem promo (Commerce), puits (Village), ballon de plage (Loisirs), fûts (Industriel), radar (Aéroport).
- **👑 Code admin secret** : entre `*Mmmmm@19Lllll@14` dans le panneau Codes → panneau Admin avec **+100 000 000 $**, **+1 réincarnation**, **fête dans toute la ville**, et accès aux zones sans réincarnation.

## Nouveautés v7 — Contrats, quartier des Loisirs et Grande Roue 🎡

- **Contrats immobiliers (missions)** : nouveau bouton **Contrats** en bas à gauche. 6 contrats à enchaîner (collecter des loyers, construire sur des terrains vides, améliorer au niveau 3 puis 5, atteindre 1M $) avec récompenses en argent + XP, sauvegardés. Récompense totale : **220 000 $ + 520 XP**.
- **4 nouveaux bâtiments de loisirs** :

  | # | Bâtiment | Prix | Loyer/min | Décor |
  |---|----------|------|-----------|-------|
  | 26 | Camping | 15k $ | 600 $ | Tentes, feu de camp, lampion |
  | 27 | Zoo | 1,8M $ | 8 000 $ | Enclos, girafe, bassin |
  | 28 | Aquaparc | 2,5M $ | 10 000 $ | Piscine, toboggans, seau géant |
  | 29 | Centre spatial | 5M $ | 15 000 $ | Fusée, tour de lancement, rampe |

- **Quartier des Loisirs au nord** (nouveau plateau relié par une route, indices 47–52) : Camping, Zoo, Aquaparc, Centre spatial + **2 terrains à bâtir**. Visible sur la mini-carte (M).
- **Grande Roue communautaire** 🎡 : un projet urbain à financer ensemble — fais des dons de 10 000 $ à la boîte rouge près de la roue (E). Quand les **500 000 $** sont réunis : la roue tourne, feux d'artifice, et **tous les loyers de la ville gagnent +10 % pour tout le monde, pour toujours**. Le projet est sauvegardé pour tous les serveurs.

## Nouveautés v6 — Bâtiments, quartiers et terrains à construire 🏗️

- **7 nouveaux bâtiments** :

  | # | Bâtiment | Prix | Loyer/min |
  |---|----------|------|-----------|
  | 19 | Terrain vide | 500 $ | — (à construire !) |
  | 20 | Kiosque | 400 $ | 20 $ |
  | 21 | Station-service | 120k $ | 1 600 $ |
  | 22 | Pharmacie | 90k $ | 1 200 $ |
  | 23 | Supermarché | 350k $ | 2 400 $ |
  | 24 | Cinéma | 800k $ | 4 500 $ |
  | 25 | Musée | 1,5M $ | 7 000 $ |

- **Achète un terrain vide (500 $) puis construis ce que tu veux dessus** : appuie sur **E** devant ton terrain → un menu s'ouvre avec tout le catalogue (Maison à Pyramide d'or). Le prix suit le marché du moment. Chaque bâtiment a son décor : auvent rayé du kiosque, pompes et auvent de la station-service, croix verte de la pharmacie, facade vitrée + caddies du supermarché, marquise lumineuse + écran du cinéma, fronton + obélisque doré du musée.
- **3 nouveaux quartiers à l'est** (nouveau plateau d'herbe relié par une route, indices 38–46) :

  | Quartier | Bâtiments |
  |----------|-----------|
  | Quartier Culturel | Cinéma, Musée, 1 terrain à bâtir |
  | Quartier du Commerce | Station-service, Pharmacie, Supermarché |
  | Quartier Village | 2 kiosques pas chers, 1 terrain à bâtir |

- **5 terrains vides au total** : 3 dans la ville de base (parcelles 6, 12 et 24) + 2 dans les nouveaux quartiers. Ils sont sauvegardés : si tu achètes un terrain sans construire, il est encore là à ton retour.
- Mini-carte (M) mise à jour avec les 9 nouvelles parcelles de l'est.

## Nouveautés v5 — Formes, tutoriel et quartiers 🏗️

- **Vraies formes de bâtiments** : chaque type a maintenant sa propre architecture — maison avec toit à deux pentes, immeubles avec balcons, magasins avec vitrine + auvent + enseigne néon, restaurant avec terrasse et parasols, hôtel avec marquise et drapeaux, tours avec étage en retrait et flèche, mégapole à tours jumelles, usine avec cheminée, historique à dôme et colonnes, hôpital avec croix néon, école avec préau, caserne avec porte de garage, bâtiments de luxe à colonnes dorées.
- **Tutoriel de départ** : bandeau d'objectif en haut de l'écran — ① acheter ta première Maison (E) → ② collecter le loyer (E) → ③ améliorer (T) → **bonus de 5 000 $** + 50 XP. Sauvegardé, message de bienvenue à l'arrivée.
- **4 quartiers par prix** (panneaux dorés à l'ouest) :
  | Quartier | Ligne | Bâtiments | Prix |
  |----------|-------|-----------|------|
  | Populaire | nord | Maison, Immeuble, Magasin | 1k–15k $ |
  | Des Affaires | centre-nord | Magasin, Restaurant, Hôtel | 15k–150k $ |
  | Premium | centre-sud | Hôtel, Tour de bureaux, Gratte-ciel | 150k–1M $ |
  | Des Gratte-ciel | sud | Gratte-ciel, Mégapole | 1M–2M $ |
- **2 000 $ au départ** (au lieu de 500) : de quoi acheter ta première Maison directement.

## Nouveautés v4 — Ville vivante 🚗 (51–60)

| # | Fonctionnalité | Détail |
|---|----------------|--------|
| 51 | 🚶 PNJ animés | Des passants marchent jusqu'aux portes des bâtiments puis « entrent » (fondu) |
| 52 | 🚦 Feux rouges | Feux tricolores aux carrefours et voitures intelligentes qui s'arrêtent au rouge |
| 53 | 🚇 Métro | 2 stations, escaliers, tunnel de verre, rame qui fait la navette, liaison rapide entre stations |
| 54 | 🚁 Hélicoptères | 2 hélicoptères patrouillent le ciel, rotors en rotation |
| 55 | 🐦 Oiseaux & pigeons | Oiseaux qui volent en cercle + pigeons sur la place |
| 56 | 🌦️ Météo | Cycle aléatoire : ciel dégagé, pluie, neige, orage avec éclairs |
| 57 | 🚚 Livraisons | Camions qui s'arrêtent 3 s devant les commerces |
| 58 | 🚨 Urgences | Camion de pompiers lors des incendies, ambulance lors des séismes (gyrophares) |
| 59 | 👥 Foules | Badauds regroupés devant les bâtiments de niveau 4+ |
| 60 | 💡 Éclairage public | Lampadaires qui s'allument automatiquement la nuit (18 h–6 h) |

## Nouveautés v4 — Exploration & Monde 🗺️ (61–70)

| # | Fonctionnalité | Détail |
|---|----------------|--------|
| 61 | 🏙️ Nouvelle ville | L'**île de luxe** (parcelles 2 M$ → 10 M$) se débloque à la 1re réincarnation ; la **cité flottante** (jusqu'à la Pyramide d'or 25 M$) à la 2e |
| 62 | ⛴️ Île de luxe | Bateau qui fait la navette + téléporteur sur le quai du port |
| 63 | 🎰 Sous-sol | Parking souterrain + **casino** (mise 10 k$ : 5 % jackpot 90 k$, 35 % gain 22 k$) |
| 64 | 🧗 Parkour des toits | Plateformes au nord-est : touche la boule dorée pour **5 000 $/jour** |
| 65 | 💎 Coffres cachés | 5 coffres (ville, quai, désert, île, sous-sol) : **2 000 $** chacun, 3/jour |
| 66 | 🏜️ Zone déserte | Terrains à 800 $ à l'ouest : chaque dollar investi augmente les loyers de TES bâtiments (jusqu'à ×2,5) |
| 67 | 👻 Quartier fantôme | 2 immeubles à prix cassé (-60 %) : rénove les deux au niveau 3 → **prime de 250 000 $** |
| 68 | ☁️ Cité flottante | Plateforme dans le ciel (2 réincarnations requises) |
| 69 | ✨ Téléporteurs | Bornes néon entre centre-ville, port, île, cité flottante, désert et sous-sol |
| 70 | 🗺️ Mini-carte | Bouton **Carte** ou touche **M** : tes propriétés en or, loyers prêts en vert, ton pion en blanc, météo affichée |

## Nouveautés v4 — Interface & QoL 📊 (71–80)

| # | Fonctionnalité | Détail |
|---|----------------|--------|
| 71 | 🎥 Vue drone | Touche **C** : caméra cinéma qui orbite au-dessus de la ville (clic ou C pour sortir) |
| 72 | ⬇️ Flèches de loyer | Panneau vert « LOYER PRÊT ! » au-dessus de chaque bâtiment à collecter |
| 73 | 📈 Statistiques | Panneau **Stats** : collecte totale, dépenses, reventes + graphique de richesse |
| 74 | 📜 Journal d'activité | Historique horodaté des achats, ventes, coffres, casino, événements |
| 75 | 🧮 Calculatrice ROI | Dans le panneau Stats : prix + revenu/min → temps de remboursement et %/h |
| 76 | 🔔 Notification loyer | Son « ping » dès qu'un nouveau loyer est prêt |
| 77 | 🌍 Traduction | Bouton **Langue** : FR / EN / ES pour tous les boutons du HUD |
| 78 | 🖥️ Mode performances | Bouton **Graphismes** : ombres, halo, météo et foules désactivés (petites configs) |
| 79 | 🙈 Masquer les joueurs | Bouton **Masquer joueurs** pour jouer tranquillement |
| 80 | 💰 Historique de revente | Prix payé vs prix vendu pour chaque bâtiment revendu, avec le gain/perte |

## Nouveautés v3 — Événements 🎲

| # | Événement | Détail |
|---|-----------|--------|
| 21 | 🔥 Incendie | Extincteur manuel : cours sur le feu et **maintiens R** dans les 20 s pour sauver le bâtiment (sinon l'assurance ou la caserne) |
| 22 | 🌍 Tremblement de terre | Endommage plusieurs bâtiments + secousse d'écran |
| 23 | ✊ Manifestation | Bloque la collecte d'un quartier pendant 2 min |
| 24 | 🧳 Vague de touristes | Loyers **×3 pendant 5 min** |
| 25 | 📉 Effondrement du marché | Prix de revente en chute (30 %) pendant 3 min |
| 26 | ⭐ Célébrité | Le quartier voisin gagne **+50 % de loyers** pendant 5 min |
| 27 | 🎁 Mystery Box | 50 k$ → un **bâtiment aléatoire offert** sur une parcelle libre ou un cash prize |
| 28 | 🎄 Événements saisonniers | Noël : neige, sapin, décorations · Halloween : ambiance violette, citrouilles (selon le mois réel) |
| 29 | 📋 Quête quotidienne | Renouvelée chaque jour, récompense en cash (panneau Progression) |
| 30 | 🎰 Roulette quotidienne | Bonus de connexion qui grandit avec ton **streak de jours** |

## Nouveautés v3 — Progression & Récompenses 🏆

| # | Système | Détail |
|---|---------|--------|
| 31 | ⭐ Niveaux de joueur | XP gagnée à chaque action (achat, loyer, amélioration…), +1 point de compétence par niveau |
| 32 | 🏅 Trophées | 10 trophées affichés dans une **vitrine** (panneau Progression) |
| 33 | 👑 Titres de noblesse | Propriétaire → Magnat → Baron → **Empereur Immobilier** (selon ta richesse) |
| 34 | 🌳 Arbre de compétences | Loyer +10 %, Revente +10 % ou Vitesse par point dépensé |
| 35 | 🐕 Pets | Chien de garde (+5 % loyer) et Hibou comptable (+12 %) qui te suivent |
| 36 | 🛴 Montures | Vélo (vitesse 22) et Scooter (vitesse 28) |
| 37 | 🔋 Boosts | **×2 loyer pendant 10 min** pour 20 k$ |
| 38 | 🔥 Streak de collecte | Collecte sans interruption = bonus croissant (jusqu'à +100 %) |
| 39 | 🎖️ Badges Roblox | Prêts à s'activer : crée tes badges et ajoute leurs ids dans le script serveur (`BADGE_IDS`) |
| 40 | 🎊 Paliers de richesse | 1M, 10M, 50M, 100M $ → **confettis et feu d'artifice** pour tout le serveur |

## Nouveautés v3 — Personnalisation 🎨

| # | Fonction | Détail |
|---|----------|--------|
| 41 | 🎨 Couleur des bâtiments | 8 couleurs au choix par bâtiment |
| 42 | 🎄 Décorations saisonnières | Achetables par bâtiment (bonhomme de neige à Noël, citrouille à Halloween) |
| 43 | 📢 Panneaux publicitaires | Ton propre texte sur un panneau sur ton toit |
| 44 | 🏷️ Noms de bâtiments | Nomme tes bâtiments, visible par tous |
| 45 | 🏢 Skins | Classique, Moderne, Futuriste (matériaux et couleurs changent) |
| 46 | 🌿 Jardins et piscines | +8 % / +15 % de loyer par bâtiment |
| 47 | 👗 Tenues | Tenue dorée, émeraude, rubis (achetées avec l'argent du jeu) |
| 48 | 💜 Condo VIP | Salon privé en verre sur le toit, +20 % de loyer |
| 49 | 🚁 Hélicoptère | Garé sur ton plus grand immeuble + **vol libre avec G** |
| 50 | 🚗 Voiture personnelle | 3 styles (sportive, limousine, électrique), conduisible près du spawn |

## Les nouveautés v2 (rappel)

### Bâtiments & Ville

| Nouveauté | Détail |
|-----------|--------|
| 🏥 Hôpital, 🏫 École, 🚒 Caserne | Bâtiments de service (parcelles dédiées) |
| ✈️ Aéroport | Super-projet en **5 phases** à 400 000 $ chacune → 6 000 $/min une fois terminé, avion animé |
| ⚓ Port | Zone d'eau avec **2 cargos animés** |
| ⚽ Stade | Loyers **×3 le Samedi** du cycle |
| 🏬 Centre commercial | Achat du centre (200 k$) → 4 **boutiques louables individuellement** (40 k$ chacune, 300 $/min) |
| 🏗️ Gratte-ciel animé | Construction en phases : échafaudages → structure → façade vitrée |
| 🏛️ Quartier historique | Non rénovable, mais très rentable |
| 🏭 Zone industrielle | Loyers élevés mais **pollution : -15 % sur les voisins** |
| 🎡 Parc d'attractions | **Montagnes russes animées** |
| 🏨 Hôtel | Revenus **aléatoires selon l'occupation** (mise à jour toutes les 30 s) |

### Économie & Gameplay

| # | Mécanique | Détail |
|---|-----------|--------|
| 11 | 📈 Marché dynamique | Les prix et loyers montent/descendent (Crise ×0,6 → Boom ×1,8), mis à jour toutes les 10 s |
| 12 | 🏦 Taux d'intérêt | Dépôt bancaire à **1 %/min** |
| 13 | 💳 Crédit immobilier | Emprunt (plafond selon tes revenus), remboursement **automatique**, intérêts 2 %/min |
| 14 | 🛡️ Assurance | Protège tes bâtiments des **incendies** (prime 1 %/min du revenu) |
| 15 | 🧾 Taxes municipales | 30 $/min par bâtiment + 20 $/min par niveau |
| 16 | 💸 Inflation | Les prix montent avec la richesse totale du serveur |
| 17 | 📊 Fiscalité optimizer | Mini-jeu toutes les 5 min : 3 déclarations, la plus risquée peut rapporter ×7… ou une amende |
| 18 | 🌙 Loyers du soir | +50 % entre 18 h et 23 h |
| 19 | 👥 Co-propriété | À deux (touche F), revenus 50/50 |
| 20 | 🔨 Enchères | Parcelles rares mises aux enchères toutes les 5 min entre joueurs (enchère sécurisée) |

## Codes promo (bouton « Codes »)

| Code | Récompense |
|------|------------|
| `BIENVENUE` | 5 000 $ |
| `TYCOON2025` | 25 000 $ |
| `INSANE50KLIKS` | 50 000 $ |
| `MEGAPOLE` | 100 000 $ |
| `VILLE200K` | 200 000 $ |

Chaque code n'est utilisable qu'une fois par joueur.

## Les autres systèmes (v1.1)

- **Collecter tout** : un bouton pour récupérer tous les loyers d'un coup.
- **Réincarnation** : à partir de 1 M$, repars de zéro et gagne **+25 % de revenus permanents** (coût double à chaque fois, cumulable).
- **Classement mondial** : le top 10 des investisseurs les plus riches.
- **Ville vivante** : voitures et piétons, cycle jour/nuit (une journée = 6 min).
- **Revenus hors ligne** : 50 % du revenu pendant ton absence (2 h maximum).

## Structure du projet

```
TycoonInvestisseur.rbxlx        ← place complète à ouvrir dans Studio
src/TycoonServeur.server.lua    ← logique serveur (ville, économie, banque, enchères…)
src/TycoonInterface.client.lua  ← interface joueur (HUD, banque, fiscalité, enchères…)
build_place.py                  ← script qui régénère le .rbxlx depuis les sources
```

Les scripts sont déjà intégrés dans le `.rbxlx` (`ServerScriptService/TycoonServeur` et
`StarterPlayerScripts/TycoonInterface`) : rien à copier-coller.
