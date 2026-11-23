-- gdfXp - easter egg de la guilde « Les gardiens du fût »
-- A chaque niveau gagne (et avec /fact), une citation de la guilde s'affiche (centre de l'ecran + chat)
-- et un nain du jeu la salue de sa vraie voix (« Comment allez-vous ? », « Félicitations ! »...).
-- Les voix sont celles du client WoW lui-meme (jouees par leur numero de fichier, rien n'est copie) :
-- elles sont donc dans la langue du client.
--
-- Ajouter une citation : une ligne de plus dans la liste ci-dessous.
--   "Texte affiché"                     -> un nain du jeu au hasard
--   { "Texte affiché", nain = "salut" } -> un nain du jeu d'une categorie precise (voir NAINS)
--   { "Texte", son = id, fichier = id } -> un son du jeu precis (SoundKit, sinon FileDataID)
local _, gdf = ...

gdf.CITATIONS = {
  { "Belzedar est un grand homme", nain = "salut" },
  { "Gdf un jour Gdf toujours", nain = "bravo" },
  { "Le wipe n'est rien, la victoire est au bout du chemin", nain = "bravo" },
  { "Mrglllllll", son = 416, fichier = 556000 },  -- cri de murloc (SoundKit, sinon FileDataID)
}

-- voix de nains (hommes) du client, par numero de fichier (FileDataID)
local NAINS = {
  -- PNJ nains : « Comment allez-vous ? », « Bien le bonjour »... (standard, gardes, bourrus)
  salut = { 547893, 547899, 547905, 547907, 547901, 547895,
            547880, 547882, 547878, 547887, 547891, 547885,
            547874, 547863, 547865, 547873, 547870, 547875 },
  -- joueur nain : félicitations, acclamations, rire
  bravo = { 540065, 540058, 540039, 540042, 540063, 540024, 540070, 540076, 539883 },
}

local AMBRE = "|cffe6a23c"
local last

local function entree(c)
  if type(c) == "string" then return { c } end
  return c
end

-- synthese vocale du jeu (secours pour une citation sans fichier) : voix francaise feminine si possible
local function parler(texte)
  local vc = C_VoiceChat
  if not (vc and vc.SpeakText and vc.GetTtsVoices) then return end
  local voices = vc.GetTtsVoices() or {}
  local id
  for _, v in ipairs(voices) do
    local n = (v.name or ""):lower()
    if n:find("hortense") or n:find("julie") or n:find("fr") then id = v.voiceID break end
  end
  id = id or (voices[1] and voices[1].voiceID)
  if not id then return end
  -- la signature a change selon les versions du client
  local dest = Enum and Enum.VoiceTtsDestination and Enum.VoiceTtsDestination.LocalPlayback or 1
  if not pcall(vc.SpeakText, id, texte, dest, 0, 100) then
    pcall(vc.SpeakText, id, texte, 0, 100, false)
  end
end

local function nain(categorie)
  local liste = NAINS[categorie]
  if not liste then liste = math.random(2) == 1 and NAINS.salut or NAINS.bravo end
  return liste[math.random(#liste)]
end

local function jouer(c)
  if c.son and PlaySound then
    local ok, willPlay = pcall(PlaySound, c.son, "Master")
    if ok and willPlay then return end
  end
  if c.fichier and PlaySoundFile then
    local ok, willPlay = pcall(PlaySoundFile, c.fichier, "Master")
    if ok and willPlay then return end
  end
  if c.son or c.fichier then return end
  if PlaySoundFile then
    -- trois essais : si un fichier manque dans ce client, on en prend un autre
    for _ = 1, 3 do
      local ok, willPlay = pcall(PlaySoundFile, nain(c.nain), "Master")
      if ok and willPlay then return end
    end
  end
  parler(c[1])
end

-- niveau : affiche "Niveau N !" ; filtre : texte a chercher dans les citations (ex. /fact mrgl)
function gdf.Citation(niveau, filtre)
  local liste = gdf.CITATIONS
  if #liste == 0 then return end
  local i
  if filtre and filtre ~= "" then
    for k, c in ipairs(liste) do
      if entree(c)[1]:lower():find(filtre:lower(), 1, true) then i = k break end
    end
  end
  if not i then
    i = math.random(#liste)
    if #liste > 1 and i == last then i = i % #liste + 1 end  -- jamais deux fois la meme d'affilee
  end
  last = i
  local c = entree(liste[i])
  local titre = niveau and ("Niveau " .. niveau .. " !") or "Les gardiens du fût"
  -- le chat d'abord : il s'affiche meme si la suite echoue
  local chat = DEFAULT_CHAT_FRAME
  local ligne = AMBRE .. "[Les gardiens du fût]|r « " .. c[1] .. " »"
  if chat and chat.AddMessage then chat:AddMessage(ligne) else print(ligne) end
  local ok, err = pcall(function()
    if RaidNotice_AddMessage and RaidWarningFrame and ChatTypeInfo and ChatTypeInfo.RAID_WARNING then
      RaidNotice_AddMessage(RaidWarningFrame, AMBRE .. titre .. "|r  « " .. c[1] .. " »", ChatTypeInfo.RAID_WARNING)
    elseif UIErrorsFrame and UIErrorsFrame.AddMessage then
      UIErrorsFrame:AddMessage(AMBRE .. titre .. "|r  « " .. c[1] .. " »")
    end
  end)
  if not ok then print("|cffff5555gdfXp (affichage) :|r " .. tostring(err)) end
  ok, err = pcall(jouer, c)
  if not ok then print("|cffff5555gdfXp (son) :|r " .. tostring(err)) end
end

local function commande(msg)
  local ok, err = pcall(gdf.Citation, nil, msg)
  if not ok then print("|cffff5555gdfXp /fact :|r " .. tostring(err)) end
end

-- /fact (ou /fact mot : la citation qui contient ce mot) ; /fut en secours
SLASH_GDFFACT1 = "/fact"
SLASH_GDFFACT2 = "/fut"
SlashCmdList.GDFFACT = commande

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LEVEL_UP")
f:SetScript("OnEvent", function(_, _, niveau)
  -- petit delai : laisse passer l'animation et le son de niveau du jeu
  C_Timer.After(1.5, function() gdf.Citation(niveau) end)
end)
