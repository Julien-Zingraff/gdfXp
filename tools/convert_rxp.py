"""Convertit les guides gratuits RestedXP Forever (CC BY-NC-SA 4.0) au format gdfXp.

Usage: python -I convert_rxp.py <fichier_guide_rxp.lua> <sortie.lua> <groupe>
On garde ce qui est utile a l'Alliance (toutes classes) ; les conditions de race
et de classe sont conservees et evaluees en jeu. Seules les conditions d'en-tete de
guide (guide reserve a une classe, choix du guide suivant) sont tranchees ici, pour
une classe "sans guide dedie" : "Hunter" -> faux, "!Hunter" -> vrai.
"""
import re, sys

SRC, OUT, GROUP = sys.argv[1], sys.argv[2], sys.argv[3]

CLASSES = {'Warrior', 'Paladin', 'Hunter', 'Rogue', 'Priest', 'Shaman', 'Mage', 'Warlock', 'Druid',
           'DeathKnight', 'Monk'}
RACES = {'Human', 'Dwarf', 'Gnome', 'NightElf', 'Skyborne', 'Draenei'}
ZONES = {'Stormwind City': 1453, 'Dun Morogh': 1426, 'Darkshore': 1439, 'Redridge Mountains': 1433,
         'Ironforge': 1455, 'Elwynn Forest': 1429, 'Darnassus': 1457, 'Ashenvale': 1440, 'Westfall': 1436,
         'Loch Modan': 1432, 'Teldrassil': 1438, 'Wetlands': 1437, 'Duskwood': 1431}
TRUE_TOKENS = {'Alliance', 'era', 'Era'}
HEADER = False  # True pendant la lecture de l'en-tete d'un guide


# --- Metiers -----------------------------------------------------------------
PROFS = {'cooking': 'Cuisine', 'firstaid': 'Secourisme', 'fishing': 'Pêche', 'herbalism': 'Herboristerie',
         'mining': 'Minage', 'skinning': 'Dépeçage', 'alchemy': 'Alchimie', 'blacksmithing': 'Forge',
         'leatherworking': 'Travail du cuir', 'tailoring': 'Couture', 'enchanting': 'Enchantement',
         'engineering': 'Ingénierie'}
PROF_EN = {'Cooking': 'Cuisine', 'Cook': 'Cuisine', 'First Aid': 'Secourisme', 'Fishing': 'Pêche',
           'Herbalism': 'Herboristerie', 'Mining': 'Minage', 'Skinning': 'Dépeçage', 'Enchanting': 'Enchantement',
           'Engineering': 'Ingénierie', 'Alchemy': 'Alchimie'}
# objets / sorts cites dans les textes (le nom est localise en jeu)
ITEMS = {'Roasted Boar Meat': 2681, 'Charred Wolf Meat': 2679, 'Herb Baked Egg': 6888, 'Small Brown Pouch': 4496,
         'Mild Spices': 2678, 'Simple Wood': 4470, 'Flint and Tinder': 4471, 'Small Egg': 6889,
         'Chunk of Boar Meat': 769, 'Stringy Wolf Meat': 2672, 'Strider Meat': 5469, 'Darkshore Grouper': 12238,
         'Boar Intestines': 3172, 'Bear Meat': 3173, 'Spider Ichor': 3174, 'Earthroot': 2449}
SPELLS = {'Basic Campfire': 818, 'Basic Campfires': 818, 'Find Herbs': 2383}
ZFR = {'Duskwood': 'au Bois de la Pénombre', 'Darkshire': 'à Darkshire', 'Auberdine': 'à Auberdine'}
UNTRANSLATED = set()


def norm_name(n):
    return ' '.join(w[:-1] if len(w) > 3 and w.endswith('s') else w for w in n.lower().split())


def clean_text(t):
    t = re.sub(r'\|c(?:RXP_[A-Z]+_|[0-9a-fA-F]{8})', '', t)
    t = re.sub(r'\|T[^|]*\|t', '', t)
    t = t.replace('|r', '')
    t = re.sub(r'::\d+', '', t)
    return re.sub(r'\s+', ' ', t).strip()


RULES = [
    (r"^(?:Talk to|Accept|Turn in|Click here|Lady Vespia|Ruuzel patrols)\b.*", None),
    (r"^\[Cook\] the following items:?$", "Cuisinez :"),
    (r"^\[Cook\] the (\[[^\]]+\])(?: and (\[[^\]]+\]))? into (\[[^\]]+\])$",
     lambda m: f"Cuisinez {m[1]}{' et ' + m[2] if m[2] else ''} -> {m[3]}"),
    (r"^Kill (.+?)\. Loot (?:them|it|him|her) for (?:their|its|his|her|the) (.+?)$",
     lambda m: f"Tuez {m[1].replace(' and ', ' et ')} ; ramassez : {m[2]}"),
    (r"^This will be used to level your \[Cooking\](?: to (\d+))? later$",
     lambda m: "Servira à monter la Cuisine" + (f" jusqu'à {m[1]}" if m[1] else "")),
    (r"^You need (\d+) \[Cooking\] for a quest in (\w+) later\.?$",
     lambda m: f"Il faudra Cuisine {m[1]} pour une quête {ZFR.get(m[2], 'à ' + m[2])}"),
    (r"^There is a quest in Duskwood later requiring.*$",
     "Une quête au Bois de la Pénombre demandera Cuisine 50 ; vous pouvez aussi cuisiner sur le bateau"),
    (r"^Don't go out of your way to farm this now\. Simply kill.*$",
     "Ne farmez pas : ramassez seulement sur ceux que vous tuez en chemin"),
    (r"^Don't go out of your way to farm this now\..*$", "Ne farmez pas : gardez simplement ce que vous ramassez"),
    (r"^If you (?:don't want to or can't do this|give up and can't find enough|would rather purchase .*), skip this step$",
     "Facultatif : bouton > pour passer"),
    (r"^Skip this step once you've made all .*$", "Bouton > quand tout est cuisiné"),
    (r"^Create a \[Basic Campfire\].*$", "Allumez un [Basic Campfire]"),
    (r"^While waiting for the Boat on the dock:?$", "En attendant le bateau, sur le quai :"),
    (r"^On the Tram when it arrives:?$", "Dans le tram :"),
    (r"^On the Boat if it just arrived or on the dock if the boat just left:?$", "Sur le bateau (ou sur le quai) :"),
    (r"^Buy (?:a |an )?(\[[^\]]+\]) and (?:a |an )?(\[[^\]]+\]) from (?:him|her)$", lambda m: f"Achetez {m[1]} et {m[2]}"),
    (r"^Buy (\[[^\]]+\]) and/or (\[[^\]]+\]) to level your \[Cooking\] with later$",
     lambda m: f"Achetez à l'HV {m[1]} et/ou {m[2]} pour monter la Cuisine"),
    (r"^Buy the following (?:items|materials).*$", "Achetez :"),
    (r"^Buy 5 \[Mild Spices\] from her, use .*$",
     "Achetez 5 [Mild Spices] puis cuisinez des [Herb Baked Egg] jusqu'à épuisement des [Small Eggs]"),
    (r"^Buy \[Mild Spices\] from him until .*$", "Achetez autant de [Mild Spices] que vous avez de [Small Eggs]"),
    (r"^Buy a \[Small Brown Pouch\] too.*$", "Achetez aussi un [Small Brown Pouch] si besoin"),
    (r"^(\[[^\]]+\])$", lambda m: f"- {m[1]}"),
    (r"^This is (?:used to make|for leveling up).*$",
     "Pour monter la Cuisine au feu de camp en attendant les bateaux, sans perdre de temps"),
    (r"^Level your \[First Aid\] while waiting for the boat.*$", "Montez le Secourisme en attendant le bateau si besoin"),
    (r"^Take the boat to Darkshore$", "Prenez le bateau pour Sombrivage"),
    (r"^Travel toward the Campfire on the ground$", "Allez au feu de camp au sol"),
    (r"^Start \[Cooking\] \[Herb Baked Eggs\].*$", "Cuisinez des [Herb Baked Egg] jusqu'à Cuisine 10 au moins"),
    (r"^Continue leveling your \[Cooking\] until you run out of \[Small Eggs\]$", "Continuez jusqu'à épuisement des [Small Eggs]"),
    (r"^Level up your \[Cooking\] using the (\[[^\]]+\]) you farmed earlier.*$",
     lambda m: f"Montez la Cuisine à 50 avec les {m[1]} ramassés"),
    (r"^If you need more (\[[^\]]+\]) travel to the west near (.+?) and kill more (.+)$",
     lambda m: f"S'il en manque : tuez des {m[3]} à l'ouest, près de {m[2]}"),
    (r"^Open the Plant Bundles in the ground\. Loot them for (.+)$", lambda m: f"Ouvrez les ballots de plantes au sol : {m[1]}"),
    (r"^They look like small brown sacks.*$", "Petits sacs bruns à moitié enterrés, difficiles à voir"),
    (r"^Make sure you have \[Find Herbs\] enabled.*$", "Activez [Find Herbs] pour les voir sur la minicarte"),
    (r"^If you have any \[Bombs\].*$", "Bombes / grenades d'Ingénierie : utiles pour séparer Ruuzel de ses gardes"),
    (r"^Level your \[First Aid\] to (\d+)$", lambda m: f"Montez le Secourisme à {m[1]}"),
    (r"^Level your \[Herbalism\] to (\d+).*$", lambda m: f"Montez l'Herboristerie à {m[1]}"),
]


def tokenize(t):
    def sub(m):
        n = m.group(1).strip().lstrip('_')
        for name, iid in ITEMS.items():
            if norm_name(name) == norm_name(n):
                return '{i:%d:%s}' % (iid, n)
        for name, sid in SPELLS.items():
            if name == n:
                return '{s:%d:%s}' % (sid, n)
        return PROF_EN.get(n, n)
    return re.sub(r'\[([^\]]+)\]', sub, t)


def translate(raw):
    t = clean_text(raw)
    if not t:
        return None
    for pat, repl in RULES:
        m = re.match(pat, t)
        if m:
            if repl is None:
                return None
            return tokenize(repl(m) if callable(repl) else repl)
    UNTRANSLATED.add(t)
    return None


def ev_token(tok):
    neg = tok.startswith('!')
    t = tok.lstrip('!')
    if t in RACES:
        return None
    if t in CLASSES:
        return neg if HEADER else None
    v = t in TRUE_TOKENS
    return (not v) if neg else v


def ev_cond(cond):
    """3 valeurs: True / False / None (depend de la race)."""
    cond = cond.strip()
    if not cond:
        return True
    any_none = False
    for group in cond.split('/'):
        res = True
        for tok in group.split():
            v = ev_token(tok)
            if v is False:
                res = False
                break
            if v is None:
                res = None
        if res is True:
            return True
        if res is None:
            any_none = True
    return None if any_none else False


def lua_str(s):
    return '"' + s.replace('\\', '\\\\').replace('"', '\\"').replace('\n', '\\n') + '"'


def has_class(c):
    return c is not None and any(t.lstrip('!') in CLASSES for t in re.split(r'[\s/]+', c))


def split_cond(line):
    cond = None
    if '<<' in line:
        line, cond = line.split('<<', 1)
        cond = cond.split('--')[0].strip()
    return line, cond


SRC_TXT = open(SRC, encoding='utf-8').read()
guides_txt = re.findall(r'RegisterGuide\(\[\[(.*?)\]\]\)', SRC_TXT, re.S)
# labels vises par un #completewith (fin des rappels de fond)
NEEDED_LABELS = set(re.findall(r'#completewith\s+(\S+)', SRC_TXT)) - {'next'}
out = ['-- Adapte des guides gratuits RestedXP (https://www.restedxp.com) - licence CC BY-NC-SA 4.0',
       '-- Conversion automatique pour gdfXp (usage personnel, non commercial).',
       'local _, gdf = ...', '']
count = 0
for g in guides_txt:
    lines = g.split('\n')
    header, steps, cur = {}, [], None
    gcond_ok = True
    HEADER = True
    for raw in lines:
        line = raw.strip()
        if not line or line.startswith('--'):
            continue
        if line.startswith('step'):
            HEADER = False
            _, c = split_cond(line)
            cur = {'cond': c, 'flags': set(), 'gotos': [], 'el': [], 'req': [], 'target': None,
                   'drop': False, 'classstep': has_class(c),
                   'prof': set(), 'want': set(), 'skill': [], 'items': [], 'texts': [], 'label': None,
                   'completewith': None}
            if c is not None:
                v = ev_cond(c)
                if v is False:
                    cur['drop'] = True
                elif v is True:
                    cur['cond'] = None
            steps.append(cur)
            continue
        if cur is None:  # en-tete du guide
            body, c = split_cond(line)
            if not body.strip() and c is not None:
                if ev_cond(c) is False:
                    gcond_ok = False
                continue
            if c is not None and ev_cond(c) is False:
                continue
            if body.startswith('#'):
                k, _, v = body[1:].partition(' ')
                v = v.strip()
                if k == 'defaultfor':
                    header[k] = (v + (' ' + c if c else '')).strip() if not c else c
                    header[k] = v
                elif k in ('name', 'next', 'displayname'):
                    header.setdefault(k, v)
            elif body.strip() in ('Horde',) or line.startswith('<< Horde'):
                gcond_ok = False
            continue
        body, c = split_cond(line)
        body = body.split(' --')[0].rstrip()
        if line.startswith('#'):
            k, _, v = body[1:].partition(' ')
            v = v.strip()
            if k in ('hardcore', 'ah', 'hidewindow'):
                cur['drop'] = True
            elif k == 'sticky':
                # etape "de fond" RXP : on ne la garde que si elle porte un objectif de quete
                cur['flags'].add('sticky')
            elif k == 'season':
                if '0' not in [s.strip() for s in v.split(',')]:
                    cur['drop'] = True
            elif k == 'xprate':
                if v.startswith('>'):
                    cur['drop'] = True
            elif k == 'include':
                cur['include'] = v
            elif k in ('label', 'completewith'):
                if (c is None or ev_cond(c) is not False) and not cur[k]:
                    cur[k] = v.split()[0] if v else None
                if k == 'completewith':
                    cur['flags'].add(k)
                continue
            elif k == 'optional':
                cur['flags'].add(k)
            continue
        if line.startswith('>>') or line.startswith('+'):
            if c is None or ev_cond(c) is not False:
                cur['texts'].append(body.lstrip('>+'))
            continue
        if not line.startswith('.'):
            continue
        cv = None
        if c is not None:
            cv = ev_cond(c)
            if cv is False:
                continue
        text = None
        if '>>' in body:
            body, text = body.split('>>', 1)
            if not body.strip().startswith(('.accept', '.turnin', '.goto', '.target')):
                cur['texts'].append(text)
        parts = body.strip().split(None, 1)
        name = parts[0][1:]
        arg = parts[1].strip() if len(parts) > 1 else ''
        el_cond = c if cv is None else None
        if name == 'goto':
            m = re.match(r'([^,]+),\s*(-?\d+(?:\.\d+)?),\s*(-?\d+(?:\.\d+)?)(?:,\s*(\d+(?:\.\d+)?))?(?:,\s*(\d+))?', arg)
            if m:
                zone = m[1].strip()
                world = '/' in zone
                zid = zone.split('/')[0]
                if not zid.isdigit():
                    continue
                cur['gotos'].append((int(zid), float(m[2]), float(m[3]), world,
                                     float(m[4]) if m[4] else None, m[5] == '0', el_cond))
        elif name in ('accept', 'turnin'):
            q = re.match(r'(\d+)', arg)
            if q:
                cur['el'].append((name, int(q[1]), None, el_cond))
        elif name == 'complete':
            q = re.match(r'(\d+),(\d+)', arg)
            if q:
                cur['el'].append(('complete', int(q[1]), int(q[2]), el_cond))
        elif name == 'xp':
            m = re.match(r'([<>])\s*(\d+)', arg)
            if m:
                cur['req'].append(('lvlmax' if m[1] == '<' else 'lvlmin', int(m[2])))
            else:
                m = re.match(r'(\d+)', arg)
                if m:
                    cur['el'].append(('xp', int(m[1]), None, el_cond))
        elif name == 'train':
            m = re.match(r'(\d+)', arg)
            # seulement les entrainements de classe explicites (condition evaluee en jeu)
            if m and (has_class(c) or (c is None and cur['classstep'])):
                cur['el'].append(('train', int(m[1]), None, el_cond))
        elif name in ('fly', 'fp', 'home', 'hs'):
            cur['el'].append((name, arg.strip() or None, None, el_cond))
        elif name == 'skill':
            # RXP : "metier,N,1" = etape affichee si niveau < N ; "metier,<N,1" = si niveau >= N ;
            # "metier,N" = objectif : monter le metier a N
            sk = [x.strip() for x in arg.split(',')]
            lv = re.match(r'(<?)(\d+)', sk[1]) if len(sk) > 1 else None
            if sk[0] not in PROFS or not lv:
                cur['drop'] = True  # crochetage, monte...
            else:
                cur['prof'].add(sk[0])
                if len(sk) > 2 and sk[2] == '1':
                    cur['skill'].append((sk[0], '>=' if lv[1] else '<', int(lv[2])))
                else:
                    cur['el'].append(('skill', sk[0], int(lv[2]), el_cond))
        elif name == 'itemcount':
            m = re.match(r'(\d+),\s*(<?)\s*(\d+)', arg)
            if m:
                cur['items'].append((int(m[1]), '<' if m[2] else '>=', int(m[3])))
        elif name == 'use':
            m = re.match(r'(\d+)', arg)
            if m and 'use' not in cur:
                cur['use'] = int(m[1])
        elif name == 'collect':
            m = re.match(r'(\d+),(\d+)', arg)
            for pk in PROFS:
                if re.search(r',\s*' + pk + r'\b', arg):
                    cur['prof'].add(pk)
                    cur['want'].add(pk)
            if m:
                cur['el'].append(('collect', int(m[1]), int(m[2]), el_cond))
        elif name == 'vendor':
            cur['el'].append(('vendor', None, None, el_cond))
        elif name in ('isOnQuest', 'isQuestComplete', 'isQuestTurnedIn', 'isQuestAvailable',
                      'isNotOnQuest', 'isQuestNotComplete'):
            ids = [int(x) for x in re.findall(r'\d+', arg)]
            if ids:
                # meme condition repetee : on garde la derniere (evite une cle Lua en double)
                cur['req'] = [r for r in cur['req'] if r[0] != name]
                cur['req'].append((name, ids))
        elif name == 'target':
            if not cur['target']:
                cur['target'] = arg.lstrip('+').split('::')[0].strip()
        elif name == 'zone':
            zid = ZONES.get(arg.strip())
            if zid:
                cur['el'].append(('zone', zid, None, el_cond))

    if not gcond_ok or 'name' not in header:
        continue

    out.append('gdf.RegisterGuide({')
    out.append(f'  group = {lua_str(GROUP)},')
    out.append(f'  name = {lua_str(header["name"])},')
    if 'next' in header:
        nxt = header['next'].split(';')[0].split('\\')[-1].strip()
        out.append(f'  next = {lua_str(nxt)},')
    if 'defaultfor' in header:
        out.append(f'  defaultfor = {lua_str(header["defaultfor"])},')
    else:
        out.append('  hidden = true,')
    out.append('  steps = {')
    pending_label = None
    for s in steps:
        lab = s['label'] if s['label'] in NEEDED_LABELS else None
        if lab and not pending_label:
            pending_label = lab  # rattache a la prochaine etape gardee si celle-ci saute
        prof = bool(s['prof'])
        texts = [x for x in (translate(t) for t in s['texts']) if x] if prof else []
        bg = False
        if s['drop']:
            continue
        quest_els = [e for e in s['el'] if e[0] in ('accept', 'turnin')]
        if 'completewith' in s['flags'] and not quest_els:
            if not prof:
                continue
            bg = True  # etape metier "de fond" -> rappel
        has_complete = any(e[0] == 'complete' for e in s['el'])
        if 'sticky' in s['flags'] and not has_complete:
            continue
        els = [e for e in s['el'] if not (e[0] == 'collect' and has_complete)]
        # meme element repete avec des conditions differentes (recompense selon la classe) -> un seul, conditions en OU
        merged = {}
        for n, a, b, ec in els:
            k = (n, a, b)
            if k not in merged:
                merged[k] = [] if ec else None
            if merged[k] is not None:
                if ec:
                    merged[k].append(ec)
                else:
                    merged[k] = None
        els = [(n, a, b, '/'.join(merged[(n, a, b)]) if merged[(n, a, b)] else None) for n, a, b in merged]
        if s.get('include'):
            out.append('    {include=' + lua_str(s['include']) + (f', cond={lua_str(s["cond"])}' if s['cond'] else '') + '},')
            continue
        if not els and not s['gotos'] and not texts:
            continue
        if bg and not els and not texts:
            continue
        # ne garder que les points de destination (pas les points de passage a rayon 0)
        gotos = [g for g in s['gotos'] if not g[5]] or s['gotos'][-1:]
        if prof and not els and not bg:
            els = [('text', None, None, None)]  # etape a valider avec le bouton >
        f = []
        if pending_label:
            f.append(f'label={lua_str(pending_label)}')
            pending_label = None
        if prof:
            if s['want']:
                f.append('want={' + ','.join(lua_str(k) for k in sorted(s['want'])) + '}')
            if s['skill']:
                f.append('skill={' + ','.join('{%s,%s,%d}' % (lua_str(k), lua_str(op), n) for k, op, n in s['skill']) + '}')
            if s['items']:
                f.append('items={' + ','.join('{%d,%s,%d}' % (i, lua_str(op), n) for i, op, n in s['items']) + '}')
            if bg:
                f.append('bg=true')
                f.append(f'upto={lua_str(s["completewith"] or "next")}')
            if texts:
                head = ' / '.join(PROFS[k] for k in sorted(s['prof']))
                f.append('t=' + lua_str(head + ' : ' + '\n'.join(texts)))
        if s['cond']:
            f.append(f'cond={lua_str(s["cond"])}')
        if 'optional' in s['flags']:
            f.append('optional=true')
        if s['target']:
            f.append(f'target={lua_str(s["target"])}')
        for r in s['req']:
            if r[0] in ('lvlmax', 'lvlmin'):
                f.append(f'{r[0]}={r[1]}')
            else:
                f.append(f'{r[0]}={{{",".join(map(str, r[1]))}}}')
        if gotos:
            gl = []
            for z, x, y, world, rad, _, gc in gotos[:4]:
                item = f'{{{z},{x},{y}' + (',w=true' if world else '') + (f',r={rad}' if rad else '') + \
                       (f',cond={lua_str(gc)}' if gc else '') + '}'
                gl.append(item)
            f.append('go={' + ','.join(gl) + '}')
        el_l = []
        for n, a, b, ec in els:
            parts = [lua_str(n)]
            if a is not None:
                parts.append(str(a) if isinstance(a, int) else lua_str(a))
            if b is not None:
                parts.append(str(b))
            item = '{' + ','.join(parts) + (f',cond={lua_str(ec)}' if ec else '') + '}'
            el_l.append(item)
        if el_l:
            f.append('e={' + ','.join(el_l) + '}')
        if s.get('use') and any(e[0] == 'complete' for e in els):
            f.append(f'use={s["use"]}')
        out.append('    {' + ', '.join(f) + '},')
        count += 1
    out.append('  },')
    out.append('})')
    out.append('')

open(OUT, 'w', encoding='utf-8').write('\n'.join(out))
for t in sorted(UNTRANSLATED):
    print('NON TRADUIT:', t, file=sys.stderr)
print(OUT, count, 'etapes')
