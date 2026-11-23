"""Genere Guides/40_Donjons.lua depuis les donnees de ForeverDungeonJournal.

Usage : python dump_fdj.py <dossier ForeverDungeonJournal>   (-> fdj.json, necessite lupa)
        python gen_dungeons.py fdj.json [db.json] ../Guides/40_Donjons.lua
db.json (QuestieDB decode par dump_db.py) est facultatif : il sert a savoir si une
quete est connue de QuestieDB (sinon on ajoute la position du donneur en secours).
"""
import json, re, sys

fdj = json.load(open(sys.argv[1], encoding='utf-8'))
qdb = {}
if len(sys.argv) > 3:
    qdb = json.load(open(sys.argv[2], encoding='utf-8')).get('Quest', {})
OUT = sys.argv[-1]
DB, CHAINS, SMAPS = fdj['DB'], fdj['QUEST_PREREQ_CHAINS'], fdj['QUEST_START_MAPS']
FRC = (fdj.get('ContentLocales') or {}).get('frFR') or {}
FRQ = FRC.get('quests') or {}
REPL = sorted((r for r in FRC.get('replacements') or [] if isinstance(r, list) and len(r) == 2),
              key=lambda r: -len(r[0]))

FR = {
    "Hall of Thanes": "Salle des thanes", "Ragefire Chasm": "Gouffre de Ragefeu",
    "Ruins of Lordaeron": "Ruines de Lordaeron", "The Deadmines": "Les Mortemines",
    "Wailing Caverns": "Cavernes des lamentations", "Shadowfang Keep": "Donjon d'Ombrecroc",
    "Blackfathom Deeps": "Profondeurs de Brassenoire", "Excavation Site: Wetlands": "Site de fouilles (Paluns)",
    "The Stockade": "La Prison", "City of Dalaran": "Cité de Dalaran", "Gnomeregan": "Gnomeregan",
    "Razorfen Kraul": "Kraal de Tranchebauge", "Scarlet Monastery: Graveyard": "Monastère écarlate : Cimetière",
    "Scarlet Monastery: Library": "Monastère écarlate : Bibliothèque", "The Drowned City": "La Cité engloutie",
    "Scarlet Monastery: Armory": "Monastère écarlate : Armurerie", "Scarlet Monastery: Cathedral": "Monastère écarlate : Cathédrale",
    "Razorfen Downs": "Souilles de Tranchebauge", "Uldaman": "Uldaman", "Krol'dok Stronghold": "Bastion de Krol'dok",
    "Zul'Farrak": "Zul'Farrak", "Maraudon": "Maraudon", "Alcaz Prison": "Prison d'Alcaz",
    "Sunken Temple": "Temple englouti", "Blackrock Depths": "Profondeurs de Rochenoire",
    "Lower Blackrock Spire": "Bas du pic Rochenoire", "Upper Blackrock Spire": "Haut du pic Rochenoire",
    "Dire Maul: East": "Hache-Tripes : Est", "Dire Maul: West": "Hache-Tripes : Ouest",
    "Dire Maul: North": "Hache-Tripes : Nord", "Blackmaw Hold": "Fort de Noiregueule",
    "Stratholme: Living": "Stratholme : vivants", "Stratholme: Undead": "Stratholme : morts-vivants",
    "Scholomance": "Scholomance", "Shaper's Terrace": "Terrasse du Façonneur",
}
# lieux frequents (indications de position) ; les plus longs d'abord
PLACES = [
    ("Stormwind City", "Hurlevent"), ("Stormwind Keep", "Donjon de Hurlevent"), ("Stormwind", "Hurlevent"),
    ("Gates of Ironforge", "Portes de Forgefer"), ("Ironforge", "Forgefer"), ("Westfall", "Marche de l'Ouest"),
    ("Sentinel Hill", "Colline des sentinelles"), ("Redridge Mountains", "Les Carmines"), ("Lakeshire", "Comté-du-Lac"),
    ("Duskwood", "Bois de la Pénombre"), ("Darkshire", "Sombre-Comté"), ("Wetlands", "Les Paluns"),
    ("Menethil Harbor", "Port de Menethil"), ("Darkshore", "Sombrivage"), ("Ashenvale", "Orneval"),
    ("Northern Barrens", "Tarides du Nord"), ("The Barrens", "Les Tarides"), ("Ratchet", "Cabestan"),
    ("Silverpine Forest", "Forêt des Pins-Argentés"), ("Pyrewood Village", "Bois-du-Bûcher"),
    ("Hillsbrad Foothills", "Contreforts de Hautebrande"), ("Southshore", "Austrivage"),
    ("Alterac Mountains", "Montagnes d'Alterac"), ("Badlands", "Terres ingrates"),
    ("Steamwheedle Port", "Port Gentepression"), ("Thousand Needles", "Mille pointes"),
    ("Shimmering Flats", "Les Salines"), ("Dustwallow Marsh", "Marécage d'Âprefange"),
    ("Desolace", "Désolace"), ("Nijel's Point", "Pic de Nijel"), ("Feathermoon Stronghold", "Bastion de Plumelune"),
    ("Feralas", "Féralas"), ("Stranglethorn Vale", "Vallée de Strangleronce"), ("Booty Bay", "Baie-du-Butin"),
    ("Swamp of Sorrows", "Marais des Chagrins"), ("The Hinterlands", "Les Hinterlands"),
    ("Blasted Lands", "Terres foudroyées"), ("Burning Steppes", "Steppes ardentes"), ("Morgan's Vigil", "Veille de Morgan"),
    ("Blackrock Mountain", "Mont Rochenoire"), ("Searing Gorge", "Gorge des Vents brûlants"),
    ("Winterspring", "Berceau-de-l'Hiver"), ("Everlook", "Long-Guet"), ("Un'Goro Crater", "Cratère d'Un'Goro"),
    ("Felwood", "Gangrebois"), ("Moonglade", "Reflet-de-Lune"),
    ("Western Plaguelands", "Maleterres de l'Ouest"), ("Eastern Plaguelands", "Maleterres de l'Est"),
    ("Light's Hope Chapel", "Chapelle de l'Espoir de Lumière"), ("Chillwind Camp", "Camp Vent-Froid"),
    ("Cathedral of Light", "Cathédrale de la Lumière"), ("Cathedral Square", "place de la Cathédrale"),
    ("the Dwarven District", "le quartier des Nains"), ("Dwarven District", "quartier des Nains"),
    ("Old Town", "Vieille ville"), ("Hall of Explorers", "Hall des explorateurs"),
    ("Tinker Town", "Brikabrok"), ("Mystic Ward", "quartier Mystique"), ("Craftsmen's Terrace", "terrasse des Artisans"),
    ("Moonbrook", "Ruisselune"), ("Zoram Strand", "Grève de Zoram"), ("Lushwater Oasis", "oasis des Eaux-Vives"),
    ("inside the dungeon", "dans le donjon"), ("near the dungeon entrance", "près de l'entrée du donjon"),
    ("outside the dungeon", "devant le donjon"), ("outside the instance", "hors de l'instance"),
    ("Dungeon entrance", "Entrée du donjon"), ("Cave entrance", "Entrée de la grotte"),
    ("Mage trainers", "Maîtres des mages"), ("Warrior trainers", "Maîtres des guerriers"),
    ("Paladin trainers", "Maîtres des paladins"), ("Priest trainers", "Maîtres des prêtres"),
    ("Rogue trainers", "Maîtres des voleurs"), ("Hunter trainers", "Maîtres des chasseurs"),
    ("Druid trainers", "Maîtres des druides"), ("Warlock trainers", "Maîtres des démonistes"),
    ("Shaman trainers", "Maîtres des chamans"), ("Item start: ", "Objet : "), ("Dropped by", "Lâché par"),
    ("Drops from", "Lâché par"), ("drops from", "lâché par"), ("Looted from", "Ramassé sur"),
    (" tower", " (tour)"), ("in the hills behind", "dans les collines derrière"), ("City Hall", "Hôtel de ville"),
    ("at the Deadmines exit", "à la sortie des Mortemines"), ("inside ", "dans "), ("(probably)", "(probablement)"),
    ("not known yet", "inconnu pour l'instant"), ("Not known yet", "Inconnu pour l'instant"),
]
CLASS = {"WARRIOR": "Warrior", "PALADIN": "Paladin", "HUNTER": "Hunter", "ROGUE": "Rogue", "PRIEST": "Priest",
         "SHAMAN": "Shaman", "MAGE": "Mage", "WARLOCK": "Warlock", "DRUID": "Druid"}


def fr(s):
    s = (s or '').replace('\u2014', '-').replace('\u2013', '-').replace('\u2019', "'")
    for en, f in PLACES:
        s = s.replace(en, f)
    return s


def lua(s):
    return '"' + str(s).replace('\\', '\\\\').replace('"', '\\"').replace('\n', ' ') + '"'


def coord(m):
    return "{%d,%.1f,%.1f}" % (m['mapID'], m['x'] * 100, m['y'] * 100)


def valid_id(i):
    return isinstance(i, int) and 0 < i < 1000000


def inside(text, dungeon):
    t = (text or '').lower()
    if 'outside' in t or 'entrance' in t or 'near the dungeon' in t:
        return False
    if 'inside' in t:
        return True
    base = dungeon.split(':')[0].lower().replace('the ', '')
    return base in t


def item_start(q):
    p = (q.get('pickup') or '').lower()
    return bool(q.get('startItem')) or p.startswith(('item start', 'drop', 'from ')) or '(book' in p or 'drops from' in p


def classcond(q):
    c = q.get('classOnly')
    if not c:
        return None
    cs = c if isinstance(c, list) else [c]
    toks = [CLASS[x.upper()] for x in cs if isinstance(x, str) and x.upper() in CLASS]
    return '/'.join(toks) or None


def fields(q, *extra):
    out = []
    cond = classcond(q)
    if cond:
        out.append('cond=' + lua(cond))
    out.extend(e for e in extra if e)
    return out


def step(parts):
    return '    {' + ', '.join(parts) + '},'


def qt(q, key):
    """champ de quete traduit (traduction de l'addon, sinon lieux traduits)"""
    f = FRQ.get(str(q['id'])) or {}
    if f.get(key):
        return fr(f[key])
    return fr(q.get(key))


def chain(q):
    ch = CHAINS.get(str(q['id']))
    return [c for c in ch if isinstance(c, dict) and valid_id(c.get('id'))] if isinstance(ch, list) else []


lines = [
    '-- gdfXp - quetes de donjon (Alliance). FICHIER GENERE par tools/gen_dungeons.py,',
    "-- depuis les donnees de l'addon ForeverDungeonJournal (quetes, prerequis, entrees).",
    '-- Ne pas modifier a la main : relancer le generateur.',
    'local _, gdf = ...',
    '',
]
count = 0
for order, name in enumerate(fdj['ORDER']):
    x = DB.get(name)
    if not x:
        continue
    seen, qs = set(), []
    for q in x.get('quests') or []:
        i = q.get('id')
        if not valid_id(i) or i in seen or q.get('faction') == 'Horde' or q.get('repeatable') or q.get('profession'):
            continue
        seen.add(i)
        qs.append(q)
    if not qs:
        continue
    count += 1
    lvl = [int(v) for v in re.findall(r'\d+', str(x.get('level')))] or [1]
    ent = x.get('entrance')
    frname = FR.get(name, name)

    steps = []
    # 1. apercu des quetes du donjon (etat calcule en jeu)
    ov = []
    for q in qs:
        pn = chain(q)
        cc = classcond(q)
        ov.append('{%d,%s,%d,%d%s%s%s}' % (
            q['id'], lua(q['name']), q.get('level') or 0, q.get('requires') or 0,
            (',pre={' + ','.join('{%d,%s}' % (c['id'], lua(c.get('name') or '')) for c in pn) + '}') if pn else '',
            (',cond=' + lua(cc)) if cc else '',
            ',item=true' if item_start(q) else ''))
    steps.append('    {overview={' + ',\n      '.join(ov) + '},\n     t=' + lua(
        "Niveau %s - %s. Validez avec > pour commencer." % (x.get('level'), fr(x.get('location')))) + '},')

    out_acc, in_steps, item_acc, after = [], [], [], []
    for q in qs:
        i = q['id']
        req = q.get('requires') or 0
        pre = [c['id'] for c in chain(q)][-1:] if (qdb and str(i) not in qdb) else []
        lvlmin = 'lvlmin=%d' % (req - 1) if req > 1 else None
        prefld = ('pre={' + ','.join(map(str, pre)) + '}') if pre else None
        pick_in = q.get('startsInDungeon') or inside(q.get('pickup'), name)
        turn_in = inside(q.get('turnin'), name)
        tt = 't=' + lua('Rendre : ' + qt(q, 'turnin'))
        alt = None
        sm = q.get('startMap') or SMAPS.get(str(i))
        if isinstance(sm, dict) and sm.get('mapID') and (not qdb or str(i) not in qdb or not qdb[str(i)].get('2')):
            alt = 'alt=' + coord(sm)
        if item_start(q):
            si = q.get('startItem')
            it = ('items={{%d,">=",1}}' % si[0]) if isinstance(si, list) and si and isinstance(si[0], int) else None
            src = fr(si[3]) if isinstance(si, list) and len(si) > 3 and si[3] else qt(q, 'pickup')
            item_acc.append(step(fields(q, 'optional=true' if not it else None, it, 'e={{"accept",%d}}' % i,
                                        't=' + lua('Quête démarrée par un objet. ' + src))))
            if turn_in:
                item_acc.append(step(fields(q, 'optional=true', 'e={{"complete",%d}}' % i)))
                item_acc.append(step(fields(q, 'optional=true', 'e={{"turnin",%d}}' % i, tt)))
            else:
                after.append(step(fields(q, 'optional=true', 'e={{"turnin",%d}}' % i, tt)))
            continue
        acc = step(fields(q, 'optional=true', lvlmin, prefld, 'e={{"accept",%d}}' % i,
                          't=' + lua('Où : ' + qt(q, 'pickup')), alt))
        if pick_in:
            in_steps.append(acc)
        else:
            out_acc.append((re.sub(r'\(.*?\)', '', qt(q, 'pickup')).split(',')[-1].strip(), acc))
        f = FRQ.get(str(i)) or {}
        note = fr(f.get('note') or f.get('objective') or '')  # notes anglaises non reprises
        if len(note) > 200:
            note = note[:197].rsplit(' ', 1)[0] + '...'
        in_steps.append(step(fields(q, 'optional=true', 'e={{"complete",%d}}' % i, ('t=' + lua(note)) if note else None)))
        if turn_in:
            in_steps.append(step(fields(q, 'optional=true', 'e={{"turnin",%d}}' % i, tt)))
        else:
            after.append(step(fields(q, 'optional=true', 'e={{"turnin",%d}}' % i, tt)))

    # quetes a prendre dehors, regroupees par lieu (ville / zone)
    out_acc.sort(key=lambda p: p[0])
    steps += [a for _, a in out_acc]
    if ent:
        steps.append(step(['enter=true', 'go={' + coord(ent) + '}', 't=' + lua('Entrée du donjon : ' + fr(ent.get('detail')))]))
    steps += in_steps + item_acc
    steps.append(step(['exit=true', 't=' + lua('Fin du donjon : sortez, puis allez rendre les quêtes.')]))
    steps += after

    lines.append('gdf.RegisterGuide({')
    lines.append('  group = "Donjons", dungeon = true, order = %d, name = %s, en = %s,' % (order, lua(frname), lua(name)))
    lines.append('  level = %s, lvlLow = %d, lvlHigh = %d,' % (lua(x.get('level')), lvl[0], lvl[-1]))
    lines.append('  steps = {')
    lines += steps
    lines.append('  },')
    lines.append('})')
    lines.append('')

open(OUT, 'w', encoding='utf-8', newline='\n').write('\n'.join(lines))
print(count, 'donjons ->', OUT)
if qdb:
    miss = sorted({q['id'] for x in DB.values() for q in x.get('quests') or [] if valid_id(q.get('id')) and str(q['id']) not in qdb})
    print(len(miss), 'quetes absentes de QuestieDB :', miss)
