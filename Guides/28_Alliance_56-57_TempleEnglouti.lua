-- gdfXp - Détour Terres foudroyées / Temple englouti 56-57 (écrit pour gdfXp, base de quêtes QuestieDB Forever)
--   Inséré entre "56-57 Berceau-de-l'Hiver -> Maleterres" (arrivée en bateau à Menethil)
--   et "57-58 Maleterres de l'Ouest".
--   Menethil -> Nid-de-l'Aigle (Rhapsody) -> Forgefer (quêtes de classe, Rochenoire) -> Hurlevent
--   (Brohann) -> Darkshire -> Défilé de Deuillevent -> Marais des Chagrins -> Terres foudroyées
--   (Rempart-du-Néant, Bloodmages) -> Temple englouti -> Hurlevent (Brohann)
--   -> aller-retour Kalimdor pour les rendus du temple (Yeh'kinya, Muigin, quêtes de classe)
--   -> Forgefer / Kharanos -> (Nid-de-l'Aigle si Jammal'an) -> Austrivage -> Dalaran -> Maleterres.
-- Cartes : Forgefer 1455, Dun Morogh 1426, Hurlevent 1453, Bois de la Pénombre 1431,
--          Marais des Chagrins 1435, Terres foudroyées 1419, Hinterlands 1425, Mare aux Lamentations 1445,
--          Tanaris 1446, Un'Goro 1449, Azshara 1447, Gangrebois 1448, Sombrivage 1439, Alterac 1416,
--          Maleterres de l'Ouest 1422.
local _, gdf = ...

local KALIMDOR = {3528, 4143, 9053, 8253, 8422}

gdf.RegisterGuide({
  group = "gdfXp Alliance 50-60",
  name = "56-57 Terres foudroyées / Temple englouti",
  next = "57-58 Maleterres de l'Ouest",
  steps = {
    {isOnQuest={1452}, e={{"fly","Nid-de-l'Aigle"}}, t="Vol de Menethil vers Nid-de-l'Aigle (Hinterlands) : cocktail de Rhapsody"},
    {optional=true, e={{"turnin",1452},{"accept",1469}}, go={{1425,26.9,48.6}}, t="Rhapsody Shindigger (27,49) : fragment de tablette pour Brohann (Hurlevent)"},
    {e={{"fly","Forgefer"}}, t="Vol vers Forgefer : détour Terres foudroyées / Temple englouti (56-57) avant les Maleterres"},
    {cond="Warrior", optional=true, npc=5113, e={{"accept",8417}}, t="Kelv Sternhammer, maître des guerriers (Quartier militaire, 70,91) : Héros déchu de la Horde, Marais des Chagrins"},
    {cond="Paladin", optional=true, npc=5149, e={{"accept",8415}}, t="Brandur Ironhammer, maître des paladins (Salle mystique, 23,6) : à rendre au Camp du Noroît (Maleterres de l'Ouest)"},
    {optional=true, e={{"accept",3702}}, t="Royal Historian Archesonus, près du roi Magni (38,55) : début de la chaîne de Rochenoire"},
    {optional=true, e={{"complete",3702}}, t="Écoutez le récit d'Archesonus"},
    {optional=true, e={{"turnin",3702},{"accept",3701}}, t="Royal Historian Archesonus : reliques des ruines de Thaurissan (Steppes ardentes), dans le guide 59"},
    {isOnQuest={1469}, e={{"fly","Hurlevent"}}, t="Vol vers Hurlevent : Brohann"},
    {optional=true, e={{"turnin",1469},{"accept",1475}}, go={{1453,69.5,40.4}}, t="Brohann Caskbelly, Quartier des nains (69,40) : 10 tablettes d'Atal'ai, dans le Temple englouti"},
    {e={{"fly","Darkshire"}}, t="Vol vers Darkshire (Bois de la Pénombre)"},
    {t="Route de l'est de Darkshire par le Défilé de Deuillevent (restez sur la route) jusqu'au Marais des Chagrins", e={{"zone",1435}}},
    {t="Traversez le marais vers le sud : Héros déchu de la Horde, au bord des Terres foudroyées (34,66)", go={{1435,34.3,66.1}}},
    {cond="Warrior", optional=true, e={{"turnin",8417},{"accept",8423},{"accept",8424}}, t="Fallen Hero of the Horde"},
    {t="Terres foudroyées : Rempart-du-Néant (Nethergarde), au nord-est", e={{"zone",1419}}},
    {e={{"fp","Rempart-du-Néant"}}, go={{1419,65.5,24.3}}, t="Point de vol du Rempart-du-Néant"},
    {optional=true, e={{"turnin",2990}}, t="Thadius Grimshade, en haut de la tour (67,19). Sa suite demande Zul'Farrak, déjà fait : ignorez-la"},
    {optional=true, e={{"accept",4128}}, t="Enohar Thunderbrew (64,21) : simple message pour Ragnar Thunderbrew (Kharanos), au retour"},
    {optional=true, e={{"accept",87295}}, t="Bernie Heisten (64,17) : écailles de basilic Redstone"},
    {e={{"accept",2581},{"accept",2583},{"accept",2585}}, go={{1419,50.6,14.2}}, t="Bloodmage Drazial, camp à l'ouest du Rempart (51,14)"},
    {e={{"accept",2601},{"accept",2603}}, t="Bloodmage Lynnore, juste à côté"},
    {e={{"complete",2581},{"complete",2583},{"complete",2585},{"complete",2601},{"complete",2603}}, t="Boucle au sud du camp : sangliers Ashmane et Grunters (58,29), scorpoks (54,36), basilics Redstone (61,29 puis 59,44), vautours Black Slayer (partout), hyènes Snickerfang (48,21 et 51,38)"},
    {optional=true, e={{"complete",87295}}, t="Écailles sur les basilics Redstone, en même temps"},
    {cond="Warrior", optional=true, e={{"complete",8423},{"complete",8424}}, t="Sangliers infernaux, et Shadowsworn autour de l'Autel des tempêtes (62-69, 29-48)"},
    {e={{"turnin",2581},{"turnin",2583},{"turnin",2585}}, go={{1419,50.6,14.2}}, t="Bloodmage Drazial (ses suites demandent les mêmes morceaux : facultatives)"},
    {e={{"turnin",2601},{"turnin",2603}}, t="Bloodmage Lynnore"},
    {optional=true, e={{"turnin",87295}}, t="Bernie Heisten (Rempart-du-Néant)"},
    {cond="Warrior", optional=true, e={{"turnin",8423},{"turnin",8424},{"accept",8425}}, go={{1435,34.3,66.1}}, t="Fallen Hero of the Horde : plumes vaudou, dans le Temple englouti"},
    {t="Marais des Chagrins : bassin des Larmes, au centre-est (70,53). L'entrée du Temple englouti est au fond, sous l'eau", go={{1435,69.5,53.5}}},
    {t="Donjon : Temple englouti. Onglet Donjons > Temple englouti (le bouton Retour vous ramène ici). Quêtes prêtes selon votre journal : Dans le temple d'Atal'Hakkar (Brohann), Dans les profondeurs et Le secret du cercle (Marvon), Jammal'an le prophète, Le dieu Hakkar, Brume maléfique (Gregan), quête de classe ; l'Essence d'Eranikus tombe sur son ombre. Sans groupe, passez à l'étape suivante", e={{"text"}}},
    {cond="Warrior", optional=true, e={{"turnin",8425}}, go={{1435,34.3,66.1}}, t="Fallen Hero of the Horde"},
    {optional=true, e={{"turnin",3374}}, go={{1435,13.7,71.7}}, t="Itharius (14,72), au sud-ouest du marais près de la sortie vers Deuillevent : Essence d'Eranikus (sa suite part au Berceau-de-l'Hiver : ignorez-la)"},
    {e={{"xp",57}}, t="Montez au niveau 57 si nécessaire (Terres foudroyées)"},
    {isOnQuest={1475}, e={{"fly","Hurlevent"}}, t="Retour au Rempart-du-Néant : vol vers Hurlevent"},
    {optional=true, e={{"turnin",1475}}, go={{1453,69.5,40.4}}, t="Brohann Caskbelly (69,40)"},
    -- aller-retour Kalimdor pour les quêtes du temple terminées
    {isQuestComplete=KALIMDOR, e={{"fly","Menethil"}}, t="Rendus du Temple englouti en Kalimdor : vol vers Menethil"},
    {isQuestComplete=KALIMDOR, e={{"zone",1445}}, t="Bateau de Menethil vers Theramore (quai est)"},
    {isQuestComplete=KALIMDOR, e={{"fly","Gadgetzan"}}, t="Vol de Theramore vers Gadgetzan (Tanaris)"},
    {optional=true, e={{"turnin",3528}}, go={{1446,67.0,22.4}}, t="Yeh'kinya, port de Gentepression (67,22) : le dieu Hakkar"},
    {isQuestComplete={4143,9053}, e={{"fly","Refuge des Marshal"}}, t="Vol vers le Refuge des Marshal (Un'Goro)"},
    {optional=true, e={{"turnin",4143}}, go={{1449,42.9,9.6}}, t="Muigin, Refuge des Marshal : brume d'Atal'ai"},
    {cond="Druid", optional=true, e={{"turnin",9053}}, go={{1449,71.6,76.0}}, t="Druide : Torwa Pathfinder, entrée sud-est du cratère"},
    {cond="Mage", isQuestComplete={8253}, e={{"fly","Talrendis"}}, t="Mage : vol vers la Pointe de Talrendis (Azshara)"},
    {cond="Mage", optional=true, e={{"turnin",8253}}, go={{1447,29.2,40.2}}, t="Mage : Archmage Xylem (tour, 29,40)"},
    {cond="Warlock", isQuestComplete={8422}, e={{"fly","Clairière de Griffebranche"}}, t="Vol vers la Clairière de Griffebranche (Gangrebois)"},
    {cond="Warlock", optional=true, e={{"turnin",8422}}, go={{1448,41.4,45.0}}, t="Démoniste : Impsy (41,45)"},
    {isQuestTurnedIn=KALIMDOR, e={{"fly","Auberdine"}}, t="Retour : vol vers Auberdine (Sombrivage)"},
    {isQuestTurnedIn=KALIMDOR, e={{"zone",1437}}, go={{1439,32.3,43.8}}, t="Bateau d'Auberdine vers Menethil"},
    -- retour vers les Maleterres
    {e={{"fly","Forgefer"}}, t="Vol vers Forgefer"},
    {optional=true, e={{"turnin",4128},{"accept",4126}}, go={{1426,46.8,52.4}}, t="Ragnar Thunderbrew, Kharanos (Dun Morogh, 47,52), à cheval depuis Forgefer : la recette perdue est dans Rochenoire (guide 59)"},
    {isQuestComplete={1446}, e={{"fly","Nid-de-l'Aigle"}}, t="Jammal'an tué : vol vers Nid-de-l'Aigle (Hinterlands)"},
    {optional=true, isQuestComplete={1446}, e={{"turnin",1446}}, go={{1425,33.8,75.2}}, t="Atal'ai Exile (34,75), au sud de Shadra'Alor"},
    {e={{"fly","Austrivage"}}, t="Vol vers Austrivage (Contreforts de Hautebrande)"},
    {cond="Rogue", optional=true, e={{"turnin",8236}}, go={{1416,86.0,78.9}}, t="Voleur : Lord Jorach Ravenholdt, manoir de Ravenholdt (Alterac, 86,79), par le chemin au nord-est d'Austrivage"},
    {t="Détour par Dalaran (Montagnes d'Alterac, au nord-ouest d'Austrivage)", e={{"zone",1416}}},
    {optional=true, e={{"turnin",96772}}, go={{1416,15.3,73.9}}, t="Archmage Lan'dalock (15,74) : journal du dragon (Prison d'Alcaz)"},
    {optional=true, e={{"accept",97173}}, go={{1416,15.4,74.1}}, t="Archmage Timear, à côté : totem rituel du Fort de Noiregueule (donjon 55-60, Azshara), à faire à 60"},
    {t="De Dalaran, rejoignez la route d'Alterac vers le nord et descendez dans les Maleterres de l'Ouest : Camp du Noroît au sud (43,84). Attention à Moulin-de-Tarren (Horde) si vous repassez par Austrivage", e={{"zone",1422}}},
  },
})
