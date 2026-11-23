-- gdfXp - metiers : niveau des competences, metiers suivis par le guide, fenetre de choix
local ADDON, gdf = ...

-- key = nom utilise dans les guides ; id = SkillLine (QuestieDB requiredSkill)
gdf.PROFS = {
  { key = "cooking",        id = 185, fr = "Cuisine",         en = "Cooking",        secondary = true },
  { key = "firstaid",       id = 129, fr = "Secourisme",      en = "First Aid",      secondary = true },
  { key = "fishing",        id = 356, fr = "Pêche",           en = "Fishing",        secondary = true },
  { key = "herbalism",      id = 182, fr = "Herboristerie",   en = "Herbalism" },
  { key = "mining",         id = 186, fr = "Minage",          en = "Mining" },
  { key = "skinning",       id = 393, fr = "Dépeçage",        en = "Skinning" },
  { key = "alchemy",        id = 171, fr = "Alchimie",        en = "Alchemy" },
  { key = "blacksmithing",  id = 164, fr = "Forge",           en = "Blacksmithing" },
  { key = "leatherworking", id = 165, fr = "Travail du cuir", en = "Leatherworking" },
  { key = "tailoring",      id = 197, fr = "Couture",         en = "Tailoring" },
  { key = "enchanting",     id = 333, fr = "Enchantement",    en = "Enchanting" },
  { key = "engineering",    id = 202, fr = "Ingénierie",      en = "Engineering" },
}
gdf.PROF, gdf.PROF_BY_ID = {}, {}
for _, p in ipairs(gdf.PROFS) do
  gdf.PROF[p.key] = p
  gdf.PROF_BY_ID[p.id] = p.key
end

-- Quetes de metier sans "requiredSkill" dans QuestieDB (on les masque si le metier n'est pas suivi)
gdf.QUEST_PROF = {
  [96626] = "cooking", [96629] = "cooking", [96634] = "cooking", [96646] = "cooking", -- Camping 101: Cooking
}

--------------------------------------------------------------------------------
-- Niveau des competences (lu dans la fenetre des competences du personnage)
--------------------------------------------------------------------------------
local levels
function gdf.InvalidateSkills() levels = nil end

local function lower(s) return s and s:lower() or nil end

function gdf.ScanSkills()
  if levels then return levels end
  levels = {}
  local byName = {}
  for _, p in ipairs(gdf.PROFS) do
    byName[lower(p.fr)] = p.key
    byName[lower(p.en)] = p.key
  end
  local GetNum = (C_SkillInfo and C_SkillInfo.GetNumSkillLines) or _G.GetNumSkillLines
  local GetInfo = (C_SkillInfo and C_SkillInfo.GetSkillLineInfo) or _G.GetSkillLineInfo
  if GetNum and GetInfo then
    local ok, n = pcall(GetNum)
    for i = 1, (ok and n or 0) do
      local name, isHeader, _, rank = GetInfo(i)
      if type(name) == "table" then name, isHeader, rank = name.name, name.isHeader, name.rank end
      local key = byName[lower(name)]
      if key and not isHeader and rank then levels[key] = rank end
    end
  end
  return levels
end

-- niveau actuel du metier, -1 s'il n'est pas appris
function gdf.SkillLevel(key)
  return gdf.ScanSkills()[key] or -1
end

-- le joueur a-t-il choisi de suivre ce metier dans le guide ?
function gdf.ProfWanted(key)
  local c = gdfXpChar
  return c and c.profs and c.profs[key] and true or false
end

-- Les metiers appris pour la premiere fois sont coches automatiquement
function gdf.SyncProfessions()
  local c = gdfXpChar
  if not c then return end
  c.profs = c.profs or {}
  c.profsSeen = c.profsSeen or {}
  for key, lvl in pairs(gdf.ScanSkills()) do
    if lvl >= 1 and not c.profsSeen[key] then
      c.profsSeen[key] = true
      if not c.profs[key] then
        c.profs[key] = true
        gdf.Print("Métier détecté : " .. gdf.PROF[key].fr .. " (suivi par le guide, /gdf metiers pour changer).")
      end
    end
  end
end

-- condition d'etape {metier, "<" ou ">=", niveau}
-- metier non suivi : seules les conditions "ne pas avoir le metier" (< 1) sont vraies
function gdf.SkillCond(c)
  local key, op, n = c[1], c[2], c[3] or 1
  if not gdf.ProfWanted(key) then return op == "<" and n <= 1 end
  local lvl = gdf.SkillLevel(key)
  if op == "<" then return lvl < n end
  return lvl >= n
end

-- metier associe a une quete (QuestieDB requiredSkill, sinon table QUEST_PROF), et niveau requis
function gdf.QuestProfession(q)
  local key, need = gdf.QUEST_PROF[q], nil
  local rs = gdf.QDB("Quest", q, "requiredSkill")
  if type(rs) == "table" and rs[1] then
    key = gdf.PROF_BY_ID[rs[1]] or key
    need = rs[2]
  end
  return key, need
end

-- quete de metier impossible ou non souhaitee pour ce personnage
function gdf.QuestBlockedByProfession(q)
  local key, need = gdf.QuestProfession(q)
  if not key then return false end
  if not gdf.ProfWanted(key) then return true end
  if need and gdf.SkillLevel(key) < need then return true end
  return false
end

--------------------------------------------------------------------------------
-- Fenetre de choix des metiers
--------------------------------------------------------------------------------
local panel
local function buildPanel()
  panel = CreateFrame("Frame", "gdfXpProfessions", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
  panel:SetSize(270, 60 + #gdf.PROFS * 22 + 40)
  panel:SetFrameStrata("DIALOG")
  panel:SetPoint("CENTER")
  panel:SetMovable(true)
  panel:EnableMouse(true)
  panel:RegisterForDrag("LeftButton")
  panel:SetScript("OnDragStart", panel.StartMoving)
  panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
  if panel.SetBackdrop then
    panel:SetBackdrop({
      bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
      edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
      tile = true, tileSize = 16, edgeSize = 14,
      insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
  end
  local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  title:SetPoint("TOP", 0, -10)
  title:SetText("gdfXp - Métiers suivis")
  local close = CreateFrame("Button", nil, panel, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", 0, 0)

  panel.checks = {}
  local y = -34
  for i, p in ipairs(gdf.PROFS) do
    if i == 4 then
      y = y - 6
    end
    local cb = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
    cb:SetSize(22, 22)
    cb:SetPoint("TOPLEFT", 12, y)
    cb.label = cb:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    cb.label:SetPoint("LEFT", cb, "RIGHT", 2, 0)
    cb:SetScript("OnClick", function(self)
      gdfXpChar.profs = gdfXpChar.profs or {}
      gdfXpChar.profs[p.key] = self:GetChecked() and true or nil
      gdf.UpdateProfPanel()
      gdf.Refresh(true)
    end)
    cb.prof = p
    panel.checks[i] = cb
    y = y - 22
  end
  local note = panel:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  note:SetPoint("TOPLEFT", 14, y - 6)
  note:SetPoint("RIGHT", -12, 0)
  note:SetJustifyH("LEFT")
  note:SetText("Les 3 premiers sont secondaires. 2 métiers principaux max.\nLe guide ajoute ou masque les étapes selon ce choix.")
  panel.note = note
  panel:Hide()
end

function gdf.UpdateProfPanel()
  if not panel or not panel:IsShown() then return end
  gdf.InvalidateSkills()
  local primaries = 0
  for _, cb in ipairs(panel.checks) do
    local p = cb.prof
    local wanted = gdf.ProfWanted(p.key)
    cb:SetChecked(wanted)
    if wanted and not p.secondary then primaries = primaries + 1 end
    local lvl = gdf.SkillLevel(p.key)
    cb.label:SetText(p.fr .. "  |cff909090" .. (lvl >= 0 and ("niveau " .. lvl) or "non appris") .. "|r")
  end
  panel.note:SetTextColor(primaries > 2 and 1 or 0.6, primaries > 2 and 0.3 or 0.6, primaries > 2 and 0.3 or 0.6)
end

function gdf.ToggleProfPanel()
  if not panel then buildPanel() end
  if panel:IsShown() then panel:Hide() return end
  panel:Show()
  gdf.UpdateProfPanel()
end
