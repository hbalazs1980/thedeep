import sys; sys.path.insert(0,'/tmp/nv')
from film import *
S=[]; e=game(1024,'hu',3,'dk'+sys.argv[1]); noconv(e); clr(e); calm(e); hour(e,12); boat(e,32000,32000,0,0)
e.poke('mis_state',1); e.poke('bn_st',0)
for k in range(200):
    pos(e,4000,61000); e.poke('sub_spd',0,0); e.w(20)
    if e.b('mis_result'): break
for k in range(10): e.w(100); shot(e,S); print(e.b('clk_min'),e.b('clk_sec'),e.b('loop_cnt'),e.pc(),e.b('mis_result'))
shots(S,'/tmp/r/dk_%s.png'%sys.argv[1]); e.p.kill()
