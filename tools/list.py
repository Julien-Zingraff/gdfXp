import json,sys
d=json.load(open('db.json',encoding='utf-8'))
Q,N,O=d['Quest'],d['Npc'],d['Object']
def norm(x):
    return {str(i+1):v for i,v in enumerate(x)} if isinstance(x,list) else x
for T in (Q,N,O):
    for e in T.values():
        if 'S' in e: e['S']=norm(e['S'])
zones=[int(z) for z in sys.argv[1].split(',')]
def who(lst):
    r=[]
    if isinstance(lst,dict): lst=[lst.get('1'),lst.get('2'),lst.get('3')]
    if not lst: return ''
    for k,ids in zip('NOI',lst+[None]*3):
        for x in ids or []:
            nm=(N if k=='N' else O).get(str(x),{}).get('S',{}).get('1','?') if k!='I' else 'item'
            r.append(f"{k}{x}:{nm}")
    return ' / '.join(r)
rows=[]
for qid,q in Q.items():
    s=q.get('S',{})
    races=s.get('6',0)&0xFFFF
    if races and not (races & 77): continue
    cls=s.get('7',0)
    if cls and not (cls & 1): continue
    if s.get('17') not in zones: continue
    rows.append((s.get('5',0),s.get('4',0),int(qid),s.get('1'),s.get('17'),who(q.get('2')),who(q.get('3')),q.get('12'),q.get('13')))
for r in sorted(rows): print(*r,sep=' | ')
