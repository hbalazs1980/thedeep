# tkfire.py mode : a tanker (2 hits) struck by one torpedo; mode = see / down / map / x4: pictures right when we look, and a little later
import sys; sys.path.insert(0,'/tmp/nv')
from film import *
X=32000; S=[]; m=sys.argv[1]
e=game(1024,'hu',9,'tk'+m); noconv(e); clr(e); calm(e); hour(e,12); e.poke('tf_on',0)
boat(e,X,X,0,12); e.poke('bow_sw',0); e.poke('peri_up',1); ship(e,0,2,X,X-900,64); e.poke('tubes',255,255,255,255); e.w(60); e.key('SPACE',10)
if m=='down': e.poke('peri_up',0)
if m=='map': e.key('TAB',5)
for i in range(1500):
    e.w(2)
    if e.b('ships+32')<2: break
if m=='x4': e.poke('time_scale',1)
L=[]
for k in range(12): L.append(e.b('ships+33')); e.w(12)
print(m,'flash',L,'gun',e.b('ships+31'))
if m in('see','x4'): shot(e,S)
if m not in('see','x4'): e.w(100)
if m=='map': e.key('TAB',60)
if m=='down': boat(e,X,X,0,12); e.poke('peri_up',1); e.w(40)
shot(e,S); e.w(300); shot(e,S); print(m,'state',e.b('ships+1'),'gun',e.b('ships+31'),'flash',e.b('ships+33')); shots(S[-2:],'/tmp/r/tk_%s.png'%m); e.p.kill()
