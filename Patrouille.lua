-- gdfXp - alerte quand une cible qui patrouille (liste « A surveiller ») est en vue
-- On regarde les barres de noms qui apparaissent, la cible et le PNJ sous la souris :
-- si c'est le PNJ d'une quete surveillee, message d'alerte + son + crane sur sa tete.
local _, gdf = ...

local lastAlert = {}

local function npcId(unit)
  local guid = UnitGUID(unit)
  if not guid then return nil end
  local kind, _, _, _, _, id = strsplit("-", guid)
  if kind == "Creature" or kind == "Vehicle" then return tonumber(id) end
end

local function alert(unit, q, e)
  local now = GetTime()
  if (lastAlert[q] or 0) + 45 > now then return end
  lastAlert[q] = now
  local name = UnitName(unit) or (e.mob and gdf.QDB("Npc", e.mob, "name")) or "La cible"
  local msg = "|cffff4040" .. name .. " est en vue !|r  [" .. gdf.QuestName(q) .. "]"
  pcall(function()
    if RaidNotice_AddMessage and RaidWarningFrame and ChatTypeInfo and ChatTypeInfo.RAID_WARNING then
      RaidNotice_AddMessage(RaidWarningFrame, msg, ChatTypeInfo.RAID_WARNING)
    end
  end)
  gdf.Print(msg)
  pcall(PlaySound, (SOUNDKIT and SOUNDKIT.RAID_WARNING) or 8959, "Master")
  -- crane sur la cible pour la retrouver (si personne ne l'a deja marquee)
  if GetRaidTargetIndex and not GetRaidTargetIndex(unit) then pcall(SetRaidTarget, unit, 8) end
end

local function check(unit)
  local w = gdfXpChar and gdfXpChar.watch
  if not w or not next(w) or not UnitExists(unit) or UnitIsDead(unit) then return end
  local id = npcId(unit)
  if not id then return end
  for q, e in pairs(w) do
    if e.mob == id and gdf.IsOnQuest(q) and not gdf.IsQuestComplete(q) then
      alert(unit, q, e)
    end
  end
end

local f = CreateFrame("Frame")
for _, ev in ipairs({ "NAME_PLATE_UNIT_ADDED", "PLAYER_TARGET_CHANGED", "UPDATE_MOUSEOVER_UNIT" }) do
  pcall(f.RegisterEvent, f, ev)
end
f:SetScript("OnEvent", function(_, event, unit)
  if event == "PLAYER_TARGET_CHANGED" then unit = "target"
  elseif event == "UPDATE_MOUSEOVER_UNIT" then unit = "mouseover" end
  if unit then pcall(check, unit) end
end)
