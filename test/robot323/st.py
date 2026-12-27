import sys; sys.path.insert(0,'/tmp/nv')
from film import *
S=[]; e=game(1024,sys.argv[1],3,'st'); noconv(e); clr(e); calm(e); hour(e,12); boat(e,32000,32000,0,0)
def dm(l): e.poke('sec_cond',*l); d=min(100,sum(100-x for x in l)//2); e.poke('damage',d); e.w(80); shot(e,S)
dm([100]*6); dm([80,100,90,100,100,100]); dm([40,60,90,100,100,100]); e.key('D',40); shot(e,S); e.key('D',30); e.key('K',30); shot(e,S); e.key('K',30); shots(S,'/tmp/r/st_%s.png'%sys.argv[1]); e.p.kill()
