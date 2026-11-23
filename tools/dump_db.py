"""Decode QuestieDB baked TOC metadata into JSON (quests + npcs + objects)."""
import base64, json, re, struct, sys

TOC = sys.argv[1]
OUT = sys.argv[2]


def cbor(b, i=0):
    ib = b[i]; i += 1
    mt, ai = ib >> 5, ib & 31
    if mt == 7:
        if ai == 20: return False, i
        if ai == 21: return True, i
        if ai in (22, 23): return None, i
        if ai == 25:
            h = struct.unpack('>e', b[i:i+2])[0]; return h, i + 2
        if ai == 26: return struct.unpack('>f', b[i:i+4])[0], i + 4
        if ai == 27: return struct.unpack('>d', b[i:i+8])[0], i + 8
        raise ValueError(ai)
    if ai < 24: n = ai
    elif ai == 24: n = b[i]; i += 1
    elif ai == 25: n = int.from_bytes(b[i:i+2], 'big'); i += 2
    elif ai == 26: n = int.from_bytes(b[i:i+4], 'big'); i += 4
    elif ai == 27: n = int.from_bytes(b[i:i+8], 'big'); i += 8
    else: raise ValueError('indef')
    if mt == 0: return n, i
    if mt == 1: return -1 - n, i
    if mt == 2: return b[i:i+n].decode('utf-8','replace'), i + n
    if mt == 3: return b[i:i+n].decode('utf-8', 'replace'), i + n
    if mt == 4:
        arr = []
        for _ in range(n):
            v, i = cbor(b, i); arr.append(v)
        return arr, i
    if mt == 5:
        d = {}
        for _ in range(n):
            k, i = cbor(b, i); v, i = cbor(b, i); d[str(k)] = v
        return d, i
    if mt == 6:
        return cbor(b, i)
    raise ValueError(mt)


store = {}
rx = re.compile(r'^## X-(Quest|Npc|Object)-(\d+)-(\w+): (.*)$')
with open(TOC, encoding='utf-8') as f:
    for line in f:
        m = rx.match(line.rstrip('\n'))
        if m:
            store[(m[1], int(m[2]), m[3])] = m[4]

out = {'Quest': {}, 'Npc': {}, 'Object': {}}
for (kind, eid, field), val in store.items():
    if val.startswith('~'):
        continue  # chunked: skip (rare)
    try:
        v, _ = cbor(base64.b64decode(val))
    except Exception as e:
        continue
    out[kind].setdefault(str(eid), {})[field] = v

with open(OUT, 'w', encoding='utf-8') as f:
    json.dump(out, f, ensure_ascii=False)
print({k: len(v) for k, v in out.items()})
