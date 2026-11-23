import json,sys
d=json.load(open('db.json',encoding='utf-8')); xp={int(k):v for k,v in json.load(open('xp.json')).items()}
Q,N,O=d['Quest'],d['Npc'],d['Object']
def norm(x): return {str(i+1):v for i,v in enumerate(x)} if isinstance(x,list) else x
def nm(T,i): e=T.get(str(i),{}); return norm(e.get('S',{})).get('1','?')
def who(lst):
    if isinstance(lst,dict): lst=[lst.get('1'),lst.get('2'),lst.get('3')]
    r=[]
    for k,ids in zip('NOI',(lst or [])+[None]*3):
        for x in ids or []: r.append(f"{k}{x}:{nm(N,x) if k=='N' else nm(O,x) if k=='O' else 'item'}")
    return ', '.join(r)
for a in sys.argv[1:]:
    q=Q.get(a)
    if not q: print(a,'??'); continue
    s=norm(q['S'])
    obj=norm(q.get('10')) if q.get('10') else {}
    o=[]
    if obj:
        for k,lbl in (('1','mob'),('2','obj'),('3','item')):
            for e in obj.get(k) or []:
                T=N if lbl=='mob' else O if lbl=='obj' else None
                o.append(f"{lbl}{e[0]}:{nm(T,e[0]) if T else ''}")
    print(f"{a} [{s.get('5')}/{s.get('4')}] {s.get('1')} xp={xp.get(int(a))} | from {who(q.get('2'))} -> {who(q.get('3'))} | obj: {'; '.join(o)} | {(q.get('8') or [''])[0][:90]} | pre={q.get('12')}/{q.get('13')}")
