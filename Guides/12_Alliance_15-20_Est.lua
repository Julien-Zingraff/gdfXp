-- gdfXp - Route Alliance 15-20 sans Sombrivage : Marche de l'Ouest + Les Carmines
-- Ecrit pour gdfXp a partir de QuestieDB Forever. Quelques coordonnees des Carmines
-- reprennent le guide gratuit RestedXP "19-20 Redridge" (licence CC BY-NC-SA 4.0).
-- Cartes : Marche de l'Ouest 1436, Les Carmines 1433, Elwynn 1429, Hurlevent 1453.
--
-- Route "est" (par defaut) : 13-15 Westfall -> 15-16 -> 16-18 -> 18-20 -> 21-23 Orneval.
-- Route "sombrivage" (/gdf route) : le parcours RestedXP d'origine par Sombrivage.
local _, gdf = ...

local SENTINEL = { 1436, 1045.12, -10508.8, w = true }   -- Gryan Stoutmantle, Colline des Sentinelles

gdf.RegisterGuide({
  group = "gdfXp Alliance 15-20 (sans Sombrivage)",
  name = "15-16 Marche de l'Ouest",
  next = "16-18 Les Carmines",
  steps = {
    {t="Route sans Sombrivage : vous restez en Marche de l'Ouest et aux Carmines jusqu'au niveau 20.\n(/gdf route pour revenir au parcours par Sombrivage)", go={SENTINEL}},
    {optional=true, npc=523, e={{"fp","Colline des Sentinelles"}}, t="Thor, maître de vol (si vous ne l'avez pas déjà)"},
    {optional=true, npc=8931, e={{"home","Colline des Sentinelles"}}, t="Innkeeper Heather : liez votre pierre de foyer ici"},
    {target="Gryan Stoutmantle", go={SENTINEL}, e={{"accept",13},{"accept",65}}, t="Gardez [La Confrérie défias] pour Lakeshire (Les Carmines)"},
    {optional=true, e={{"accept",102}}, t="Captain Danuvin, dans la tour de la colline"},
    {optional=true, e={{"accept",92745}}, t="Alba Fairmoon, au pied de la colline"},
    {optional=true, e={{"accept",92909}}, t="Ozwin Ironsprocket (ferme des Saldean), si pas encore fait"},
    {optional=true, e={{"accept",117}}, t="Grimbooze Thunderbrew : il veut du houblon des épouvantails"},

    -- Nord : mine de Jango et carrière de la Côte d'Or
    {optional=true, e={{"complete",92745,1}}, t="Mine de Jango (nord) : Kobold Diggers à l'intérieur"},
    {optional=true, e={{"complete",92745,2}}, t="Carrière de la Côte d'Or (ouest) : Riverpaw Miners"},
    {optional=true, e={{"complete",102}}, t="Pattes de gnoll sur les Riverpaw autour de la carrière et des collines du nord-ouest"},
    {optional=true, e={{"complete",117}}, t="Houblon sur les Harvest Watchers / Golems des champs"},
    {optional=true, e={{"complete",92909}}},
    {optional=true, e={{"turnin",117}}},
    {optional=true, e={{"turnin",92909}}},
    {optional=true, e={{"accept",92911}}, t="Suite d'Ozwin (facultatif, demande des pièces d'ingénierie)"},

    -- Centre / sud : Défias et Moonbrook
    {e={{"complete",13}}, t="Defias Pillagers et Looters : fermes du centre et abords de Moonbrook"},
    {optional=true, e={{"turnin",102}}, t="Retour à la Colline des Sentinelles"},
    {optional=true, e={{"turnin",92745},{"accept",92747}}},
    {target="Gryan Stoutmantle", go={SENTINEL}, e={{"turnin",13}}},
    {target="Gryan Stoutmantle", go={SENTINEL}, e={{"accept",14}}, t="Gardez-la pour plus tard (niveau 17)"},
    {optional=true, e={{"complete",92747}}, t="Moonbrook : caisses de fournitures suspectes dans le village"},
    {optional=true, e={{"turnin",92747}}, t="Alba Fairmoon. La suite (dynamite, Mortemines) n'est pas suivie par ce guide"},

    -- Côte sud-ouest : le phare
    {e={{"accept",103}}, t="Captain Grayson, au phare de la Marche de l'Ouest (sud-ouest)"},
    {optional=true, e={{"accept",104},{"accept",152}}, t="Prenez aussi ses autres quêtes si elles sont proposées"},
    {e={{"complete",103}}, t="Flasques d'huile sur les Harvest Golems / Reapers"},
    {e={{"turnin",103}}},
    {optional=true, items={{1357,">=",1}}, e={{"accept",136}}, t="Vous avez la Carte au trésor du capitaine Sander : utilisez-la"},
    {optional=true, e={{"turnin",136},{"accept",138}}, t="Coffre du capitaine, près du phare"},
    {optional=true, e={{"turnin",138},{"accept",139}}, t="Tonneau près de la cheminée en ruine"},
    {optional=true, e={{"turnin",139},{"accept",140}}, t="Cruche à côté du moulin"},
    {optional=true, e={{"turnin",140}}, t="Coffre verrouillé : le trésor"},

    {go={{1436,1324.2,-10490.4,w=true}}, e={{"xp",16}}, t="Niveau 16 si nécessaire : Défias et épouvantails autour des fermes"},
    {t="Allez à Hurlevent (vol depuis la Colline des Sentinelles)", npc=523, e={{"fly","Hurlevent"}}},
    {npc=gdf.SW_TRAINER, t="Hurlevent : entraînement chez votre maître de classe. Passez avec > une fois fait"},
    {optional=true, isQuestComplete={399}, target="Baros Alexston", go={{1453,719.67,-8550.3,w=true}}, e={{"turnin",399}}},
  },
})

gdf.RegisterGuide({
  group = "gdfXp Alliance 15-20 (sans Sombrivage)",
  name = "16-18 Les Carmines",
  next = "18-20 Carmines / Marche de l'Ouest",
  steps = {
    {t="Sortez de Hurlevent et suivez la route vers l'est par Comté-de-l'Or jusqu'aux Carmines", e={{"zone",1433}}},
    {target="Guard Parker", go={{1433,-1906.4,-9606.8,w=true}}, e={{"accept",244}}, t="Guard Parker, sur la route à l'entrée des Carmines"},
    {target="Deputy Feldon", go={{1433,-2237.93,-9443.6,w=true}}, e={{"turnin",244},{"accept",246},{"accept",98407}}},
    {target="Ariena Stormfeather", go={{1433,-2234.9,-9435.3,w=true}}, e={{"fp","Lakeshire"}}},
    {target="Marshal Marris", go={{1433,-2298.06,-9284.04,w=true}}, e={{"accept",20},{"accept",98387}}, optional=true, t="Les orcs sont niveau 18+ : à garder pour la fin"},
    {target="Foreman Oslow", go={{1433,-2268.32,-9279.12,w=true}}, e={{"accept",125}}},
    {target="Verner Osgood", go={{1433,-2243.14,-9259.43,w=true}}, e={{"accept",118}}},
    {target="Magistrate Solomon", go={{1433,-2221.65,-9218.6,w=true}}, e={{"accept",120}}},
    {target="Dockmaster Baren", go={{1433,-2172.15,-9261.31,w=true}}, e={{"accept",127}}},
    {target="Darcy", go={{1433,-2152.62,-9217.87,w=true}}, e={{"accept",129}}},
    {target="Wiley the Black", go={{1433,-2145.67,-9231.49,w=true}}, e={{"turnin",65},{"accept",132}}, t="Wiley, au ponton : gardez sa note pour Gryan (Marche de l'Ouest)"},
    {target="Chef Breanna", go={{1433,-2062.96,-9209.62,w=true}}, e={{"accept",92}}},
    {npc=6727, e={{"home","Lakeshire"}}, t="Innkeeper Brianna : liez votre pierre de foyer à Lakeshire"},
    {target="Shawn", go={{1433,-2207.1,-9351.52,w=true}}, e={{"accept",3741}}},
    {go={{1433,-2174.32,-9386.56,w=true},{1433,-2147.41,-9308.08,w=true},{1433,-2090.96,-9373.82,w=true},{1433,-1986.76,-9324.3,w=true}}, e={{"complete",3741,1}}, t="Le collier est au fond du lac, près du pont"},
    {go={{1433,-2472.16,-9366.72,w=true}}, e={{"complete",125,1}}, t="La caisse à outils est sous l'eau (murlocs autour)"},
    {go={{1433,-2634.54,-9588.54,w=true}}, e={{"complete",127,1}}, t="Poissons tachetés sur les murlocs du lac"},
    {target="Guard Parker", go={{1433,-1906.4,-9606.8,w=true}}, e={{"turnin",129},{"accept",130}}},
    {go={{1433,-2246.61,-9764.9,w=true,r=45.0}}, e={{"complete",246,1},{"complete",246,2},{"complete",98407,1}}, t="Gnolls Redridge et Thrashers au sud-ouest de Lakeshire"},
    {isOnQuest={92}, go={{1433,-1980.25,-9641.1,w=true}}, e={{"collect",1081,5}}, t="Chair d'araignée sur les tarentules (Goulash)"},
    {isOnQuest={92}, go={{1433,-2903.07,-9691.34,w=true}}, e={{"collect",1080,5}}, t="Viande de condor (Goulash)"},
    {target="Deputy Feldon", go={{1433,-2237.93,-9443.6,w=true}}, e={{"turnin",246},{"turnin",98407}}},
    {target="Foreman Oslow", go={{1433,-2268.32,-9279.12,w=true}}, e={{"turnin",125},{"accept",89}}},
    {target="Dockmaster Baren", go={{1433,-2172.59,-9261.02,w=true}}, e={{"turnin",127}}},
    {optional=true, target="Dockmaster Baren", go={{1433,-2172.59,-9261.02,w=true}}, e={{"accept",150}}},
    {target="Martie Jainrose", go={{1433,-2045.38,-9245.82,w=true}}, e={{"turnin",130},{"accept",131}}},
    {target="Darcy", go={{1433,-2152.62,-9216.43,w=true}}, e={{"turnin",131}}},
    {target="Hilary", go={{1433,-2205.58,-9351.52,w=true}}, e={{"turnin",3741}}},
    {go={{1433,-2634.54,-9588.54,w=true}}, e={{"xp",17}}, t="Niveau 17 si nécessaire : gnolls au sud du lac"},

    -- Aller-retour Comté-de-l'Or / Hurlevent
    {t="Repartez vers l'ouest (Comté-de-l'Or)", target="Smith Argus", go={{1429,87.73,-9456.79,w=true}}, e={{"turnin",118},{"accept",119}}},
    {target="General Marcus Jonathan", go={{1453,520.88,-8954.15,w=true}}, e={{"turnin",120},{"accept",121}}, t="Entrée de Hurlevent"},
    {npc=gdf.SW_TRAINER, t="Si vous êtes niveau pair : entraînement chez votre maître de classe. Sinon passez avec >"},
    {npc=352, e={{"fly","Lakeshire"}}, t="Volez vers Lakeshire (ou pierre de foyer)"},
    {target="Verner Osgood", go={{1433,-2243.14,-9259.43,w=true}}, e={{"turnin",119},{"accept",124},{"accept",122}}},
    {target="Magistrate Solomon", go={{1433,-2221.65,-9218.6,w=true}}, e={{"turnin",121},{"accept",143}}, t="Gardez la lettre pour Gryan (Marche de l'Ouest)"},
  },
})

gdf.RegisterGuide({
  group = "gdfXp Alliance 15-20 (sans Sombrivage)",
  name = "18-20 Carmines / Marche de l'Ouest",
  next = "21-23 Orneval / Serres-Rocheuses",
  steps = {
    {optional=true, target="Marshal Marris", go={{1433,-2298.06,-9284.04,w=true}}, e={{"accept",20},{"accept",98387}}, t="Niveau 18 : prenez les quêtes des orcs Blackrock si ce n'est pas fait"},
    {go={{1433,-2059.27,-9091.91,w=true}}, e={{"complete",124,1},{"complete",124,2},{"complete",89,1},{"complete",89,2}}, t="Brutes et mystiques Redridge au nord du lac (Piques et rivets sur les gnolls)"},
    {go={{1433,-2364.92,-9645.44,w=true}}, e={{"complete",122,1}}, t="Dragonnets noirs au sud-est du lac"},
    {isOnQuest={92}, go={{1433,-1912.31,-9339.93,w=true}}, e={{"collect",2296,5}}, t="Groins de Great Goretusk (Goulash), à l'ouest du lac"},
    {optional=true, e={{"complete",150}}, t="Nageoires sur les murlocs du lac"},
    {optional=true, go={{1433,-3177.25,-9718.85,w=true,r=60.0}}, e={{"complete",20,1},{"complete",98387,1},{"complete",98387,2}}, t="Orcs Blackrock au nord-est : seulement si vous êtes 19+ (ou en groupe)"},
    {target="Verner Osgood", go={{1433,-2243.79,-9259.86,w=true}}, e={{"turnin",124},{"turnin",122}}},
    {target="Foreman Oslow", go={{1433,-2267.67,-9280.14,w=true}}, e={{"turnin",89}}},
    {optional=true, target="Dockmaster Baren", go={{1433,-2172.59,-9261.02,w=true}}, e={{"turnin",150}}},
    {optional=true, target="Chef Breanna", go={{1433,-2062.96,-9209.62,w=true}}, e={{"turnin",92}}},
    {optional=true, target="Marshal Marris", go={{1433,-2298.06,-9284.04,w=true}}, e={{"turnin",20},{"turnin",98387}}},

    -- Retour en Marche de l'Ouest
    {target="Ariena Stormfeather", go={{1433,-2234.9,-9435.3,w=true}}, e={{"fly","Colline des Sentinelles"}}, t="Vol vers la Colline des Sentinelles (Marche de l'Ouest)"},
    {target="Gryan Stoutmantle", go={SENTINEL}, e={{"turnin",132},{"turnin",143},{"accept",135},{"accept",144}}},
    {optional=true, e={{"accept",152},{"accept",104}}, t="Captain Grayson, au phare"},
    {e={{"complete",14}}, t="Defias Highwaymen, Pathstalkers et Knuckleduster : collines du sud (Dagger Hills) et ferme Alexston"},
    {optional=true, e={{"complete",152}}, t="Murlocs de la côte sud-ouest, autour du phare"},
    {optional=true, e={{"complete",104}}, mob=391, patrol="Old Murk-Eye (élite 20) longe la côte ouest autour du phare", patrolUntil="depart_ouest", t="Old Murk-Eye (élite niveau 20) patrouille sur la côte : groupe conseillé"},
    {optional=true, e={{"turnin",152}}},
    {optional=true, e={{"turnin",104}}},
    {target="Gryan Stoutmantle", go={SENTINEL}, e={{"turnin",14}}},

    -- Hurlevent : Mathias Shaw
    {npc=523, e={{"fly","Hurlevent"}}},
    {e={{"turnin",135},{"accept",141}}, t="Master Mathias Shaw, Hurlevent (Quartier de la Vieille ville, SI:7)"},
    {npc=gdf.SW_TRAINER, t="Entraînement de classe si vous avez gagné un niveau pair. Sinon passez avec >"},
    {npc=352, e={{"fly","Colline des Sentinelles"}}},
    {target="Gryan Stoutmantle", go={SENTINEL}, e={{"turnin",141},{"accept",142}}},
    {e={{"complete",142}}, mob=550, patrol="Messager défias : aller-retour sur la route entre la mine de Jango et Moonbrook", patrolUntil="depart_ouest", t="Le Messager défias fait l'aller-retour entre la mine de Jango et Moonbrook : interceptez-le sur la route"},
    {target="Gryan Stoutmantle", go={SENTINEL}, e={{"turnin",142},{"accept",155}}},
    {e={{"complete",155}}, t="Escortez le traître défias jusqu'à Moonbrook (des Défias attaquent en route)"},
    {target="Gryan Stoutmantle", go={SENTINEL}, e={{"turnin",155}}, t="Ne prenez pas [La Confrérie défias] suivante : c'est le donjon des Mortemines"},
    {go={{1436,1324.2,-10490.4,w=true}}, e={{"xp",20}}, t="Niveau 20 si nécessaire : Défias ou murlocs de la côte (Défias le long de la route Jango - Moonbrook si le Messager court toujours)"},
    {optional=true, e={{"turnin",144}}, t="(Facultatif) Rendez la réponse de Gryan à Magistrate Solomon (Lakeshire) si vous y repassez"},

    -- Vers Orneval
    {npc=523, label="depart_ouest", e={{"fly","Hurlevent"}}, t="Vol vers Hurlevent"},
    {npc=gdf.SW_TRAINER, t="Entraînement de classe niveau 20. Passez avec > une fois fait"},
    {t="Bateau du port de Hurlevent vers Auberdine, puis descendez au sud vers Astranaar (Orneval) sans vous arrêter à Sombrivage", e={{"zone",1440}}},
  },
})

--------------------------------------------------------------------------------
-- Branchement de la route sur le guide 13-15 Westfall (converti RestedXP)
-- La fin de 13-15 (foyer -> Hurlevent -> bateau pour Sombrivage) ne s'affiche
-- qu'en route "sombrivage" ; en route "est", on enchaine sur 15-16 Marche de l'Ouest.
--------------------------------------------------------------------------------
local w = gdf.guides["13-15 Westfall"]
if w then
  local cut = false
  for _, s in ipairs(w.steps) do
    if not cut and s.e and s.e[1] and s.e[1][1] == "hs" then cut = true end
    if cut then s.route = "sombrivage" end
  end
  w.nextRoute = { est = "15-16 Marche de l'Ouest" }
end
