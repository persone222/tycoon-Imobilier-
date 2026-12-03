# Tycoon Investisseur 🏙️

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
| **E** | Acheter une parcelle libre → ensuite, collecter le loyer qui s'accumule |
| **T** | Améliorer un bâtiment (+50 % de loyer par niveau, 5 niveaux max) |
| **Q** | Revendre un bâtiment (60 % de l'investissement récupéré) |

- Les loyers s'accumulent automatiquement jusqu'à **10 minutes** d'avance, même déconnecté du panneau.
- **8 types de bâtiments** répartis sur 24 parcelles :

| Bâtiment | Prix | Revenu |
|----------|------|--------|
| Maison | 1 000 $ | 15 $/min |
| Immeuble | 5 000 $ | 60 $/min |
| Magasin | 15 000 $ | 150 $/min |
| Restaurant | 50 000 $ | 400 $/min |
| Hôtel | 150 000 $ | 1 000 $/min |
| Tour de bureaux | 400 000 $ | 2 500 $/min |
| Gratte-ciel | 1 000 000 $ | 6 000 $/min |
| Megapole | 2 000 000 $ | 12 000 $/min |

- **Sauvegarde automatique** (DataStore) : argent, bâtiments, niveaux, réincarnations et codes utilisés.
- **Revenus hors ligne** : 50 % du revenu pendant ton absence (2 h maximum).
- **Collecter tout** : un bouton pour récupérer tous les loyers d'un coup.
- **Réincarnation** : à partir de 1 M$, repars de zéro et gagne **+25 % de revenus permanents** (coût double à chaque fois, cumulable).
- **Classement mondial** : le top 10 des investisseurs les plus riches (bouton « Classement »).
- **Ville vivante** : voitures et piétons qui circulent, cycle jour/nuit (6 min).
- **Boutons Codes / Aide / Classement** en bas à gauche, **Collecter tout / Réincarner** en bas à droite.

## Codes promo (bouton « Codes »)

| Code | Récompense |
|------|------------|
| `BIENVENUE` | 5 000 $ |
| `TYCOON2025` | 25 000 $ |
| `INSANE50KLIKS` | 50 000 $ |
| `MEGAPOLE` | 100 000 $ |

Chaque code n'est utilisable qu'une fois par joueur.

## Structure du projet

```
TycoonInvestisseur.rbxlx        ← place complète à ouvrir dans Studio
src/TycoonServeur.server.lua    ← logique serveur (ville, économie, sauvegarde)
src/TycoonInterface.client.lua  ← interface joueur (HUD, codes, aide, notifications)
build_place.py                  ← script qui régénère le .rbxlx depuis les sources
```

Les scripts sont déjà intégrés dans le `.rbxlx` (`ServerScriptService/TycoonServeur` et
`StarterPlayerScripts/TycoonInterface`) : rien à copier-coller.
