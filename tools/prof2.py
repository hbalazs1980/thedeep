import re,sys,collections,bisect
sym={};sym2={}
for l in open('build/m.sym'):
    m=re.match(r'([A-Za-z_][\w]*): EQU 0x([0-9A-F]+)',l)
    if m and not m[1].isupper(): sym[m[1]]=int(m[2],16)
    m=re.match(r'(code[23](_end)?|prog_end): EQU 0x([0-9A-F]+)',l)
    if m: sym2[m[1]]=int(m[3],16)
# call sites: address after each CALL instruction from the listing is hard; use byte check in COM/DAT instead
def labs(lo,hi): return sorted((a,n) for n,a in sym.items() if lo<=a<hi)
T={'low':labs(0x100,sym2['prog_end']),'x':labs(sym2['code2'],sym2['code2_end']),'y':labs(sym2['code3'],sym2['code3_end'])}
K={k:[a for a,_ in v] for k,v in T.items()}
def name(a,pg,segx):
    if 0x100<=a<sym2['prog_end']: t='low'
    elif sym2['code2']<=a<sym2['code2_end'] and pg==segx: t='x'
    elif sym2['code3']<=a<sym2['code3_end'] and pg!=segx: t='y'
    else: return None
    k=bisect.bisect_right(K[t],a)-1
    return T[t][k][1] if k>=0 else None
segx=sys.argv[2] if len(sys.argv)>2 else 'C2'
self_c=collections.Counter(); inc=collections.Counter(); tot=0
for l in open(sys.argv[1]):
    if not l.startswith('pc '): continue
    p=l.split(); pc=int(p[1],16); pg=p[3]; tot+=1
    n=name(pc,pg,segx) or '?'; self_c[n]+=1
    seen={n}
    for w in p[4:]:
        m=name(int(w,16),pg,segx)
        if m: seen.add(m)
    for m in seen: inc[m]+=1
print('SELF'); [print('%5.1f%% %s'%(100*c/tot,n)) for n,c in self_c.most_common(25)]
print('INCLUSIVE'); [print('%5.1f%% %s'%(100*c/tot,n)) for n,c in inc.most_common(45)]
