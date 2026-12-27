# hull.py n : bonus task 7 (home with every section at 50 % or more): section 4 at n %
import sys; sys.path.insert(0,'/tmp/nv')
from film import *
n=int(sys.argv[1]); S=[]; e=game(1024,sys.argv[2],3,'hu%d'%n); noconv(e); clr(e); calm(e); hour(e,12); boat(e,32000,32000,0,0)
e.poke('mis_state',1); e.poke('bn_st',0x47); e.poke('sec_cond+3',n); e.key('H',40); shot(e,S); e.key('H',40); boat0=pos
for k in range(200):
    pos(e,4000,61000); e.poke('sub_spd',0,0)
    if not e.b('docked'): e.poke('sec_cond+3',n)
    e.w(20)
    if e.b('mis_result'): break
L=[]
for k in range(12): e.w(60); L.append(e.b('bn_st'))
shot(e,S); e.key('SPACE',150); shot(e,S); print(n,'result',e.b('mis_result'),[hex(x) for x in L],e.peek('sec_cond',6),'bn',hex(e.b('bn_st'))); shots(S,'/tmp/r/hu_%d.png'%n); e.p.kill()
