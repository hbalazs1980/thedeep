import sys; sys.path.insert(0,'/tmp/nv')
from film import *
X=32000; m=sys.argv[1]; e=game(1024,'hu',9,'ri'+m); noconv(e); clr(e); calm(e); hour(e,12); e.poke('bow_sw',32 if m=='on' else 0)
boat(e,X,X,50,13,2,2); e.poke('peri_up',1); e.poke('ballast',int(sys.argv[2])); L=[]
D=lambda: round(e.w16('sub_depth')/256,2)
for k in range(16):
    L.append((e.b('clk_min')*60+e.b('clk_sec'),D(),e.b('trim_t')))
    if k in (4,5,6): e.poke('tubes',255,255,255,255); e.key('SPACE',10)
    e.w(100)
print(m,L); e.p.kill()
