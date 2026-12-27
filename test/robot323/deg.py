# deg.py lang part : every place that prints degrees
import sys; sys.path.insert(0,'/tmp/nv')
from film import *
X=32000; S=[]; l,m=sys.argv[1:3]
e=game(1024,l,9,'dg'+m+l); noconv(e); clr(e); calm(e); hour(e,12)
def h(v): e.poke('sub_head',v&255,v>>8)
if m=='a':
    boat(e,X,X,0,12); e.poke('peri_up',1); h(9160); e.w(60); shot(e,S)
    e.key('L' if 0 else 'TAB',60); shot(e,S); e.key('TAB',60)
    boat(e,X,X,0,0); e.w(80); shot(e,S); e.key('B',60); shot(e,S)
if m=='b':
    boat(e,X,X,0,12); ship(e,0,2,X,X-3000,64); e.w(80); e.key('Y',80); shot(e,S); e.key('Y',60)
    for k in ('3','3'): e.key(k,60); shot(e,S)
    e.key('H',60); shot(e,S)
print(m,l,len(S)); shots(S,'/tmp/r/dg_%s_%s.png'%(m,l)); e.p.kill()
