-- gdfXp - etapes de metiers ajoutees aux guides (ecrit pour gdfXp, quetes QuestieDB Forever)
-- Chaque etape ne s'affiche que si le metier est coche (/gdf metiers). Les quetes qui demandent
-- un niveau de metier (requiredSkill) sont de plus masquees tant que ce niveau n'est pas atteint.
local _, gdf = ...

local function fr(key) return gdf.PROF[key].fr end

-- Apprendre un metier : la fleche vise le maitre qui termine la quete "Camping 101" du metier
local function learn(key, campingQuest, where, cond)
  return {
    want = { key }, skill = { { key, "<", 1 } }, npcq = campingQuest, cond = cond,
    e = { { "skill", key, 1 } },
    t = fr(key) .. " : formation d'apprenti chez le maître" .. (where and (" (" .. where .. ")") or ""),
  }
end

-- Feu de camp de depart : apprendre les metiers dont le maitre est proche, puis faire "Camping 101"
-- (la quete n'est proposee qu'une fois le metier appris)
local function camping(list, giver)
  return function()
    local steps = {}
    for _, p in ipairs(list) do
      table.insert(steps, learn(p[1], p[2], p[3]))
    end
    for _, p in ipairs(list) do
      table.insert(steps, { want = { p[1] }, e = { { "accept", p[2] } },
        t = fr(p[1]) .. " : revenez voir " .. giver .. " au feu de camp" })
    end
    for _, p in ipairs(list) do
      table.insert(steps, { want = { p[1] }, e = { { "turnin", p[2] } },
        t = fr(p[1]) .. " : le maître vous apprend un objet de camping" })
    end
    return steps
  end
end

-- Metiers dont le maitre est en ville : on l'apprend quand le guide y passe
local function cityLearn(list, cond)
  return function()
    local steps = {}
    for _, p in ipairs(list) do
      table.insert(steps, learn(p[1], p[2], p[3], cond))
      if p[4] then -- le maitre donne et reprend lui-meme la quete Camping 101
        table.insert(steps, { want = { p[1] }, cond = cond, e = { { "accept", p[2] }, { "turnin", p[2] } } })
      end
    end
    return steps
  end
end

-- Apprendre la Cuisine apres la quete "Camping 101: Cooking"
local function learnCooking(q)
  return function() return { learn("cooking", q) } end
end

--------------------------------------------------------------------------------
-- Humains : feu de camp de Sam Sarsaparilla (Elwynn)
--------------------------------------------------------------------------------
gdf.InjectSteps("6-11 Elwynn Forest", { "turnin", 95998, last = true }, camping({
  { "herbalism", 97921, "Herboriste Pomeroy, Elwynn" },
  { "skinning", 97924, "Comté-de-l'Or" },
  { "alchemy", 97915, "Alchimiste Mallory, Elwynn" },
  { "blacksmithing", 97916, "Comté-de-l'Or" },
  { "leatherworking", 97922, "Comté-de-l'Or" },
  { "tailoring", 97925, "camp de bûcherons de l'Est" },
  { "firstaid", 97919, "Comté-de-l'Or" },
  { "fishing", 97920, "près de Comté-de-l'Or" },
}, "Sam Sarsaparilla"))
gdf.InjectSteps("6-11 Elwynn Forest", { "turnin", 96626 }, learnCooking(96626))
-- Peaux de loup (Depecage) : Helene Peltskinner, Comte-de-l'Or
gdf.InjectSteps("6-11 Elwynn Forest", { "turnin", 97924 }, function() return {
  { optional = true, want = { "skinning" }, e = { { "accept", 91751 } }, t = "Dépeçage : quête de Helene Peltskinner" },
  { bg = true, upto = "RoughWolfPelts", want = { "skinning" }, isOnQuest = { 91751 }, e = { { "complete", 91751 } },
    t = "Dépeçage : dépecez les loups croisés en Elwynn" },
} end)
-- Hurlevent : Enchantement, Ingenierie, Minage
gdf.InjectSteps("6-11 Elwynn Forest", { "turnin", 6281 }, cityLearn({
  { "enchanting", 97917, "Hurlevent" },
  { "engineering", 97918, "Hurlevent" },
  { "mining", 97923, "Hurlevent" },
}))
-- Tour d'Azora (Enchantement) : pres de la garnison de l'Est
gdf.InjectSteps("6-11 Elwynn Forest", { "turnin", 239 }, function() return {
  { optional = true, want = { "enchanting" }, e = { { "accept", 91753 } }, t = "Enchantement : Kitta Firewind, Tour d'Azora" },
  { optional = true, want = { "enchanting" }, isQuestComplete = { 91753 }, e = { { "turnin", 91753 } } },
} end)

--------------------------------------------------------------------------------
-- Nains / Gnomes : feu de camp d'Eric Brighthammer (Dun Morogh)
--------------------------------------------------------------------------------
gdf.InjectSteps("5-11 Dun Morogh", { "turnin", 96608, last = true }, camping({
  { "mining", 96046, "Kharanos" },
  { "blacksmithing", 96044, "Kharanos" },
  { "engineering", 96058, "Kharanos" },
  { "firstaid", 96047, "Kharanos" },
  { "fishing", 96050, "lac Glacial" },
}, "Eric Brighthammer"))
gdf.InjectSteps("5-11 Dun Morogh", { "turnin", 96629 }, learnCooking(96629))
-- Carriere de Gol'Bolar : forgeron
gdf.InjectSteps("5-11 Dun Morogh", { "turnin", 432 }, function() return {
  { optional = true, want = { "blacksmithing" }, e = { { "accept", 95217 } }, t = "Forge : Frast Dokner (barres de cuivre + cuirs)" },
  { optional = true, want = { "blacksmithing" }, isQuestComplete = { 95217 }, e = { { "turnin", 95217 } } },
} end)
-- Forgefer : les autres maitres
gdf.InjectSteps("5-11 Dun Morogh", { "turnin", 291 }, cityLearn({
  { "herbalism", 96055, "Forgefer" },
  { "skinning", 96056, "Forgefer" },
  { "leatherworking", 96031, "Forgefer" },
  { "tailoring", 96057, "Forgefer" },
  { "alchemy", 96045, "Forgefer", true },
  { "enchanting", 96059, "Forgefer", true },
}))

--------------------------------------------------------------------------------
-- Elfes de la nuit : feu de camp de Lyreena Duskblade (Teldrassil)
--------------------------------------------------------------------------------
gdf.InjectSteps("6-11 Teldrassil", { "turnin", 96606, last = true }, camping({
  { "herbalism", 97944, "Dolanaar" },
  { "alchemy", 97938, "Dolanaar" },
  { "firstaid", 97942, "Dolanaar" },
  { "skinning", 97949, "route de Darnassus" },
  { "leatherworking", 97946, "route de Darnassus" },
  { "enchanting", 97940, "Clairière de l'Oracle" },
}, "Lyreena Duskblade"))
gdf.InjectSteps("6-11 Teldrassil", { "turnin", 96634 }, learnCooking(96634))
gdf.InjectSteps("6-11 Teldrassil", { "turnin", 922 }, cityLearn({
  { "fishing", 97943, "Darnassus" },
  { "tailoring", 97950, "Darnassus" },
}))
-- Auberdine : Forge, Ingenierie, Minage
gdf.InjectSteps("14-16 Darkshore", { "accept", 3524 }, cityLearn({
  { "blacksmithing", 97939, "Auberdine" },
  { "engineering", 97941, "Auberdine" },
  { "mining", 97948, "Auberdine" },
}, "NightElf"))

--------------------------------------------------------------------------------
-- Skyborne : feu de camp de Raan Wildwind (Shen'dar)
--------------------------------------------------------------------------------
gdf.InjectSteps("1-9 Zephras Isle", { "turnin", 96101, last = true }, camping({
  { "herbalism", 97968, "Valanaar" },
  { "mining", 97970, "Shen'dar" },
  { "skinning", 97971, "Shen'dar" },
  { "alchemy", 97963, "Shen'dar" },
  { "blacksmithing", 97964, "Shen'dar" },
  { "leatherworking", 97969, "Shen'dar" },
  { "tailoring", 97972, "Shen'dar" },
  { "enchanting", 98284, "Shen'dar" },
  { "engineering", 98285, "Ermite étrange, forêt de Shadowgale" },
  { "firstaid", 97965, "Shen'dar" },
  { "fishing", 97967, "Shen'dar" },
}, "Raan Wildwind"))
gdf.InjectSteps("1-9 Zephras Isle", { "turnin", 96646 }, learnCooking(96646))

--------------------------------------------------------------------------------
-- Marche de l'Ouest : Alchimie (grange de Moonbrook) et Ingenierie (ferme Saldean)
--------------------------------------------------------------------------------
gdf.InjectSteps("13-15 Westfall", { "accept", 9 }, function() return {
  { bg = true, upto = "fin", want = { "engineering" }, isQuestAvailable = { 92910 },
    t = "Ingénierie : les Moissonneurs (golems) peuvent lâcher un « Precessive Autocognition Assembly » : il lance une quête pour Ozwin Ironsprocket (ferme Saldean)" },
  { optional = true, want = { "alchemy" }, e = { { "accept", 92109 } }, t = "Alchimie : l'Enfant étrange, grange de Moonbrook" },
} end)
gdf.InjectSteps("13-15 Westfall", { "turnin", 9 }, function() return {
  { optional = true, want = { "engineering" }, e = { { "turnin", 92910 }, { "accept", 92911 } }, t = "Ingénierie : Ozwin Ironsprocket, ferme Saldean" },
  { optional = true, want = { "engineering" }, isQuestComplete = { 92911 }, e = { { "turnin", 92911 } } },
  { optional = true, want = { "alchemy" }, isQuestComplete = { 92109 }, e = { { "turnin", 92109 }, { "accept", 92110 } },
    t = "Alchimie : grange de Moonbrook (fioles + Pacifique + Feuillargent)" },
  { optional = true, want = { "alchemy" }, isQuestComplete = { 92110 }, e = { { "turnin", 92110 } }, t = "Alchimie : yeux de murloc" },
} end)

--------------------------------------------------------------------------------
-- Auberdine : Peche (Wizbang Cranktoggle, Peche 30)
--------------------------------------------------------------------------------
gdf.InjectSteps("14-16 Darkshore", { "accept", 983 }, function() return {
  { optional = true, want = { "fishing" }, e = { { "accept", 1579 } }, t = "Pêche : 8 Gaffer Jacks à pêcher à Sombrivage" },
} end)
gdf.InjectSteps("14-16 Darkshore", { "turnin", 983 }, function() return {
  { optional = true, want = { "fishing" }, isQuestComplete = { 1579 }, e = { { "turnin", 1579 }, { "accept", 1580 } } },
  { optional = true, want = { "fishing" }, isQuestComplete = { 1580 }, e = { { "turnin", 1580 } } },
} end)
