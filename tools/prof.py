import re,sys,collections,bisect
sym={}
for l in open('build/m.sym'):
    m=re.match(r'([A-Za-z_][\w]*): EQU 0x([0-9A-F]+)',l)
    if m and not m[1].isupper(): sym[m[1]]=int(m[2],16)
sym2={}
for l in open('build/m.sym'):
    m=re.match(r'(code[23](_end)?): EQU 0x([0-9A-F]+)',l)
    if m: sym2[m[1]]=int(m[3],16)
c2,c2e,c3,c3e=sym2['code2'],sym2['code2_end'],sym2['code3'],sym2['code3_end']
def labs(lo,hi):
    v=sorted((a,n) for n,a in sym.items() if lo<=a<hi); return v
low=labs(0,0x8000); p2x=labs(c2,c2e); p2y=labs(c3,c3e)
segx=sys.argv[2] if len(sys.argv)>2 else 'C2'
cnt=collections.Counter(); lines=open(sys.argv[1]).read().split('\n'); tot=0
for i,l in enumerate(lines):
    if not l.startswith('pc '): continue
    pc=int(l.split()[1],16); pg=lines[i+1].split()
    if pc<0x8000: t=low
    elif pc<0xC000: t=p2x if pg[3]==segx else p2y
    else: cnt['page3']+=1; tot+=1; continue
    k=bisect.bisect_right([a for a,_ in t],pc)-1
    cnt[t[k][1] if k>=0 else '?']+=1; tot+=1
for n,c in cnt.most_common(40): print('%5.1f%% %s'%(100*c/tot,n))
