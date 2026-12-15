# Profile report from the runner's "profs N file" samples: python3 tools/profile.py samples.txt [top]
# Inclusive % per routine (return addresses on the stack), exclusive %, first callers.
# Page 2 is attributed to code2 when the page byte is C2 (seg_x in the 1 MB test config).
import re,sys,collections,bisect
import os
lst=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','build','m.lst'),errors='replace').read().split('\n')
lo=[];c2=[];sec='lo';rets={'lo':set(),'c2':set()}
for l in lst:
    m=re.match(r'\s*\d+\+?\s+([0-9A-F]{4})\s((?:[0-9A-F]{2} ){1,4})\s*(.*)',l)
    m2=re.match(r'\s*\d+\+?\s+([0-9A-F]{4})\s(?:[0-9A-F ]{0,24})?\s*([A-Za-z_][\w]*):',l)
    if m2:
        a=int(m2.group(1),16); name=m2.group(2)
        if name=='code2': sec='c2'
        if name=='code3': sec='c3'
        if sec=='lo': lo.append((a,name))
        elif sec=='c2': c2.append((a,name))
    if m and sec in rets:
        code=m.group(3).split(';')[0].strip().lower()
        if code.startswith('call') or code.startswith('rst'):
            rets[sec].add(int(m.group(1),16)+len(m.group(2).split()))
lo.sort(); c2.sort()
lok=[x[0] for x in lo]; c2k=[x[0] for x in c2]
def fn(pg,a):
    if a<0x8000:
        i=bisect.bisect_right(lok,a)-1; return lo[i][1]
    if pg=='C2':
        i=bisect.bisect_right(c2k,a)-1; return c2[i][1]
    return 'pg%s:%02X'%(pg,a>>8)
def isret(pg,a):
    return (a<0x8000 and a in rets['lo']) or (0x8000<=a<0xC000 and pg=='C2' and a in rets['c2'])
inc=collections.Counter(); ex=collections.Counter(); N=0
callers=collections.defaultdict(collections.Counter)
for l in open(sys.argv[1]):
    p=l.split(); pg=p[0]; pc=int(p[1],16); st=[int(x,16) for x in p[2:8]]; n=int(p[8]); N+=n
    f=fn(pg,pc); ex[f]+=n; seen={f}
    first=None
    for w in st:
        if isret(pg,w):
            g=fn(pg,w)
            if first is None: first=g
            seen.add(g)
    for g in seen: inc[g]+=n
    if first: callers[f][first]+=n
print('inclusive:')
for f,n in inc.most_common(int(sys.argv[2])): print('%5.1f%% %-20s excl %4.1f%%  callers: %s'%(100*n/N,f,100*ex[f]/N, ', '.join('%s %.1f'%(c,100*m/N) for c,m in callers[f].most_common(3))))
