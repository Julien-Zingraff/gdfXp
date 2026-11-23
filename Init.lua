-- gdfXp - initialisation et evenements
local ADDON, gdf = ...

local ev = CreateFrame("Frame")
local pending = false

-- regroupe les rafraichissements (plusieurs evenements arrivent souvent d'un coup)
local function schedule()
  if pending then return end
  pending = true
  C_Timer.After(0.3, function()
    pending = false
    gdf.Refresh()
  end)
end

-- valide un element "manuel" (point de vol, vol, foyer...) de l'etape courante
local function manualEvent(kind)
  local g = gdfXpChar and gdf.CurrentGuide()
  if not g then return end
  local idx = gdfXpChar.step
  local step = gdf.GetSteps(g)[idx]
  if not step then return end
  for _, it in ipairs(gdf.ActiveElements(step)) do
    if it.el[1] == kind then gdf.SetManualDone(idx, it.idx) end
  end
  schedule()
end

ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function(self, event, ...)
  if event == "PLAYER_LOGIN" then
    gdfXpChar = gdfXpChar or {}
    gdfXpChar.manual = gdfXpChar.manual or {}
    gdf.UpdatePlayer()
    if gdf.player.faction ~= "Alliance" then
      gdf.Print("ce guide est prévu pour l'Alliance.")
    end
    if not gdf.ResolveGuideName(gdfXpChar.guide) then
      gdfXpChar.guide = gdf.DefaultGuide()
      gdfXpChar.step = 1
    end
    if gdfXpChar.pos then
      local p = gdfXpChar.pos
      gdf.frame:ClearAllPoints()
      gdf.frame:SetPoint(p[1], UIParent, p[2], p[3], p[4])
    end
    if not TomTom then gdf.Print("TomTom n'est pas chargé : pas de flèche (les coordonnées restent affichées).") end
    if not _G.QuestDB then gdf.Print("QuestieDB n'est pas chargé : seules les coordonnées des guides 1-20 seront disponibles.") end

    for _, e in ipairs({
      "QUEST_ACCEPTED", "QUEST_REMOVED", "QUEST_LOG_UPDATE", "UNIT_QUEST_LOG_CHANGED",
      "PLAYER_LEVEL_UP", "BAG_UPDATE_DELAYED", "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED",
      "SPELLS_CHANGED", "LEARNED_SPELL_IN_TAB", "QUEST_TURNED_IN", "TAXIMAP_OPENED",
      "PLAYER_CONTROL_LOST", "HEARTHSTONE_BOUND", "MERCHANT_CLOSED", "UNIT_SPELLCAST_SUCCEEDED",
      "SKILL_LINES_CHANGED", "CHAT_MSG_SKILL",
    }) do
      pcall(self.RegisterEvent, self, e)
    end
    C_Timer.After(2, function()
      -- guide revenu a l'etape 1 : on se recale d'apres les quetes faites
      if (gdfXpChar.step or 1) <= 1 and gdf.guides[gdfXpChar.guide] then
        gdfXpChar.step = gdf.DetectStep(gdfXpChar.guide)
      end
      gdf.Refresh(true)
    end)
    gdf.Print("chargé. Tapez /gdf pour l'aide.")
    return
  end

  if event == "QUEST_TURNED_IN" then
    local q = ...
    if q then gdf.turnedIn[q] = true end
  elseif event == "TAXIMAP_OPENED" then
    return manualEvent("fp")
  elseif event == "PLAYER_CONTROL_LOST" then
    C_Timer.After(1, function() if UnitOnTaxi("player") then manualEvent("fly") end end)
    return
  elseif event == "HEARTHSTONE_BOUND" then
    return manualEvent("home")
  elseif event == "MERCHANT_CLOSED" then
    return manualEvent("vendor")
  elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
    local unit, _, spellID = ...
    if unit == "player" and spellID == 8690 then manualEvent("hs") end
    return
  elseif event == "SKILL_LINES_CHANGED" or event == "CHAT_MSG_SKILL" then
    if gdf.UpdateProfPanel then gdf.UpdateProfPanel() end
  elseif event == "UNIT_QUEST_LOG_CHANGED" then
    local unit = ...
    if unit ~= "player" then return end
  end
  schedule()
end)
