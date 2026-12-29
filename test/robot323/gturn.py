# gturn.py lang ram : turning speed of the deck gun, the Lewis gun, the periscope and the aerial (degrees after n frames of Z / X)
import sys; sys.path.insert(0,'/tmp/nv'); from film import *
e=game(int(sys.argv[2]),sys.argv[1],9,'gt'); noconv(e); clr(e); calm(e); boat(e,32000,32000,0,4); hour(e,11)
def pr(): return e.w16('peri_rel')
def run(n,k):
    e.poke('peri_rel',0,0); e.w(12); e.c('down '+K[k]); a=[]; t=0
    for s in n: e.w(s-t); t=s; v=pr(); v=v-65536 if v>32767 else v; a.append(round(v*360/65536,2))
    e.c('up '+K[k]); e.w(12); return a
N=(4,10,25,50,75,100,150)
for nm,k in (('bridge',None),('gun','G'),('lewis','J')):
    if k: e.key(k,60)
    print(nm,'gs',e.b('gs_on'),'zoom',e.b('zoom'),'X',run(N,'X'),'Z',run(N,'Z'))
    e.poke('peri_rel',0,0); e.w(10); b=[]
    for i in range(4): e.key('X',12) if 0 else (e.c('down '+K['X']),e.w(4),e.c('up '+K['X']),e.w(14)); b.append(pr())
    print('  taps',b)
    if k: e.key(k,60)
e.p.kill()
