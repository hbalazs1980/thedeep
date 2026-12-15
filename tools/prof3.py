import re,sys,collections,bisect
sym={};sym2={}
for l in open('build/m.sym'):
    m=re.match(r'([A-Za-z_][\w]*): EQU 0x([0-9A-F]+)',l)
    if m and not m[1].isupper(): sym[m[1]]=int(m[2],16)
    m=re.match(r'(code[23](_end)?|prog_end): EQU 0x([0-9A-F]+)',l)
    if m: sym2[m[1]]=int(m[3],16)
com=open('build/thedeep.com','rb').read()[16:]
c2=open('build/dat/code2.bin','rb').read(); c3=open('build/dat/code3.bin','rb').read()
def byte(a,t):
    if t=='low': i=a-0x100; b=com
    elif t=='x': i=a-sym2['code2']; b=c2
    else: i=a-sym2['code3']; b=c3
    return b[i] if 0<=i<len(b) else 0
def labs(lo,hi): return sorted((a,n) for n,a in sym.items() if lo<=a<hi)
T={'low':labs(0x100,sym2['prog_end']),'x':labs(sym2['code2'],sym2['code2_end']),'y':labs(sym2['code3'],sym2['code3_end'])}
K={k:[a for a,_ in v] for k,v in T.items()}
def where(a,pg,segx):
    if 0x100<=a<sym2['prog_end']: return 'low'
    if sym2['code2']<=a<sym2['code2_end'] and pg==segx: return 'x'
    if sym2['code3']<=a<sym2['code3_end'] and pg!=segx: return 'y'
def name(a,t):
    k=bisect.bisect_right(K[t],a)-1; return T[t][k][1] if k>=0 else '?'
segx='C2'
chains=[]
for l in open(sys.argv[1]):
    if not l.startswith('pc '): continue
    p=l.split(); pc=int(p[1],16); pg=p[3]
    t=where(pc,pg,segx); ch=[name(pc,t) if t else '?']
    for w in p[4:]:
        a=int(w,16); t=where(a,pg,segx)
        if t and byte(a-3,t) in (0xCD,0xC4,0xCC,0xD4,0xDC,0xE4,0xEC,0xF4,0xFC): ch.append(name(a,t))
    chains.append(ch)
tot=len(chains)
inc=collections.Counter()
for ch in chains:
    for n in set(ch): inc[n]+=1
print('INCLUSIVE'); [print('%5.1f%% %s'%(100*c/tot,n)) for n,c in inc.most_common(40)]
for f in sys.argv[2:]:
    cc=collections.Counter(ch[ch.index(f)+1] if ch.index(f)+1<len(ch) else '-' for ch in chains if f in ch)
    print('callers of',f,cc.most_common(8))
