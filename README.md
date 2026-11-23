# gdfXp — guide de leveling personnel (Alliance, FR)

Addon WoW (serveur Forever) : guide de quêtes 1-60 pour l'Alliance, en français, avec flèche TomTom.
Gratuit, non commercial.

## Installation
1. Télécharger `gdfXp-<version>.zip` dans la page **Releases** du dépôt (pas le bouton « Code > Download ZIP »).
2. Le dézipper dans `_forever_\Interface\AddOns\` : on doit obtenir `AddOns\gdfXp\gdfXp.toc`.
3. Activer l'addon dans le menu AddOns du jeu.
Toutes les classes de l'Alliance sont prises en charge (étapes de classe affichées selon le personnage).

Dépendances (à installer aussi sur un autre PC, version Forever) :
- **QuestieDB** — indispensable en pratique : positions des PNJ / objectifs et noms des quêtes.
  Sans lui, seuls les points écrits dans les guides 1-20 sont connus.
- **TomTom** — la flèche. Sans lui, l'addon marche mais sans flèche.
- Questie, RestedXP et ForeverDungeonJournal ne sont **pas** nécessaires en jeu (RestedXP et
  ForeverDungeonJournal ne servent qu'aux scripts de `tools/` pour régénérer les guides).

## Utilisation
La fenêtre affiche l'étape en cours et l'étape suivante. Les quêtes prises, faites et
rendues sont détectées automatiquement, et la flèche TomTom pointe vers la cible.

| Commande | Effet |
|---|---|
| `/gdf` | afficher / masquer la fenêtre |
| `/gdf guides` | choisir un guide de leveling par zone (bouton « Guides », onglet « Zones ») |
| `/gdf donjons` | choisir un donjon (onglet « Donjons ») : guide pour prendre, faire et rendre toutes ses quêtes |
| `/gdf retour` | revenir au guide de leveling quitté pour un donjon (bouton « Retour ») |
| `/gdf suivant`, `/gdf precedent` | passer / revenir d'une étape (boutons `>` et `<`) |
| `/gdf fleche` | activer / désactiver la flèche TomTom |
| `/gdf auto` | reprendre le guide adapté à votre race et à votre niveau |
| `/gdf route` | route 15-20 : Marche de l'Ouest + Les Carmines (par défaut) ou par Sombrivage (RestedXP) |
| `/gdf metiers` | choisir les métiers suivis par le guide (bouton « Métiers ») : étapes pour apprendre le métier, quêtes de métier, rappels de récolte (ex. viande pour la Cuisine) |
| `/fact` (ou `/gdf fut`) | une citation des Gardiens du fût, affichée et saluée par un vrai nain du jeu (aussi à chaque niveau gagné). `/fact mrgl` : une citation précise. Liste dans `Fut.lua` |
| `/gdf chasser` | partir tout de suite chasser une cible « À surveiller » (PNJ qui patrouille) |
| `/gdf plustard` | repousser le détour proposé quand une cible surveillée a été tuée (bouton « Plus tard ») |
| `/gdf reprendre` | recaler le guide en cours d'après les quêtes déjà faites / en cours |
| `/gdf reset` | recommencer le guide en cours |

Changer de guide (liste Zones/Donjons, « Retour ») reprend à la dernière étape atteinte dans ce guide ; sans position mémorisée, l'étape est déduite des quêtes faites.
| `/gdf journal` | diagnostic : quêtes lues dans le journal et état de l'étape |

**PNJ qui patrouillent** : le guide ne vous fait pas attendre une cible qui se déplace (ex. Courrière
réprouvée en Arathi). Elle passe dans la liste « À surveiller » et vous continuez le guide. Quand elle
apparaît (barre de nom ennemie, touche V ; cible ; souris), une alerte sonne et un crâne est posé sur elle.
Une fois tuée, le guide fait un détour pour rendre la quête puis revient. Si elle n'a pas été vue au
moment de quitter la zone, le guide propose de la chasser (`>` pour abandonner).

Les étapes « manuelles » (point de vol, vol, pierre de foyer, marchand) sont validées
automatiquement par l'événement correspondant, sinon avec le bouton `>`.

## Contenu
- **1-20** : `Guides/0*.lua`, `Guides/10_*.lua` — convertis automatiquement depuis les guides
  gratuits RestedXP Forever (toutes races et classes Alliance, conditions de classe évaluées en jeu).
  Dernière régénération : RestedXP v4.11.37 (19/11/2026).
- **15-20 sans Sombrivage** : `Guides/12_Alliance_15-20_Est.lua` — écrit pour gdfXp : suite de la
  Marche de l'Ouest, Les Carmines, retour Marche de l'Ouest (chaîne de la Confrérie défias), puis
  Orneval. Route par défaut ; `/gdf route` rétablit le parcours par Sombrivage.
- **21-30** : `Guides/20_Alliance_21-30.lua` — écrit pour gdfXp : Orneval, Serres-Rocheuses,
  Les Paluns, Les Carmines, Bois de la Pénombre. Les PNJ et coordonnées viennent de QuestieDB.

- **23-40 route Azeroth** : `Guides/22_Alliance_23-40_Azeroth.lua` — écrit pour gdfXp : « 23-24 Orneval -> Les Paluns »
  (on quitte Orneval tout de suite, puis guides 24-30), puis Paluns (Dun Modr), Arathi, Hautebrande / Alterac,
  Arathi, Strangleronce et la Rive claire (Riverglades, zone Forever, hub Fort-Lointain, accès par l'embranchement
  est de la route Carmines -> Steppes ardentes).

- **40-60** : `Guides/24_*` à `Guides/29_*` — écrits pour gdfXp : fin de la Rive claire, Tanaris, Feralas, Hinterlands,
  Baie-du-Butin, Gorge des Vents brûlants, Tanaris, Un'Goro, Azshara, Gangrebois, Berceau-de-l'Hiver, Maleterres de
  l'Ouest et de l'Est (+ Steppes ardentes). Le Mont Hyjal (Forever) n'est pas encore intégré (accès non vérifié).

- **Donjons** : `Guides/40_Donjons.lua` — FICHIER GÉNÉRÉ par `tools/gen_dungeons.py` depuis les données
  de l'addon ForeverDungeonJournal (quêtes Forever, prérequis, entrées, textes FR). Chaque guide :
  aperçu des quêtes (rendue / dans le journal / disponible / niveau ou prérequis manquant), quêtes à
  prendre dehors (regroupées par lieu), entrée (validée en entrant dans l'instance), quêtes dans le
  donjon, sortie, puis quêtes à rendre. Les quêtes de classe ne s'affichent que pour la classe concernée.
  Régénérer : `python tools/dump_fdj.py "<AddOns>/ForeverDungeonJournal" fdj.json` (lupa requis) puis
  `python tools/gen_dungeons.py fdj.json <db.json QuestieDB> Guides/40_Donjons.lua`.

## Format d'un guide (pour écrire la suite 30-60)
```lua
gdf.RegisterGuide({
  group = "gdfXp Alliance 30-40", name = "30-32 Zone", next = "32-34 Autre zone",
  steps = {
    {e={{"accept",1234}}, t="note libre"},          -- prendre une quête
    {e={{"complete",1234}}},                        -- faire la quête (ou {"complete",id,index})
    {e={{"turnin",1234},{"accept",1235}}},          -- rendre / prendre la suite
    {optional=true, e={{"accept",999}}},            -- sautée si la quête n'est pas disponible
    {e={{"xp",32}}}, {e={{"zone",1437}}},           -- niveau à atteindre / carte à rejoindre
    {e={{"fp","Menethil"}}}, {e={{"fly","X"}}}, {e={{"home","X"}}}, {e={{"hs"}}},
    {go={{1437,10.5,57.2}}, t="aller ici"},         -- point fixe : {carte, x%, y%}
  },
})
```

## Crédits / licences
- **Code de l'addon** (`*.lua` à la racine, `tools/`) : GPLv3 (fichier `LICENSE`).
  `ZoneMap.lua` est généré depuis QuestieDB (GPLv3).
- **Guides** (`Guides/`) : licence **CC BY-NC-SA 4.0** (fichier `LICENSE-guides-CC-BY-NC-SA.txt`).
  Les étapes 1-20 sont adaptées des guides gratuits RestedXP (https://www.restedxp.com), sous cette
  même licence ; les modifications (conversion, filtrage, textes FR) sont distribuées sous la même licence.
  Aucun contenu payant de RestedXP n'est inclus. Pas d'usage commercial.
- **Donjons** : la liste des quêtes de donjon vient des données de ForeverDungeonJournal (Exehn). La version
  publiée n'en garde que les faits (quêtes, niveaux, PNJ, lieux, coordonnées), sans ses textes.
- **Voix** : les voix de nain et le cri de murloc sont ceux du client WoW, joués par leur numéro de fichier ;
  aucun son n'est inclus dans l'addon. World of Warcraft est une marque de Blizzard Entertainment ; cet addon
  n'est ni affilié ni approuvé par Blizzard, RestedXP ou les auteurs de Questie.
