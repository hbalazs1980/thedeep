import sys; sys.path.insert(0,'/tmp/nv')
from film import *
X=32000; S=[]; l,m=sys.argv[1:3]
mn=dict(r=30,s=9,m=9)[m]
e=game(1024,l,mn,'d2'+m+l); noconv(e); clr(e) if m!='s' else 0; calm(e); hour(e,12)
def t(l,n): pass
if m=='r':
    boat(e,X,X,20,4); ship(e,0,2,X,X-3000,64); e.w(80); e.key('Y',150); shot(e,S); e.key('Y',60); e.key('B',60); shot(e,S); e.key('B',60)
    ship(e,3,9,X+900,X-1500,64); e.w(150); shot(e,S)
if m=='s':
    boat(e,X,X,20,4); e.w(60)
    for k in range(4): e.key('3',50); shot(e,S)
print(m,l,len(S)); shots(S,'/tmp/r/d2_%s_%s.png'%(m,l)); e.p.kill()
