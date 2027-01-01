# lost.py ram wait : H/ESC, TAB/TAB, Y/Y, V/V, K/ESC pairs: is any press lost?
import sys; from nlib import *
ram,W0=int(sys.argv[1]),int(sys.argv[2]); e=game(ram,'hu',30,'lo%d'%W0); import random; R=random.Random(W0)
def loop():
    a=e.w16('loop_cnt'); e.w(25); return e.w16('loop_cnt')!=a
def st(): return (loop(),e.pk2('map_on')[0],e.b('ext_view'))
bad={}; n={}
e.poke('sub_spd',0,0); e.poke('telegraph',1)
for i in range(60):
    for a,b in (('H','ESC'),('TAB','TAB'),('Y','Y'),('V','V'),('K','ESC'),('TAB','ESC'),('D','ESC')):
        clean(e); e.w(R.randrange(30)); s0=st(); e.key(a,W0+R.randrange(20)); s1=st(); e.key(b,W0+R.randrange(20)); s2=st(); n[a+b]=n.get(a+b,0)+1
        if s1==s0 or s2!=s0:
            bad.setdefault(a+b,[]).append((i,s0,s1,s2)); 
            for _ in range(5):
                x=st()
                if x==(True,0,0): break
                e.key('ESC' if not x[0] else 'TAB' if x[1] else 'Y' if x[2]&2 else 'V',200)
for k in n: print(k,n[k],'bad',len(bad.get(k,[])),bad.get(k,[])[:4])
