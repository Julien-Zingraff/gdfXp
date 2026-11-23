-- gdfXp - fenetre du guide
local ADDON, gdf = ...

local YELLOW, GREEN, GREY, WHITE = "|cffffd100", "|cff40ff40", "|cff909090", "|cffffffff"

local function spellName(id)
  if C_Spell and C_Spell.GetSpellName then return C_Spell.GetSpellName(id) end
  if GetSpellInfo then return (GetSpellInfo(id)) end
end

local function itemName(id)
  if C_Item and C_Item.GetItemNameByID then
    local n = C_Item.GetItemNameByID(id)
    if n then return n end
  end
  if GetItemInfo then return (GetItemInfo(id)) end
end

local function mapName(id)
  local info = C_Map.GetMapInfo(id)
  return info and info.name or ("carte " .. id)
end

-- textes des guides : {i:ID:Nom} = objet, {s:ID:Nom} = sort (nom localise si connu)
function gdf.FormatText(t)
  if not t then return nil end
  t = t:gsub("{i:(%d+):([^}]*)}", function(id, name) return itemName(tonumber(id)) or name end)
  t = t:gsub("{s:(%d+):([^}]*)}", function(id, name) return spellName(tonumber(id)) or name end)
  return t
end

-- PNJ a aller voir pour une etape (champ npc, ou npcq = PNJ qui termine la quete)
local function stepNpcName(step)
  local npc = gdf.StepNpc(step)
  if npc then return gdf.QDB("Npc", npc, "name") end
  if step.npcq then
    local who = gdf.QDB("Quest", step.npcq, "finishedBy")
    if type(who) == "table" and who[1] and who[1][1] then return gdf.QDB("Npc", who[1][1], "name") end
  end
  return step.target
end

local function npcFor(q, field)
  local who = gdf.QDB("Quest", q, field)
  if type(who) == "table" and who[1] and who[1][1] then
    return gdf.QDB("Npc", who[1][1], "name")
  end
end

-- Texte d'un element du guide
local function elementText(el, step)
  local k, a, b = el[1], el[2], el[3]
  if k == "accept" then
    local npc = npcFor(a, "startedBy") or step.target
    return "Prendre " .. YELLOW .. "[" .. gdf.QuestName(a) .. "]|r" .. (npc and (" - " .. npc) or "")
  elseif k == "turnin" then
    local npc = npcFor(a, "finishedBy") or step.target
    return "Rendre " .. YELLOW .. "[" .. gdf.QuestName(a) .. "]|r" .. (npc and (" - " .. npc) or "")
  elseif k == "complete" then
    local objs = gdf.GetObjectives(a)
    if b and objs[b] and objs[b].text and objs[b].text ~= "" then
      return "Accomplir : " .. objs[b].text .. GREY .. " (" .. gdf.QuestName(a) .. ")|r"
    end
    local parts = {}
    for _, o in ipairs(objs) do
      if o.text and o.text ~= "" then table.insert(parts, o.text) end
    end
    if #parts > 0 then
      return "Accomplir " .. YELLOW .. "[" .. gdf.QuestName(a) .. "]|r : " .. table.concat(parts, ", ")
    end
    return "Accomplir " .. YELLOW .. "[" .. gdf.QuestName(a) .. "]|r"
  elseif k == "xp" then
    return "Atteindre le niveau " .. a
  elseif k == "train" then
    return "Apprendre " .. YELLOW .. (spellName(a) or ("sort #" .. a)) .. "|r" .. (step.target and (" - " .. step.target) or "")
  elseif k == "collect" then
    return "Obtenir " .. (b or 1) .. " x " .. (itemName(a) or ("objet #" .. a))
  elseif k == "skill" then
    local p = gdf.PROF[a]
    local fr = p and p.fr or a
    local who = stepNpcName(step)
    if (b or 1) <= 1 then
      return "Apprendre le métier " .. YELLOW .. fr .. "|r" .. (who and (" - " .. who) or "")
    end
    return "Monter " .. YELLOW .. fr .. "|r à " .. b .. GREY .. " (actuel : " .. math.max(gdf.SkillLevel(a), 0) .. ")|r"
  elseif k == "fp" then
    return "Récupérer le point de vol" .. (a and (" : " .. a) or "")
  elseif k == "fly" then
    return "Prendre un vol vers " .. (a or "la destination")
  elseif k == "home" then
    return "Lier la pierre de foyer" .. (a and (" : " .. a) or " à cette auberge")
  elseif k == "hs" then
    return "Utiliser la pierre de foyer" .. (a and (" (" .. a .. ")") or "")
  elseif k == "vendor" then
    return "Vendre les objets inutiles / réparer" .. (step.target and (" - " .. step.target) or "")
  elseif k == "zone" then
    return "Aller en " .. mapName(a)
  end
  return nil
end

function gdf.StepTitle(step, idx)
  for _, it in ipairs(gdf.ActiveElements(step)) do
    if not gdf.ElementDone(it.el, idx, it.idx) then
      local t = elementText(it.el, step)
      if t then return (t:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
    end
  end
  return gdf.FormatText(step.t) or "Aller au point indiqué"
end

--------------------------------------------------------------------------------
-- Fenetre principale
--------------------------------------------------------------------------------
local f = CreateFrame("Frame", "gdfXpFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
f:SetSize(330, 140)
f:SetPoint("RIGHT", UIParent, "RIGHT", -60, 120)
f:SetMovable(true)
f:EnableMouse(true)
f:RegisterForDrag("LeftButton")
f:SetClampedToScreen(true)
f:SetScript("OnDragStart", f.StartMoving)
f:SetScript("OnDragStop", function(self)
  self:StopMovingOrSizing()
  local p, _, rp, x, y = self:GetPoint()
  gdfXpChar.pos = { p, rp, x, y }
end)
if f.SetBackdrop then
  f:SetBackdrop({
    bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true, tileSize = 16, edgeSize = 14,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
  })
  f:SetBackdropColor(0, 0, 0, 0.75)
  f:SetBackdropBorderColor(0.6, 0.6, 0.6, 1)
end
f:Hide()
gdf.frame = f

local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
title:SetPoint("TOPLEFT", 8, -7)
title:SetPoint("TOPRIGHT", -70, -7)
title:SetJustifyH("LEFT")
title:SetWordWrap(false)

local body = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
body:SetPoint("TOPLEFT", 8, -26)
body:SetPoint("TOPRIGHT", -8, -26)
body:SetJustifyH("LEFT")
body:SetJustifyV("TOP")
body:SetSpacing(2)

local footer = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
footer:SetPoint("BOTTOMLEFT", 8, 7)
footer:SetJustifyH("LEFT")

local function makeButton(text, w, onClick)
  local b = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
  b:SetSize(w, 18)
  b:SetText(text)
  b:SetScript("OnClick", onClick)
  return b
end

local nextBtn = makeButton(">", 24, function() gdf.Next() end)
nextBtn:SetPoint("TOPRIGHT", -6, -5)
local prevBtn = makeButton("<", 24, function() gdf.Prev() end)
prevBtn:SetPoint("RIGHT", nextBtn, "LEFT", -2, 0)
local listBtn = makeButton("Guides", 52, function() gdf.ToggleList() end)
listBtn:SetPoint("BOTTOMRIGHT", -6, 5)
local profBtn = makeButton("Métiers", 56, function() gdf.ToggleProfPanel() end)
profBtn:SetPoint("RIGHT", listBtn, "LEFT", -2, 0)
local retBtn = makeButton("Retour", 52, function() gdf.ReturnFromDungeon() end)
retBtn:SetPoint("RIGHT", profBtn, "LEFT", -2, 0)
retBtn:SetScript("OnEnter", function(self)
  GameTooltip:SetOwner(self, "ANCHOR_TOP")
  local r = gdfXpChar.ret
  GameTooltip:SetText("Revenir au guide de leveling" .. (r and ("\n" .. r.guide) or ""), 1, 1, 1, 1, true)
  GameTooltip:Show()
end)
retBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
retBtn:Hide()

-- bouton « Plus tard » : repousse le detour en cours (rendu d'une cible qui patrouille)
local laterBtn = makeButton("Plus tard", 64, function() gdf.PostponeDetour() end)
laterBtn:SetPoint("RIGHT", profBtn, "LEFT", -2, 0)
laterBtn:SetScript("OnEnter", function(self)
  GameTooltip:SetOwner(self, "ANCHOR_TOP")
  GameTooltip:SetText("Revenir tout de suite à l'étape en cours.\nLe détour sera proposé à la fin du guide.", 1, 1, 1, 1, true)
  GameTooltip:Show()
end)
laterBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
laterBtn:Hide()

-- lignes « A surveiller » : quetes dont la cible patrouille
function gdf.WatchLines()
  local lines = {}
  local d = gdfXpChar.detour
  for q, e in pairs(gdfXpChar.watch or {}) do
    if not (d and d.q == q) and gdf.IsOnQuest(q) then
      local mob = e.mob and gdf.QDB("Npc", e.mob, "name")
      if gdf.IsQuestComplete(q) then
        table.insert(lines, GREEN .. "Cible tuée|r : rendre " .. YELLOW .. "[" .. gdf.QuestName(q) .. "]|r"
          .. ((npcFor(q, "finishedBy") and (" - " .. npcFor(q, "finishedBy"))) or "")
          .. GREY .. (e.later and " (en fin de guide)" or "") .. "|r")
      else
        table.insert(lines, "|cffff4040À surveiller :|r " .. (mob and (WHITE .. mob .. "|r - ") or "")
          .. GREY .. gdf.FormatText(e.route or "") .. " (" .. gdf.QuestName(q) .. ")|r")
      end
    end
  end
  if #lines > 0 then
    table.insert(lines, 1, " ")
  end
  return lines
end

-- apercu des quetes d'un donjon (premiere etape des guides de donjon)
local STATE_COLOR = { done = GREEN, log = YELLOW, ready = WHITE, item = "|cffb0b0ff", level = "|cffff6060", pre = "|cffff9900" }
local function overviewLines(step)
  local lines, shown, hidden = {}, 0, 0
  for _, q in ipairs(step.overview) do
    if gdf.DungeonQuestForMe(q) then
      if shown < 14 then
        local code, txt = gdf.DungeonQuestState(q)
        local icon = code == "done" and "|TInterface\\RaidFrame\\ReadyCheck-Ready:12|t "
          or (code == "level" or code == "pre") and "|TInterface\\RaidFrame\\ReadyCheck-NotReady:12|t "
          or "|TInterface\\RaidFrame\\ReadyCheck-Waiting:12|t "
        local name = gdf.QuestName(q[1])
        if name:match("^Quête #") then name = q[2] end
        table.insert(lines, icon .. (STATE_COLOR[code] or WHITE) .. name .. "|r" .. GREY .. " (" .. q[3] .. ") - " .. txt .. "|r")
        shown = shown + 1
      else
        hidden = hidden + 1
      end
    end
  end
  if shown == 0 then table.insert(lines, GREY .. "Aucune quête de ce donjon pour ce personnage.|r") end
  if hidden > 0 then table.insert(lines, GREY .. "... et " .. hidden .. " autre(s)|r") end
  return lines
end

local function stepLines(step, idx)
  local lines = {}
  if step.overview then
    table.insert(lines, YELLOW .. "Quêtes du donjon :|r")
    for _, l in ipairs(overviewLines(step)) do table.insert(lines, l) end
  end
  local els = gdf.ActiveElements(step)
  for _, it in ipairs(els) do
    local t = elementText(it.el, step)
    if t then
      local done = gdf.ElementDone(it.el, idx, it.idx)
      table.insert(lines, (done and ("|TInterface\\RaidFrame\\ReadyCheck-Ready:12|t " .. GREY .. t:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") .. "|r")
        or ("|TInterface\\RaidFrame\\ReadyCheck-Waiting:12|t " .. t)))
    end
  end
  if #els == 0 and step.go then table.insert(lines, "|TInterface\\RaidFrame\\ReadyCheck-Waiting:12|t Aller au point indiqué (flèche)") end
  if step.use then
    table.insert(lines, "|cffff8000Utiliser l'objet de quête : [" .. (itemName(step.use) or ("objet #" .. step.use)) .. "]|r")
  end
  if step.t then
    table.insert(lines, GREY .. gdf.FormatText(step.t):gsub("\n", "|r\n" .. GREY) .. "|r")
  end
  -- rappels de fond (metiers...) actifs a cette etape
  local seen, n = {}, 0
  for _, r in ipairs(gdf.ActiveReminders()) do
    local txt = r.step.t and gdf.FormatText(r.step.t) or gdf.StepTitle(r.step, r.idx)
    for _, it in ipairs(gdf.ActiveElements(r.step)) do
      if not gdf.ElementDone(it.el, r.idx, it.idx) then
        local et = elementText(it.el, r.step)
        if et then txt = txt .. "\n" .. et end
      end
    end
    local key = txt:match("^[^\n]*")  -- variantes RXP d'un meme rappel : une seule ligne
    if not seen[key] and n < 3 then
      seen[key] = true
      n = n + 1
      table.insert(lines, "|cffff8000Rappel :|r " .. txt:gsub("\n", "\n    "))
    end
  end
  -- cibles qui patrouillent, surveillees pendant qu'on fait autre chose
  for _, l in ipairs(gdf.WatchLines()) do table.insert(lines, l) end
  -- metiers coches mais pas encore appris
  local isLearnStep = false
  for _, it in ipairs(els) do
    if it.el[1] == "skill" then isLearnStep = true end
  end
  if not isLearnStep then
    local todo = {}
    for _, p in ipairs(gdf.PROFS) do
      if gdf.ProfWanted(p.key) and gdf.SkillLevel(p.key) < 1 then table.insert(todo, p.fr) end
    end
    if #todo > 0 then
      table.insert(lines, GREY .. "Métier(s) à apprendre chez un maître : " .. table.concat(todo, ", ") .. "|r")
    end
  end
  return lines
end

function gdf.UpdateDistanceText()
  if not f:IsShown() then return end
  local p = gdf.target
  if p and gdf.Distance then
    local d = gdf.Distance(p.map, p.x, p.y)
    footer:SetText(string.format("%.1f, %.1f%s", p.x * 100, p.y * 100, d and string.format("  -  %d m", d) or ""))
  else
    footer:SetText("")
  end
end

function gdf.UpdateUI()
  if not gdfXpChar or gdfXpChar.hidden then f:Hide() return end
  f:Show()
  local g = gdf.CurrentGuide()
  if not g then
    title:SetText("gdfXp")
    body:SetText("Aucun guide. Cliquez sur « Guides ».")
    return
  end
  local steps = gdf.GetSteps(g)
  local idx = gdfXpChar.step
  retBtn:SetShown(g.dungeon and true or false)
  local d = gdfXpChar.detour
  laterBtn:SetShown(d and not g.dungeon and true or false)
  title:SetText((d and "|cffff8000Détour|r " or "") .. g.name .. GREY .. "  " .. math.min(idx, #steps) .. "/" .. #steps .. "|r")
  local step = steps[idx]
  if not step and g.dungeon then
    body:SetText(GREEN .. "Donjon terminé !|r\nCliquez sur « Retour » pour reprendre "
      .. (gdfXpChar.ret and ("« " .. gdfXpChar.ret.guide .. " »") or "le guide de leveling") .. ".")
  elseif not step then
    body:SetText(GREEN .. "Guide terminé !|r" .. (g.next and "" or "\nChoisissez un autre guide."))
  else
    local lines = stepLines(step, idx)
    if d then
      table.insert(lines, 1, "|cffff8000Détour|r " .. GREY .. (d.hunt and "chasse de la cible" or ("pour [" .. gdf.QuestName(d.q) .. "]"))
        .. ", puis retour à l'étape " .. d.ret .. ". « Plus tard » ou « < » pour revenir tout de suite.|r")
    end
    -- apercu de l'etape suivante pertinente
    local j = idx + 1
    while steps[j] and not gdf.StepRelevant(steps[j]) do j = j + 1 end
    if steps[j] and not d then
      table.insert(lines, " ")
      table.insert(lines, GREY .. "Ensuite : " .. gdf.StepTitle(steps[j], j) .. "|r")
    end
    body:SetText(table.concat(lines, "\n"))
  end
  f:SetHeight(math.max(80, body:GetStringHeight() + 52))
  gdf.UpdateDistanceText()
end

--------------------------------------------------------------------------------
-- Liste des guides
--------------------------------------------------------------------------------
local list = CreateFrame("Frame", "gdfXpGuideList", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
list:SetSize(320, 40)
list:SetFrameStrata("DIALOG")
list:SetPoint("TOPRIGHT", f, "TOPLEFT", -4, 0)
if list.SetBackdrop then
  list:SetBackdrop(f:GetBackdrop())
  list:SetBackdropColor(0, 0, 0, 0.9)
end
list:Hide()
list:EnableMouse(true)
local listButtons = {}

-- onglets : guides de leveling par zone / guides de donjon
local tabs = {}
local function makeTab(key, text, x)
  local b = CreateFrame("Button", nil, list, "UIPanelButtonTemplate")
  b:SetSize(100, 18)
  b:SetText(text)
  b:SetPoint("TOPLEFT", x, -6)
  b:SetScript("OnClick", function()
    gdfXpChar.listTab = key
    gdf.ShowList()
  end)
  tabs[key] = b
end
makeTab("zones", "Zones", 8)
makeTab("donjons", "Donjons", 110)
local closeBtn = CreateFrame("Button", nil, list, "UIPanelCloseButton")
closeBtn:SetSize(22, 22)
closeBtn:SetPoint("TOPRIGHT", -2, -3)

local listHeader = list:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
listHeader:SetPoint("TOPLEFT", 8, -28)
listHeader:SetPoint("TOPRIGHT", -8, -28)
listHeader:SetJustifyH("LEFT")
listHeader:SetWordWrap(false)

local function listButton(n)
  local b = listButtons[n]
  if not b then
    b = CreateFrame("Button", nil, list)
    b:SetSize(304, 15)
    b.text = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    b.text:SetPoint("LEFT")
    b.text:SetPoint("RIGHT", -60, 0)
    b.text:SetJustifyH("LEFT")
    b.text:SetWordWrap(false)
    b.right = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    b.right:SetPoint("RIGHT")
    b.right:SetJustifyH("RIGHT")
    b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    listButtons[n] = b
  end
  return b
end

-- couleur d'un donjon selon le niveau du joueur (comme les quetes)
local function dungeonColor(g, lvl)
  if lvl < g.lvlLow - 2 then return "|cffff4040" end   -- trop haut
  if lvl < g.lvlLow then return "|cffff9900" end
  if lvl <= g.lvlHigh then return "|cff40ff40" end     -- adapte
  return GREY                                          -- trop facile
end

function gdf.ShowList()
  local tab = gdfXpChar.listTab or "zones"
  for k, b in pairs(tabs) do
    if k == tab then b:LockHighlight() b:Disable() else b:UnlockHighlight() b:Enable() end
  end
  local y, n = -44, 0
  local lastGroup
  local lvl = UnitLevel("player")
  local function add(text, right, onClick)
    n = n + 1
    local b = listButton(n)
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", 8, y)
    b.text:SetText(text)
    b.right:SetText(right or "")
    b:SetScript("OnClick", function() onClick() list:Hide() end)
    b:Show()
    y = y - 15
  end
  if tab == "donjons" then
    listHeader:SetText("Vert : adapté à votre niveau  -  x/y : quêtes rendues")
    local cur = gdf.CurrentGuide()
    if cur and cur.dungeon then
      add(YELLOW .. "<< Revenir au guide de leveling|r", nil, gdf.ReturnFromDungeon)
      y = y - 4
    end
    local ds = {}
    for _, g in ipairs(gdf.guideList) do if g.dungeon then table.insert(ds, g) end end
    table.sort(ds, function(a, b) return (a.order or 0) < (b.order or 0) end)
    for _, g in ipairs(ds) do
      local done, total = gdf.DungeonProgress(g)
      local current = gdfXpChar.guide == g.name
      add((current and "> " or "") .. dungeonColor(g, lvl) .. g.name .. "|r" .. GREY .. "  " .. g.level .. "|r",
        total == 0 and (GREY .. "aucune|r") or ((done == total and GREEN or GREY) .. done .. "/" .. total .. "|r"),
        function() gdf.SetGuide(g.name) end)
    end
  else
    listHeader:SetText("Guides de leveling, zone par zone.")
    for _, g in ipairs(gdf.guideList) do
      if not g.dungeon and (not g.hidden or g.next) then
        if g.group ~= lastGroup then
          y = y - 4
          lastGroup = g.group
        end
        local current = gdfXpChar.guide == g.name
        add((current and GREEN or WHITE) .. g.name .. "|r", GREY .. (g.group or ""):gsub("^gdfXp ", ""):gsub("^Alliance ", "") .. "|r",
          function() gdf.SetGuide(g.name) end)
      end
    end
  end
  for i = n + 1, #listButtons do listButtons[i]:Hide() end
  list:SetHeight(-y + 8)
  list:Show()
end

function gdf.ToggleList(tab)
  if list:IsShown() and (not tab or tab == gdfXpChar.listTab) then list:Hide() return end
  if tab then gdfXpChar.listTab = tab end
  gdf.ShowList()
end

--------------------------------------------------------------------------------
-- Commandes
--------------------------------------------------------------------------------
SLASH_GDFXP1 = "/gdf"
SLASH_GDFXP2 = "/gdfxp"
SlashCmdList.GDFXP = function(msg)
  msg = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
  if msg == "" or msg == "show" or msg == "hide" then
    gdfXpChar.hidden = not gdfXpChar.hidden
    if msg == "show" then gdfXpChar.hidden = false elseif msg == "hide" then gdfXpChar.hidden = true end
    gdf.UpdateUI()
  elseif msg == "guides" or msg == "liste" or msg == "zones" then
    gdfXpChar.hidden = false
    gdf.UpdateUI()
    gdf.ToggleList("zones")
  elseif msg == "donjons" or msg == "donjon" or msg == "dungeons" then
    gdfXpChar.hidden = false
    gdf.UpdateUI()
    gdf.ToggleList("donjons")
  elseif msg == "retour" then
    gdf.ReturnFromDungeon()
  elseif msg == "suivant" or msg == "next" then
    gdf.Next()
  elseif msg == "precedent" or msg == "prev" then
    gdf.Prev()
  elseif msg == "fleche" or msg == "arrow" then
    gdfXpChar.arrowOff = not gdfXpChar.arrowOff
    gdf.Print("Flèche TomTom " .. (gdfXpChar.arrowOff and "désactivée" or "activée"))
    gdf.Refresh(true)
  elseif msg == "route" then
    gdfXpChar.route = (gdf.Route() == "est") and "sombrivage" or "est"
    for _, g in pairs(gdf.guides) do g._steps = nil end
    gdf.Print("Route 15-20 : " .. (gdfXpChar.route == "est"
      and "Marche de l'Ouest / Les Carmines (sans Sombrivage)" or "par Sombrivage (RestedXP)"))
    gdf.Refresh(true)
  elseif msg == "chasser" or msg == "chasse" then
    gdf.HuntNow()
  elseif msg == "plustard" or msg == "plus tard" then
    gdf.PostponeDetour()
  elseif msg == "auto" then
    gdf.SetGuide(gdf.DefaultGuide())
  elseif msg == "journal" or msg == "debug" then
    -- diagnostic : quetes vues dans le journal et etat de l'etape courante
    gdf.InvalidateLog()
    local log = gdf.ScanLog()
    gdf.Print("Journal (" .. #log.list .. " quêtes) :")
    for _, e in ipairs(log.list) do
      gdf.Print(("  #%s %s%s"):format(tostring(e.id), e.title, e.complete == 1 and " (terminée)" or ""))
    end
    local step = gdf.GetSteps(gdf.CurrentGuide())[gdfXpChar.step]
    if step then
      for _, it in ipairs(gdf.ActiveElements(step)) do
        local k, q = it.el[1], it.el[2]
        if type(q) == "number" and (k == "accept" or k == "turnin" or k == "complete") then
          gdf.Print(("  étape : %s %d %s -> dans le journal=%s, rendue=%s"):format(k, q, gdf.QuestName(q),
            tostring(gdf.IsOnQuest(q)), tostring(gdf.IsTurnedIn(q))))
        end
      end
    end
  elseif msg == "metiers" or msg == "métiers" or msg == "metier" or msg == "prof" then
    gdf.ToggleProfPanel()
  elseif msg == "reset" then
    gdfXpChar.manual = {}
    gdfXpChar.where = {}
    gdf.SetGuide(gdfXpChar.guide or gdf.DefaultGuide(), 1)
  elseif msg == "reprendre" or msg == "sync" then
    -- recale le guide courant d'apres les quetes faites / en cours
    local name = gdfXpChar.guide
    if name then
      gdfXpChar.step = gdf.DetectStep(name)
      gdf.Print("Reprise à l'étape " .. gdfXpChar.step .. " d'après vos quêtes.")
      gdf.Refresh(true)
    end
  elseif msg == "fut" or msg == "fût" or msg == "citation" then
    SlashCmdList.GDFFACT("")
  else
    gdf.Print("Commandes : /gdf (afficher/masquer), /gdf guides, /gdf donjons, /gdf retour, /gdf suivant, /gdf precedent, /gdf fleche, /gdf auto, /gdf route, /gdf metiers, /gdf chasser, /gdf plustard, /gdf reprendre, /gdf reset, /gdf journal")
  end
end
