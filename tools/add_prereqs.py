"""Ajoute aux guides de donjon les chaines de quetes prealables, a faire avant d'entrer.

Usage : python add_prereqs.py db.json ../Guides/40_Donjons.lua

Pour chaque guide de donjon, lit les prerequis de l'apercu (pre={...}) et insere, juste apres
l'apercu, les etapes prendre / accomplir / rendre de chaque quete prealable qui se fait hors de
l'instance (donneur et receveur places dans le monde selon QuestieDB), en remontant aussi
leurs propres prerequis QuestieDB. Les etapes sont facultatives :
une quete deja rendue ou pas encore disponible est sautee. Le bloc est encadre par des marqueurs :
relancer l'outil le remplace (on peut donc aussi relancer gen_dungeons.py puis cet outil).
"""
import json, re, sys

D = json.load(open(sys.argv[1], encoding='utf-8'))
Q, N, O = D['Quest'], D['Npc'], D['Object']
OUT = sys.argv[2]
DEBUT, FIN = '    -- chaines prealables : debut (tools/add_prereqs.py)', '    -- chaines prealables : fin'
ALLIANCE = 77


def S(e):
    x = (e or {}).get('S', {})
    return {str(i + 1): v for i, v in enumerate(x)} if isinstance(x, list) else x


def L3(x):
    if isinstance(x, dict):
        return [x.get('1'), x.get('2'), x.get('3')]
    return (list(x or []) + [None, None, None])[:3]


def in_world(table, key, i):
    sp = (table.get(str(i)) or {}).get(key) or {}
    if isinstance(sp, list):
        return False
    return any(p and p[0] >= 0 for pts in sp.values() for p in (pts or []))


def outside(who, allow_items):
    npcs, objs, items = L3(who)
    if any(in_world(N, '7', n) for n in npcs or []):
        return True
    if any(in_world(O, '4', o) for o in objs or []):
        return True
    return bool(allow_items and items)


def usable(i):
    q = Q.get(str(i))
    if not q:
        return False
    races = S(q).get('6') or 0
    if races and not races & ALLIANCE:
        return False
    return outside(q.get('2'), True) and outside(q.get('3'), False)


def ancestors(i):
    """prerequis QuestieDB (groupe : tous ; simple : l'un d'eux), hors quetes de la Horde"""
    q = Q.get(str(i)) or {}
    out = []
    for k in ('12', '13'):
        v = q.get(k) or S(q).get(k) or []
        for a in (v if isinstance(v, list) else [v]):
            if isinstance(a, int) and a > 0:
                out.append(a)
    return out


def lua(s):
    return '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'


src = open(OUT, encoding='utf-8').read()
src = re.sub(re.escape(DEBUT) + r'.*?' + re.escape(FIN) + r'\n', '', src, flags=re.S)
blocks = src.split('gdf.RegisterGuide({')
out = [blocks[0]]
total = 0
for b in blocks[1:]:
    m = re.search(r'\{overview=\{(.*?)\},\n\s*t=".*?"\},\n', b, re.S)
    if not m:
        out.append(b)
        continue
    seen, lines = set(), []
    for ent in re.finditer(r'\{(\d+),"((?:[^"\\]|\\.)*)",\d+,\d+(.*?)\}(?=,\n|$)', m.group(1), re.M):
        final, fname, rest = int(ent.group(1)), ent.group(2), ent.group(3)
        cm = re.search(r'cond="(\w+(?:/\w+)*)"', rest)
        cond = ('cond="%s", ' % cm.group(1)) if cm else ''
        t = lua('Quête préalable pour « %s »' % fname)

        def emit(p, depth=0):
            if p in seen or depth > 20:
                return
            seen.add(p)
            for a in ancestors(p):
                emit(a, depth + 1)
            if p == final or not usable(p):
                return
            lines.append('    {%soptional=true, e={{"accept",%d}}, t=%s},' % (cond, p, t))
            lines.append('    {%soptional=true, e={{"complete",%d}}},' % (cond, p))
            lines.append('    {%soptional=true, e={{"turnin",%d}}},' % (cond, p))

        for p in [int(x) for x in re.findall(r'\{(\d+),"', rest)] + [final]:
            emit(p)
        seen.discard(final)
    if lines:
        total += len(lines) // 3
        b = b[:m.end()] + DEBUT + '\n' + '\n'.join(lines) + '\n' + FIN + '\n' + b[m.end():]
    out.append(b)
open(OUT, 'w', encoding='utf-8', newline='\n').write('gdf.RegisterGuide({'.join(out))
print(total, 'quetes prealables ajoutees ->', OUT)
