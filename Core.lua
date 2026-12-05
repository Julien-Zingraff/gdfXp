-- gdfXp - moteur du guide : enregistrement des guides, conditions, suivi des etapes
local ADDON, gdf = ...
_G.gdfXp = gdf

gdf.guides = {}
gdf.guideList = {}
gdf.player = {}

-- Noms de guides "suivants" qui n'existent pas tels quels dans gdfXp
gdf.aliases = {
  ["21-23 Ashenvale/Stonetalon"] = "21-23 Orneval / Serres-Rocheuses",
  ["21-23 Stonetalon/Ashenvale"] = "21-23 Orneval / Serres-Rocheuses",
}

local MANUAL = { fp = true, fly = true, home = true, hs = true, vendor = true, text = true }
gdf.MANUAL = MANUAL

function gdf.Print(msg)
  DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99gdfXp|r : " .. tostring(msg))
end

--------------------------------------------------------------------------------
-- Enregistrement des guides
--------------------------------------------------------------------------------
function gdf.RegisterGuide(g)
  if not g or not g.name or gdf.guides[g.name] then return end
  gdf.guides[g.name] = g
  g.index = #gdf.guideList + 1
  table.insert(gdf.guideList, g)
end

-- Route 15-20 : "est" (Marche de l'Ouest / Carmines, par defaut) ou "sombrivage"
function gdf.Route()
  return (gdfXpChar and gdfXpChar.route) or "est"
end

-- Guide suivant, selon la route choisie (champ nextRoute = { est = "...", ... })
function gdf.NextGuideName(g)
  local n = g.nextRoute and g.nextRoute[gdf.Route()] or g.next
  return gdf.ResolveGuideName(n)
end

function gdf.ResolveGuideName(name)
  if not name then return nil end
  if gdf.guides[name] then return name end
  local alias = gdf.aliases[name]
  if alias and gdf.guides[alias] then return alias end
  return nil
end

-- Remplace les etapes {include="..."} par les etapes du guide inclus
local function andCond(a, b)
  if not a then return b end
  if not b then return a end
  -- (a) ET (b) : distribue sur les groupes OU
  local out = {}
  for ga in a:gmatch("[^/]+") do
    for gb in b:gmatch("[^/]+") do
      table.insert(out, ga .. " " .. gb)
    end
  end
  return table.concat(out, "/")
end

function gdf.GetSteps(g)
  if g._steps then return g._steps end
  local steps = {}
  for _, s in ipairs(g.steps) do
    if s.include then
      local inc = gdf.guides[s.include]
      if inc then
        for _, is in ipairs(inc.steps) do
          local copy = {}
          for k, v in pairs(is) do copy[k] = v end
          copy.cond = andCond(s.cond, is.cond)
          table.insert(steps, copy)
        end
      end
    else
      table.insert(steps, s)
    end
  end
  -- etapes ajoutees par d'autres fichiers (ex. Guides/30_Metiers.lua)
  for _, inj in ipairs(gdf.injections[g.name] or {}) do
    local at
    for i, s in ipairs(steps) do
      local hit = false
      for _, el in ipairs(s.e or {}) do
        if el[1] == inj.after[1] and el[2] == inj.after[2] then hit = true break end
      end
      if hit then
        at = i
        if not inj.after.last then break end
      end
    end
    if at then
      for k, ns in ipairs(inj.make()) do table.insert(steps, at + k, ns) end
    elseif inj.atEnd then
      for _, ns in ipairs(inj.make()) do table.insert(steps, ns) end
    end
  end
  -- rappels (etapes de fond) : actifs jusqu'a l'etape "upto" (label ou "next")
  local labels = {}
  for i, s in ipairs(steps) do
    if s.label and not labels[s.label] then labels[s.label] = i end
  end
  for i, s in ipairs(steps) do
    if s.bg then
      local upto
      if s.upto == "next" or not s.upto then
        upto = i + 1
        while steps[upto] and steps[upto].bg do upto = upto + 1 end
      else
        for j = i + 1, #steps do
          if steps[j].label == s.upto then upto = j break end
        end
        upto = upto or labels[s.upto] or #steps
      end
      s._upto = upto
    end
  end
  -- cibles qui patrouillent : l'etape et celles qui en dependent (rendu, suites)
  for i, s in ipairs(steps) do
    local q = gdf.PatrolQuest(s)
    if q then
      s._patrolQ = q
      local set = { [q] = true }
      for j = i + 1, #steps do
        local t = steps[j]
        local dep = false
        for _, el in ipairs(t.e or {}) do
          if (el[1] == "turnin" or el[1] == "complete") and set[el[2]] then dep = true end
        end
        if dep then
          t._waitFor = t._waitFor or q
          for _, el in ipairs(t.e) do
            if el[1] == "accept" then set[el[2]] = true end
          end
        end
      end
    end
  end
  g._steps = steps
  return steps
end

-- Ajoute des etapes dans un guide, apres la premiere etape contenant l'element after={type, id}
-- (after.last = true : apres la derniere). make() renvoie une liste neuve d'etapes.
gdf.injections = {}
function gdf.InjectSteps(guideName, after, make, atEnd)
  gdf.injections[guideName] = gdf.injections[guideName] or {}
  table.insert(gdf.injections[guideName], { after = after, make = make, atEnd = atEnd })
  local g = gdf.guides[guideName]
  if g then g._steps = nil end
end

--------------------------------------------------------------------------------
-- Joueur et conditions (syntaxe : "A B/C !D" = (A et B) ou (C) ...)
--------------------------------------------------------------------------------
local CLASS_TOKENS = {
  WARRIOR = "Warrior", PALADIN = "Paladin", HUNTER = "Hunter", ROGUE = "Rogue", PRIEST = "Priest",
  SHAMAN = "Shaman", MAGE = "Mage", WARLOCK = "Warlock", DRUID = "Druid",
}

-- Maitres de classe de Hurlevent (etapes d'entrainement : npc = gdf.SW_TRAINER)
gdf.SW_TRAINER = {
  Warrior = 5479, Paladin = 928, Hunter = 5516, Rogue = 918, Priest = 376,
  Mage = 5497, Warlock = 461, Druid = 5504,
}

-- PNJ de l'etape : un id, ou une table { Classe = id }
function gdf.StepNpc(step)
  local n = step.npc
  if type(n) == "table" then n = n[gdf.player.class] end
  return n
end

function gdf.UpdatePlayer()
  local _, raceFile = UnitRace("player")
  local _, classFile = UnitClass("player")
  if raceFile == "Scourge" then raceFile = "Undead" end
  gdf.player.race = raceFile
  gdf.player.class = CLASS_TOKENS[classFile] or classFile
  gdf.player.faction = UnitFactionGroup("player")
  gdf.player.level = UnitLevel("player")
end

local function tokenTrue(t)
  local neg = t:sub(1, 1) == "!"
  if neg then t = t:sub(2) end
  local p = gdf.player
  local v = (t == p.race) or (t == p.class) or (t == p.faction) or t == "era" or t == "Era"
  if neg then return not v end
  return v
end

function gdf.EvalCond(c)
  if not c or c == "" then return true end
  for group in c:gmatch("[^/]+") do
    local ok = true
    for tok in group:gmatch("%S+") do
      if not tokenTrue(tok) then ok = false break end
    end
    if ok then return true end
  end
  return false
end

--------------------------------------------------------------------------------
-- Etat des quetes
--------------------------------------------------------------------------------
gdf.turnedIn = {}

function gdf.IsTurnedIn(q)
  if gdf.turnedIn[q] then return true end
  if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
    return C_QuestLog.IsQuestFlaggedCompleted(q) and true or false
  end
  return IsQuestFlaggedCompleted and IsQuestFlaggedCompleted(q) or false
end

-- Lecture directe du journal de quetes (plus fiable que les APIs par ID sur
-- certains clients) : index par ID et par titre, reconstruit a chaque Refresh.
local logCache
function gdf.InvalidateLog() logCache = nil end

local function norm(s)
  if type(s) ~= "string" then return nil end
  s = s:lower():gsub("^%s+", ""):gsub("%s+$", "")
  return s
end

function gdf.ScanLog()
  if logCache then return logCache end
  local byId, byTitle, list = {}, {}, {}
  local n = GetNumQuestLogEntries and GetNumQuestLogEntries() or 0
  for i = 1, n do
    local ok, title, _, _, isHeader, _, isComplete, _, qid = pcall(GetQuestLogTitle, i)
    if ok and title and not isHeader then
      local e = { index = i, id = qid, title = title, complete = isComplete }
      if type(qid) == "number" and qid > 0 then byId[qid] = e end
      byTitle[norm(title)] = e
      table.insert(list, e)
    end
  end
  logCache = { byId = byId, byTitle = byTitle, list = list }
  return logCache
end

-- titre localise d'une quete, sans passer par le journal
local function apiTitle(q)
  local name
  if C_QuestLog and C_QuestLog.GetTitleForQuestID then
    local ok, r = pcall(C_QuestLog.GetTitleForQuestID, q); if ok then name = r end
  end
  if not name and C_QuestLog and C_QuestLog.GetQuestInfo then
    local ok, r = pcall(C_QuestLog.GetQuestInfo, q); if ok then name = r end
  end
  return name
end

-- entree du journal correspondant a la quete q (par ID, sinon par titre)
local function logEntry(q)
  local log = gdf.ScanLog()
  if log.byId[q] then return log.byId[q] end
  if GetQuestLogIndexByID then
    local ok, i = pcall(GetQuestLogIndexByID, q)
    if ok and i and i > 0 then
      for _, e in ipairs(log.list) do if e.index == i then return e end end
    end
  end
  if gdf.IsTurnedIn(q) then return nil end
  for _, name in ipairs({ apiTitle(q), gdf.QDB("Quest", q, "name") }) do
    local e = name and log.byTitle[norm(name)]
    if e then return e end
  end
  return nil
end

local function logIndex(q)
  local e = logEntry(q)
  return e and e.index or nil
end

function gdf.IsOnQuest(q)
  if C_QuestLog and C_QuestLog.IsOnQuest then
    local ok, r = pcall(C_QuestLog.IsOnQuest, q)
    if ok and r then return true end
  end
  return logEntry(q) ~= nil
end

function gdf.GetObjectives(q)
  if C_QuestLog and C_QuestLog.GetQuestObjectives then
    local ok, r = pcall(C_QuestLog.GetQuestObjectives, q)
    if ok and type(r) == "table" and #r > 0 then return r end
  end
  -- repli : objectifs lus dans le journal
  local i = logIndex(q)
  local objs = {}
  if i and GetNumQuestLeaderBoards and GetQuestLogLeaderBoard then
    local ok, n = pcall(GetNumQuestLeaderBoards, i)
    for j = 1, (ok and n or 0) do
      local text, kind, finished = GetQuestLogLeaderBoard(j, i)
      table.insert(objs, { text = text, type = kind, finished = finished and true or false })
    end
  end
  return objs
end

function gdf.IsQuestComplete(q)
  if not gdf.IsOnQuest(q) then return false end
  if C_QuestLog and C_QuestLog.IsComplete then
    local ok, r = pcall(C_QuestLog.IsComplete, q)
    if ok and r then return true end
  end
  local i = logIndex(q)
  if i then
    local _, _, _, _, _, isComplete = GetQuestLogTitle(i)
    if isComplete == 1 then return true end
  end
  local objs = gdf.GetObjectives(q)
  if #objs == 0 then return true end -- quete "aller parler a"
  for _, o in ipairs(objs) do
    if not o.finished then return false end
  end
  return true
end

function gdf.ObjectiveDone(q, i)
  local o = gdf.GetObjectives(q)[i]
  if o then return o.finished and true or false end
  return gdf.IsQuestComplete(q)
end

-- Base QuestieDB (facultative)
function gdf.QDB(kind, id, key)
  local db = _G[kind .. "DB"]
  if not db or not db.Get then return nil end
  local ok, v = pcall(db.Get, id, key)
  if ok then return v end
  return nil
end

function gdf.IsQuestAvailable(q)
  if gdf.IsTurnedIn(q) or gdf.IsOnQuest(q) then return false end
  local single = gdf.QDB("Quest", q, "preQuestSingle")
  if type(single) == "table" and #single > 0 then
    local any = false
    for _, p in ipairs(single) do if gdf.IsTurnedIn(p) then any = true break end end
    if not any then return false end
  end
  local group = gdf.QDB("Quest", q, "preQuestGroup")
  if type(group) == "table" then
    for _, p in ipairs(group) do if not gdf.IsTurnedIn(p) then return false end end
  end
  local reqLevel = gdf.QDB("Quest", q, "requiredLevel")
  if type(reqLevel) == "number" and reqLevel > UnitLevel("player") then return false end
  return true
end

function gdf.QuestName(q)
  local name
  if C_QuestLog and C_QuestLog.GetTitleForQuestID then
    name = C_QuestLog.GetTitleForQuestID(q)
  end
  if not name and C_QuestLog and C_QuestLog.GetQuestInfo then
    name = C_QuestLog.GetQuestInfo(q)
  end
  if not name then
    local i = logIndex(q)
    if i then name = GetQuestLogTitle(i) end
  end
  if not name then name = gdf.QDB("Quest", q, "name") end
  return name or ("Quête #" .. q)
end

--------------------------------------------------------------------------------
-- Etat des elements et des etapes
--------------------------------------------------------------------------------
local function spellKnown(id)
  if IsPlayerSpell and IsPlayerSpell(id) then return true end
  if IsSpellKnown and IsSpellKnown(id) then return true end
  return false
end

local function itemCount(id)
  if C_Item and C_Item.GetItemCount then return C_Item.GetItemCount(id) or 0 end
  return GetItemCount and GetItemCount(id) or 0
end

function gdf.IsOnMap(mapID)
  local m = C_Map.GetBestMapForUnit("player")
  local guard = 0
  while m and m > 0 and guard < 10 do
    if m == mapID then return true end
    local info = C_Map.GetMapInfo(m)
    m = info and info.parentMapID
    guard = guard + 1
  end
  return false
end

-- Les elements "manuels" sont valides par un evenement ou par le bouton Suivant
function gdf.ManualDone(stepIdx, elIdx)
  local c = gdfXpChar
  local key = c.guide .. "#" .. stepIdx .. "#" .. elIdx
  return c.manual[key] and true or false
end

function gdf.SetManualDone(stepIdx, elIdx)
  local c = gdfXpChar
  c.manual[c.guide .. "#" .. stepIdx .. "#" .. elIdx] = true
end

function gdf.ElementDone(el, stepIdx, elIdx)
  local kind, a, b = el[1], el[2], el[3]
  if kind == "accept" then
    return gdf.IsOnQuest(a) or gdf.IsTurnedIn(a)
  elseif kind == "turnin" then
    return gdf.IsTurnedIn(a)
  elseif kind == "complete" then
    if gdf.IsTurnedIn(a) then return true end
    if not gdf.IsOnQuest(a) then return false end
    if b then return gdf.ObjectiveDone(a, b) end
    return gdf.IsQuestComplete(a)
  elseif kind == "xp" then
    return UnitLevel("player") >= a
  elseif kind == "train" then
    return spellKnown(a)
  elseif kind == "collect" then
    return itemCount(a) >= (b or 1)
  elseif kind == "skill" then
    return gdf.SkillLevel(a) >= (b or 1)
  elseif kind == "zone" then
    if type(a) ~= "number" then return gdf.ManualDone(stepIdx, elIdx) end
    return gdf.IsOnMap(a)
  elseif MANUAL[kind] then
    return gdf.ManualDone(stepIdx, elIdx)
  end
  return true
end

function gdf.ActiveElements(step)
  local list = {}
  if step.e then
    for i, el in ipairs(step.e) do
      if gdf.EvalCond(el.cond) then
        local skip = false
        local k = el[1]
        if (k == "accept" or k == "turnin" or k == "complete") then
          local races = gdf.QDB("Quest", el[2], "requiredRaces")
          -- les races ne sont filtrees que si QuestieDB repond
          if type(races) == "number" and races > 0 then
            local masks = { Human = 1, Dwarf = 4, NightElf = 8, Gnome = 64 }
            local m = masks[gdf.player.race]
            if m and (races % (m * 2)) < m then skip = true end
          end
          -- quete de metier : seulement si le metier est suivi et au niveau requis
          if not skip and not gdf.IsOnQuest(el[2]) and not gdf.IsTurnedIn(el[2])
              and gdf.QuestBlockedByProfession(el[2]) then
            skip = true
          end
        elseif k == "skill" and not gdf.ProfWanted(el[2]) then
          skip = true
        end
        if not skip then table.insert(list, { el = el, idx = i }) end
      end
    end
  end
  return list
end

local function anyOf(ids, fn)
  for _, q in ipairs(ids) do if fn(q) then return true end end
  return false
end

-- Une etape est-elle pertinente pour ce personnage, maintenant ?
function gdf.StepRelevant(step, asReminder)
  if step.bg and not asReminder then return false end
  -- cible qui patrouille pas encore croisee : l'etape et ses suites attendent
  if step._patrolQ and gdf.PatrolWaiting(step._patrolQ) then return false end
  if step._waitFor and gdf.PatrolWaiting(step._waitFor) then return false end
  if not gdf.EvalCond(step.cond) then return false end
  if step.route and step.route ~= gdf.Route() then return false end
  if step.want then
    for _, key in ipairs(step.want) do
      if not gdf.ProfWanted(key) then return false end
    end
  end
  if step.skill then
    for _, c in ipairs(step.skill) do
      if not gdf.SkillCond(c) then return false end
    end
  end
  if step.items then
    for _, c in ipairs(step.items) do
      local n = itemCount(c[1])
      if c[2] == "<" then
        if n >= c[3] then return false end
      elseif n < c[3] then
        return false
      end
    end
  end
  -- prerequis connus hors QuestieDB (guides de donjon) : il faut en avoir rendu au moins un
  if step.pre and not anyOf(step.pre, gdf.IsTurnedIn) then return false end
  local lvl = UnitLevel("player")
  if step.lvlmax and lvl >= step.lvlmax then return false end
  if step.lvlmin and lvl <= step.lvlmin then return false end
  if step.isOnQuest and not anyOf(step.isOnQuest, gdf.IsOnQuest) then return false end
  if step.isQuestComplete and not anyOf(step.isQuestComplete, gdf.IsQuestComplete) then return false end
  if step.isQuestTurnedIn and not anyOf(step.isQuestTurnedIn, gdf.IsTurnedIn) then return false end
  if step.isQuestAvailable and not anyOf(step.isQuestAvailable, gdf.IsQuestAvailable) then return false end
  if step.isNotOnQuest and anyOf(step.isNotOnQuest, gdf.IsOnQuest) then return false end
  if step.isQuestNotComplete and not anyOf(step.isQuestNotComplete, function(q)
      return gdf.IsOnQuest(q) and not gdf.IsQuestComplete(q) end) then return false end

  local els = gdf.ActiveElements(step)
  if #els == 0 and not step.go and not step.t then return false end
  -- tous les elements ont ete filtres (race, metier...) : l'etape n'a plus d'objet
  if #els == 0 and step.e and #step.e > 0 then return false end

  if step.optional then
    -- etape facultative : on la saute si ses quetes ne sont pas faisables.
    -- Une quete rendue dans la meme etape peut debloquer la suite a prendre
    -- ({"turnin",X},{"accept",Y}) : la suite compte alors comme disponible.
    local handsIn = false
    for _, it in ipairs(els) do
      if it.el[1] == "turnin" and (gdf.IsOnQuest(it.el[2]) or gdf.IsTurnedIn(it.el[2])) then handsIn = true end
    end
    for _, it in ipairs(els) do
      local k, q = it.el[1], it.el[2]
      if k == "accept" and not handsIn and not gdf.IsOnQuest(q) and not gdf.IsTurnedIn(q) and not gdf.IsQuestAvailable(q) then
        return false
      end
      if (k == "turnin" or k == "complete") and not gdf.IsOnQuest(q) and not gdf.IsTurnedIn(q) then
        return false
      end
    end
  end
  return true
end

-- distance (metres) entre le joueur et le premier point de l'etape, ou nil
function gdf.InInstance()
  local inside, kind = IsInInstance()
  return inside and (kind == "party" or kind == "raid") or false
end

function gdf.StepDone(step, stepIdx)
  local els = gdf.ActiveElements(step)
  -- guides de donjon : entree / sortie de l'instance
  if step.enter and gdf.InInstance() then return true end
  if step.exit then return not gdf.InInstance() or gdf.ManualDone(stepIdx, 0) end
  if #els == 0 then
    -- etape "aller a" : terminee quand on arrive sur place
    if step.go then
      local d = gdf.DistanceToStepGoto and gdf.DistanceToStepGoto(step)
      return d ~= nil and d < (step.go[1].r or 15)
    end
    return gdf.ManualDone(stepIdx, 0)
  end
  for _, it in ipairs(els) do
    if not gdf.ElementDone(it.el, stepIdx, it.idx) then return false end
  end
  return true
end

-- Rappels (etapes de fond) actifs pour l'etape courante
function gdf.ActiveReminders()
  local g = gdf.CurrentGuide()
  local out = {}
  if not g then return out end
  local steps = gdf.GetSteps(g)
  local cur = gdfXpChar.step or 1
  for i, s in ipairs(steps) do
    if s.bg and i < cur and cur <= (s._upto or i + 1) and gdf.StepRelevant(s, true) then
      local els = gdf.ActiveElements(s)
      local done = #els > 0
      for _, it in ipairs(els) do
        if not gdf.ElementDone(it.el, i, it.idx) then done = false break end
      end
      if not done then table.insert(out, { step = s, idx = i }) end
    end
  end
  return out
end

--------------------------------------------------------------------------------
-- Navigation
--------------------------------------------------------------------------------
function gdf.CurrentGuide()
  return gdf.guides[gdfXpChar.guide]
end

-- Memorise l'etape atteinte dans le guide courant (pour y revenir plus tard)
function gdf.SavePosition()
  if not (gdfXpChar and gdfXpChar.guide and gdfXpChar.step) then return end
  gdfXpChar.where = gdfXpChar.where or {}
  gdfXpChar.where[gdfXpChar.guide] = gdfXpChar.step
end

-- Deduit l'avancement dans un guide d'apres les quetes faites / en cours et les
-- validations manuelles : renvoie la derniere etape ou une progression est visible.
function gdf.DetectStep(name)
  local g = gdf.guides[name]
  if not g then return 1 end
  local steps = gdf.GetSteps(g)
  local manualMax = 0
  local prefix = name .. "#"
  for k in pairs(gdfXpChar.manual or {}) do
    if k:sub(1, #prefix) == prefix then
      local i = tonumber(k:sub(#prefix + 1):match("^(%d+)#"))
      if i and i > manualMax then manualMax = i end
    end
  end
  local last = 0
  for i = #steps, 1, -1 do
    local s = steps[i]
    if not s.bg and gdf.EvalCond(s.cond) and (not s.route or s.route == gdf.Route()) then
      for _, it in ipairs(gdf.ActiveElements(s)) do
        local k, q = it.el[1], it.el[2]
        if (k == "accept" and (gdf.IsTurnedIn(q) or gdf.IsOnQuest(q)))
            or ((k == "turnin" or k == "complete") and gdf.IsTurnedIn(q)) then
          last = i
          break
        end
      end
      if last > 0 then break end
    end
  end
  return math.max(1, last, manualMax)
end

-- Etape a laquelle reprendre un guide : la derniere position connue, sinon la detection
function gdf.ResumeStep(name)
  local saved = gdfXpChar.where and gdfXpChar.where[name]
  if saved and saved > 1 then return saved end
  return gdf.DetectStep(name)
end

-- step = nil : reprend la ou on en etait dans ce guide
function gdf.SetGuide(name, step)
  name = gdf.ResolveGuideName(name)
  if not name then return false end
  gdf.SavePosition()
  -- en partant faire un donjon, on garde la place dans le guide de leveling
  local cur, new = gdf.CurrentGuide(), gdf.guides[name]
  if new.dungeon and cur and not cur.dungeon then
    gdfXpChar.ret = { guide = cur.name, step = gdfXpChar.step }
  elseif not new.dungeon then
    gdfXpChar.ret = nil
  end
  gdfXpChar.guide = name
  gdfXpChar.step = step or gdf.ResumeStep(name)
  gdf.Print("Guide : " .. name)
  gdf.Refresh(true)
  return true
end

-- Retour au guide de leveling quitte pour un donjon
function gdf.ReturnFromDungeon()
  local r = gdfXpChar.ret
  if not (r and gdf.ResolveGuideName(r.guide)) then
    return gdf.SetGuide(gdf.DefaultGuide(), 1)
  end
  gdfXpChar.ret = nil
  return gdf.SetGuide(r.guide)
end

--------------------------------------------------------------------------------
-- Cibles qui patrouillent
-- Etape { patrol = "ou guetter", mob = idPNJ, e = {{"complete", q}} } : au lieu de
-- bloquer le guide pendant qu'on cherche le PNJ, la quete passe dans la liste
-- « A surveiller » (gdfXpChar.watch) et le guide continue. Patrouille.lua previent
-- quand le PNJ est en vue. Les etapes qui dependent de la quete (rendu, suites)
-- attendent ; une fois l'objectif rempli, le guide fait un detour par elles
-- (gdfXpChar.detour) puis revient a l'etape ou on en etait.
--------------------------------------------------------------------------------
function gdf.PatrolQuest(step)
  if not step.patrol then return nil end
  for _, el in ipairs(step.e or {}) do
    if el[1] == "complete" then return el[2] end
  end
end

-- vrai tant que la quete est dans le journal sans son objectif (et qu'on ne la chasse pas)
function gdf.PatrolWaiting(q)
  if gdfXpChar.hunt and gdfXpChar.hunt[q] then return false end
  return gdf.IsOnQuest(q) and not gdf.IsQuestComplete(q)
end

local function addWatch(g, s, i)
  local q = s._patrolQ
  gdfXpChar.watch = gdfXpChar.watch or {}
  if gdfXpChar.watch[q] or not gdf.PatrolWaiting(q) then return end
  gdfXpChar.watch[q] = { guide = g.name, step = i, mob = s.mob, route = s.patrol, untilLabel = s.patrolUntil }
  gdf.Print("|cffff8000À surveiller|r : " .. gdf.QuestName(q) .. " - " .. gdf.FormatText(s.patrol)
    .. ". Le guide continue ; vous serez prévenu si la cible apparaît (barres de noms ennemies : touche V).")
end

-- etapes en attente de la quete q, avant l'etape limit
local function pendingFor(steps, q, limit, skip)
  for j = 1, limit - 1 do
    local s = steps[j]
    if s._waitFor == q and not (skip and skip[j]) and gdf.StepRelevant(s) and not gdf.StepDone(s, j) then
      return j
    end
  end
end

-- nettoie la liste et lance un detour si une cible surveillee a ete tuee
-- atEnd : fin du guide, on fait le detour meme s'il a ete repousse
local function checkWatch(g, steps, cur, atEnd)
  local w = gdfXpChar.watch
  if not w then return end
  for q, e in pairs(w) do
    if gdf.IsTurnedIn(q) or not gdf.IsOnQuest(q) then
      w[q] = nil
      if gdfXpChar.hunt then gdfXpChar.hunt[q] = nil end
    elseif not gdfXpChar.detour and e.guide == g.name and gdf.IsQuestComplete(q) and (atEnd or not e.later) then
      local j = pendingFor(steps, q, cur)
      if j then
        gdfXpChar.detour = { guide = g.name, q = q, ret = cur }
        gdf.Print("|cff40ff40Objectif rempli|r : " .. gdf.QuestName(q) .. ". Détour pour la rendre, puis retour à l'étape en cours.")
      end
    end
  end
end

-- repousse le detour en cours (bouton « Plus tard ») : il sera fait en fin de guide
function gdf.PostponeDetour()
  local d = gdfXpChar.detour
  if not d then return end
  local e = gdfXpChar.watch and gdfXpChar.watch[d.q]
  if e then e.later = true end
  gdfXpChar.step = d.ret
  gdfXpChar.detour = nil
  gdf.Refresh(true)
end

-- plus rien a faire dans le coin (etape patrolUntil atteinte, ou fin du guide) et la
-- cible n'est toujours pas tombee : on la chasse avant de partir (« > » pour abandonner)
local function huntDue(g, i, label)
  for q, e in pairs(gdfXpChar.watch or {}) do
    if e.guide == g.name and not e.huntDone and gdf.PatrolWaiting(q)
        and ((label and e.untilLabel == label) or (not label)) then
      e.huntDone = true
      gdfXpChar.hunt = gdfXpChar.hunt or {}
      gdfXpChar.hunt[q] = true
      gdfXpChar.detour = { guide = g.name, q = q, ret = i, hunt = e.step }
      gdf.Print("|cffff8000Avant de quitter le coin|r : il reste à trouver la cible de " .. gdf.QuestName(q)
        .. ". « > » pour abandonner.")
      return true
    end
  end
end

-- chasser maintenant la cible surveillee (l'etape redevient bloquante)
function gdf.HuntNow()
  local w = gdfXpChar.watch or {}
  local g = gdf.CurrentGuide()
  for q, e in pairs(w) do
    if g and e.guide == g.name and not gdf.IsQuestComplete(q) then
      gdfXpChar.hunt = gdfXpChar.hunt or {}
      gdfXpChar.hunt[q] = true
      gdfXpChar.detour = { guide = g.name, q = q, ret = gdfXpChar.step, hunt = e.step }
      gdf.Refresh(true)
      return true
    end
  end
  gdf.Print("Aucune cible à surveiller dans ce guide.")
end

-- Avance jusqu'a la premiere etape pertinente et non terminee
function gdf.Advance()
  local g = gdf.CurrentGuide()
  if not g then return end
  local steps = gdf.GetSteps(g)
  local i = gdfXpChar.step or 1
  checkWatch(g, steps, i)
  local d = gdfXpChar.detour
  if d and d.guide ~= g.name then gdfXpChar.detour, d = nil, nil end
  if d then
    -- detour : etape de chasse, puis rendu et suites de la quete, puis retour
    local j
    if d.hunt then
      local s = steps[d.hunt]
      if s and gdf.StepRelevant(s) and not gdf.StepDone(s, d.hunt) then j = d.hunt end
    end
    j = j or pendingFor(steps, d.q, d.ret, d.skip)
    if j then
      gdfXpChar.step = j
      return
    end
    if gdfXpChar.hunt then gdfXpChar.hunt[d.q] = nil end
    i = d.ret
    gdfXpChar.detour = nil
  end
  while i <= #steps do
    local s = steps[i]
    if s._patrolQ then addWatch(g, s, i) end
    if s.label and huntDue(g, i, s.label) then
      gdfXpChar.step = i
      return gdf.Advance()
    end
    if gdf.StepRelevant(s) and not gdf.StepDone(s, i) then break end
    i = i + 1
  end
  if i > #steps and not gdfXpChar.detour then
    -- fin du guide : detours repousses
    checkWatch(g, steps, i, true)
    if gdfXpChar.detour or huntDue(g, i) then
      gdfXpChar.step = i
      return gdf.Advance()
    end
  end
  if i > #steps then
    local nxt = gdf.NextGuideName(g)
    if nxt and nxt ~= g.name then
      gdf.Print("Guide terminé, passage au suivant.")
      gdfXpChar.guide = nxt
      gdfXpChar.step = 1
      return gdf.Advance()
    end
    gdfXpChar.step = #steps + 1
    return
  end
  gdfXpChar.step = i
end

function gdf.Next()
  local g = gdf.CurrentGuide()
  if not g then return end
  local steps = gdf.GetSteps(g)
  local i = gdfXpChar.step
  local s = steps[i]
  if s then
    -- valide les elements manuels de l'etape courante
    gdf.SetManualDone(i, 0)
    for _, it in ipairs(gdf.ActiveElements(s)) do gdf.SetManualDone(i, it.idx) end
  end
  local d = gdfXpChar.detour
  if d then
    -- detour : on passe cette etape du detour (la chasse est abandonnee)
    if d.hunt == i then
      d.hunt = nil
      if gdfXpChar.hunt then gdfXpChar.hunt[d.q] = nil end
    else
      d.skip = d.skip or {}
      d.skip[i] = true
    end
    return gdf.Refresh(true)
  end
  i = i + 1
  while i <= #steps and not gdf.StepRelevant(steps[i]) do i = i + 1 end
  if i > #steps then
    local nxt = gdf.NextGuideName(g)
    if nxt then return gdf.SetGuide(nxt) end
  end
  gdfXpChar.step = math.min(i, #steps + 1)
  gdf.Refresh(true, true)
end

function gdf.Prev()
  local g = gdf.CurrentGuide()
  if not g then return end
  local steps = gdf.GetSteps(g)
  if gdfXpChar.detour then
    -- « < » pendant un detour : on le repousse et on revient ou on en etait
    return gdf.PostponeDetour()
  end
  local i = (gdfXpChar.step or 1) - 1
  while i > 1 and not gdf.StepRelevant(steps[i]) do i = i - 1 end
  if i < 1 then i = 1 end
  gdfXpChar.step = i
  -- annule la validation manuelle pour pouvoir refaire l'etape
  local prefix = gdfXpChar.guide .. "#" .. i .. "#"
  for k in pairs(gdfXpChar.manual) do
    if k:sub(1, #prefix) == prefix then gdfXpChar.manual[k] = nil end
  end
  gdf.Refresh(true, true)
end

-- Rafraichit l'etat ; noAdvance = ne pas sauter automatiquement l'etape affichee
function gdf.Refresh(force, noAdvance)
  if not gdfXpChar or not gdfXpChar.guide then return end
  gdf.InvalidateLog()
  if gdf.InvalidateSkills then gdf.InvalidateSkills() end
  if gdf.SyncProfessions then gdf.SyncProfessions() end
  gdf.UpdatePlayer()
  if not noAdvance then gdf.Advance() end
  gdf.SavePosition()
  if gdf.UpdateWaypoint then gdf.UpdateWaypoint(force) end
  if gdf.UpdateUI then gdf.UpdateUI() end
end

-- Choix du guide par defaut selon race et niveau
function gdf.DefaultGuide()
  gdf.UpdatePlayer()
  local lvl = UnitLevel("player")
  local byLevel = {
    {59, "59-60 Maleterres : fin de Darrowshire"}, {58, "58 Maleterres de l'Est"},
    {57, "57-58 Maleterres de l'Ouest"}, {56, "56-57 Berceau-de-l'Hiver -> Maleterres"},
    {55, "55-56 Berceau-de-l'Hiver"}, {54, "54-55 Gangrebois"}, {53, "53-54 Azshara"},
    {52, "52-53 Cratère d'Un'Goro"}, {51, "51-52 Tanaris"}, {50, "50-51 Gorge des Vents brulants"},
    {49, "49-50 Strangleronce : Baie-du-Butin"}, {47, "47-49 Les Hinterlands"},
    {46, "46-47 Feralas : l'Est"}, {45, "45-46 Feralas : Feathermoon"}, {44, "43-45 Tanaris"},
    {43, "43-44 La Rive claire : Port-Poudremèche"}, {42, "42-43 La Rive claire : Front ouest"},
    {41, "40-42 La Rive claire : Sunnyglade"},
    {40, "40 Forgefer : quêtes d'Uldaman"},
    {39, "39-40 La Rive claire : Tour de Terral"}, {38, "38-39 La Rive claire : Fort-Lointain"},
    {36, "36-38 Vallee de Strangleronce"}, {34, "34-36 Hautes-terres d'Arathi"},
    {32, "32-34 Hautebrande / Alterac"}, {31, "31-32 Hautes-terres d'Arathi"},
    {30, "30-31 Les Paluns : Dun Modr"},
  }
  for _, b in ipairs(byLevel) do
    if lvl >= b[1] and lvl < 60 and gdf.guides[b[2]] then return b[2] end
  end
  if lvl >= 21 and gdf.guides["21-23 Orneval / Serres-Rocheuses"] then
    return "21-23 Orneval / Serres-Rocheuses"
  end
  if lvl >= 13 then
    if gdf.player.race == "NightElf" then return "14-16 Darkshore" end
    if gdf.Route() == "est" then
      if lvl >= 18 and gdf.guides["18-20 Carmines / Marche de l'Ouest"] then return "18-20 Carmines / Marche de l'Ouest" end
      if lvl >= 16 and gdf.guides["16-18 Les Carmines"] then return "16-18 Les Carmines" end
      if lvl >= 15 and gdf.guides["15-16 Marche de l'Ouest"] then return "15-16 Marche de l'Ouest" end
    end
    return "13-15 Westfall"
  end
  for _, g in ipairs(gdf.guideList) do
    if g.defaultfor and gdf.EvalCond(g.defaultfor) then return g.name end
  end
  for _, g in ipairs(gdf.guideList) do
    if not g.dungeon then return g.name end
  end
end

--------------------------------------------------------------------------------
-- Guides de donjon : etat d'une quete de l'apercu {id, nom, niveau, requis, pre=, cond=, item=}
--------------------------------------------------------------------------------
local function questForMe(q)
  if q.cond and not gdf.EvalCond(q.cond) then return false end
  local races = gdf.QDB("Quest", q[1], "requiredRaces")
  if type(races) == "number" and races > 0 then
    local masks = { Human = 1, Dwarf = 4, NightElf = 8, Gnome = 64 }
    local m = masks[gdf.player.race]
    if m and (races % (m * 2)) < m then return false end
  end
  if gdf.QuestBlockedByProfession and gdf.QuestBlockedByProfession(q[1]) then return false end
  return true
end
gdf.DungeonQuestForMe = questForMe

-- renvoie code, texte : "done", "log", "ready", "item", "level", "pre"
function gdf.DungeonQuestState(q)
  local id = q[1]
  if gdf.IsTurnedIn(id) then return "done", "rendue" end
  if gdf.IsOnQuest(id) then
    if gdf.IsQuestComplete(id) then return "log", "terminée, à rendre" end
    return "log", "dans le journal"
  end
  if q[4] and q[4] > UnitLevel("player") then return "level", "niveau " .. q[4] .. " requis" end
  local preOk = gdf.IsQuestAvailable(id)
  if preOk and q.pre and not gdf.QDB("Quest", id, "name") then
    preOk = gdf.IsTurnedIn(q.pre[#q.pre][1])
  end
  if not preOk then
    local first
    for _, p in ipairs(q.pre or {}) do
      if not gdf.IsTurnedIn(p[1]) then first = p break end
    end
    return "pre", "prérequis : " .. (first and gdf.QuestName(first[1]):gsub("^Quête #%d+$", first[2]) or "quête précédente")
  end
  if q.item then return "item", "démarre par un objet trouvé dans le donjon" end
  return "ready", "disponible"
end

-- nombre de quetes rendues / faisables par ce personnage
function gdf.DungeonProgress(g)
  local ov = g.steps[1] and g.steps[1].overview
  if not ov then return 0, 0 end
  local done, total = 0, 0
  for _, q in ipairs(ov) do
    if questForMe(q) then
      total = total + 1
      if gdf.IsTurnedIn(q[1]) then done = done + 1 end
    end
  end
  return done, total
end
