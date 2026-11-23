-- gdfXp - calcul de la destination de l'etape courante et fleche TomTom
local ADDON, gdf = ...

local function HBD()
  return LibStub and LibStub("HereBeDragons-2.0", true)
end

-- Convertit un point de guide {map, x, y, w=true?} en {map, x(0-1), y(0-1)}
local function convertGoto(g)
  local map, x, y = g[1], g[2], g[3]
  if g.w then
    local hbd = HBD()
    if not hbd then return nil end
    local zx, zy = hbd:GetZoneCoordinatesFromWorld(x, y, map)
    if not zx then return nil end
    return { map = map, x = zx, y = zy }
  end
  return { map = map, x = x / 100, y = y / 100 }
end

local function playerPos()
  local hbd = HBD()
  if hbd then
    local x, y, map = hbd:GetPlayerZonePosition()
    if x then return map, x, y end
  end
  local map = C_Map.GetBestMapForUnit("player")
  if map then
    local pos = C_Map.GetPlayerMapPosition(map, "player")
    if pos then
      local x, y = pos:GetXY()
      return map, x, y
    end
  end
end

local function distance(map, x, y)
  local hbd = HBD()
  local pm, px, py = playerPos()
  if not (hbd and pm) then return nil end
  local d = hbd:GetZoneDistance(pm, px, py, map, x, y)
  return d
end
gdf.Distance = distance

function gdf.DistanceToStepGoto(step)
  if not step.go then return nil end
  local p = convertGoto(step.go[1])
  if not p then return nil end
  return distance(p.map, p.x, p.y)
end

-- Ajoute les points d'apparition QuestieDB {[areaId] = {{x,y},...}} a la liste
local function addSpawns(list, spawns)
  if type(spawns) ~= "table" then return end
  for area, pts in pairs(spawns) do
    local map = gdf.areaToMap[area]
    if map and type(pts) == "table" then
      for _, p in ipairs(pts) do
        if type(p) == "table" and p[1] and p[1] >= 0 then
          table.insert(list, { map = map, x = p[1] / 100, y = p[2] / 100 })
        end
      end
    end
  end
end

local function addNpc(list, id)
  addSpawns(list, gdf.QDB("Npc", id, "spawns"))
end

local function addObject(list, id)
  addSpawns(list, gdf.QDB("Object", id, "spawns"))
end

local function addStarters(list, starters)
  if type(starters) ~= "table" then return end
  for _, id in ipairs(starters[1] or {}) do addNpc(list, id) end
  for _, id in ipairs(starters[2] or {}) do addObject(list, id) end
end

local function addItemSources(list, item)
  local drops = gdf.QDB("Item", item, "npcDrops")
  if type(drops) == "table" then for _, id in ipairs(drops) do addNpc(list, id) end end
  local odrops = gdf.QDB("Item", item, "objectDrops")
  if type(odrops) == "table" then for _, id in ipairs(odrops) do addObject(list, id) end end
end

local function addObjectives(list, q)
  local obj = gdf.QDB("Quest", q, "objectives")
  if type(obj) == "table" then
    for _, o in ipairs(obj[1] or {}) do addNpc(list, o[1]) end      -- creatures
    for _, o in ipairs(obj[2] or {}) do addObject(list, o[1]) end   -- objets
    for _, o in ipairs(obj[3] or {}) do addItemSources(list, o[1]) end -- objets a ramasser
    for _, o in ipairs(obj[5] or {}) do                             -- kill credit
      if type(o[1]) == "table" then for _, id in ipairs(o[1]) do addNpc(list, id) end end
    end
  end
  local trig = gdf.QDB("Quest", q, "triggerEnd")
  if type(trig) == "table" then addSpawns(list, trig[2]) end
end

-- Choisit le point le plus proche du joueur (ou le premier de la carte courante)
local function nearest(list)
  if #list == 0 then return nil end
  local best, bestD
  local pm = playerPos()
  for _, p in ipairs(list) do
    local d = distance(p.map, p.x, p.y)
    if d and (not bestD or d < bestD) then best, bestD = p, d end
  end
  if best then return best end
  for _, p in ipairs(list) do
    if p.map == pm then return p end
  end
  return list[1]
end

-- Destination de l'etape : premier element non fait, sinon point du guide
function gdf.StepTarget(step, stepIdx)
  -- les points du guide (RestedXP) sont prioritaires : ils sont choisis a la main
  if step.go then
    for _, g in ipairs(step.go) do
      if gdf.EvalCond(g.cond) then
        local p = convertGoto(g)
        if p then return p end
      end
    end
  end
  -- PNJ indique par l'etape (ex. maitre de metier)
  local npc = gdf.StepNpc(step)
  if npc or step.npcq then
    local list = {}
    if npc then addNpc(list, npc) end
    if step.npcq then addStarters(list, gdf.QDB("Quest", step.npcq, "finishedBy")) end
    local p = nearest(list)
    if p then return p end
  end
  for _, it in ipairs(gdf.ActiveElements(step)) do
    local el = it.el
    if not gdf.ElementDone(el, stepIdx, it.idx) then
      local list = {}
      if el[1] == "accept" then
        addStarters(list, gdf.QDB("Quest", el[2], "startedBy"))
      elseif el[1] == "turnin" then
        addStarters(list, gdf.QDB("Quest", el[2], "finishedBy"))
      elseif el[1] == "complete" then
        addObjectives(list, el[2])
        if #list == 0 then addStarters(list, gdf.QDB("Quest", el[2], "finishedBy")) end
      end
      local p = nearest(list)
      if p then return p end
    end
  end
  -- position de secours (quete inconnue de QuestieDB)
  if step.alt and not gdf.StepDone(step, stepIdx) then return convertGoto(step.alt) end
  return nil
end

--------------------------------------------------------------------------------
-- TomTom
--------------------------------------------------------------------------------
local currentUid, currentKey, lastCheck = nil, nil, 0

local function clearWaypoint()
  if currentUid and TomTom and TomTom.RemoveWaypoint then
    pcall(TomTom.RemoveWaypoint, TomTom, currentUid)
  end
  currentUid, currentKey = nil, nil
end
gdf.ClearWaypoint = clearWaypoint

function gdf.UpdateWaypoint(force)
  gdf.target = nil
  local g = gdf.CurrentGuide()
  if not g or gdfXpChar.arrowOff then clearWaypoint() return end
  local steps = gdf.GetSteps(g)
  local idx = gdfXpChar.step
  local step = steps[idx]
  if not step then clearWaypoint() return end

  local p = gdf.StepTarget(step, idx)
  gdf.target = p
  if not p then clearWaypoint() return end

  local key = string.format("%d:%.3f:%.3f", p.map, p.x, p.y)
  if key == currentKey and not force then return end
  if key == currentKey and currentUid then return end
  clearWaypoint()
  if TomTom and TomTom.AddWaypoint then
    local title = "gdfXp : " .. (gdf.StepTitle and gdf.StepTitle(step, idx) or "étape " .. idx)
    local ok, uid = pcall(TomTom.AddWaypoint, TomTom, p.map, p.x, p.y, {
      title = title, from = "gdfXp", persistent = false, minimap = true, world = true,
      crazy = true, silent = true, cleardistance = 0,
    })
    if ok then currentUid = uid end
  end
  currentKey = key
end

-- Verification periodique (distance pour les etapes "aller a")
local ticker = CreateFrame("Frame")
ticker:SetScript("OnUpdate", function(_, elapsed)
  lastCheck = lastCheck + elapsed
  if lastCheck < 1 then return end
  lastCheck = 0
  if not gdfXpChar or not gdfXpChar.guide then return end
  local g = gdf.CurrentGuide()
  if not g then return end
  local step = gdf.GetSteps(g)[gdfXpChar.step]
  if step and (not step.e or #gdf.ActiveElements(step) == 0) and step.go then
    if gdf.StepDone(step, gdfXpChar.step) then gdf.Refresh() end
  elseif gdf.UpdateDistanceText then
    gdf.UpdateDistanceText()
  end
end)
