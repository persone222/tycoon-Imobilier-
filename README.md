# Tycoon Investisseur v2 🏙️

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

## Nouveautés v2 — Bâtiments & Ville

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

## Nouveautés v2 — Économie & Gameplay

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
