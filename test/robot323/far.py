# far.py type dist hour : what a torpedo hit looks like from dist m (pictures at 5 moments)
import sys; sys.path.insert(0,'/tmp/nv')
from film import *
X=32000; S=[]; t,d,h=map(int,sys.argv[1:4]); n='%d_%d_%d'%(t,d,h); z=len(sys.argv)>4
e=game(1024,'hu',9,'fa'+n+'z'*z); noconv(e); clr(e); calm(e); hour(e,h)
boat(e,X,X,0,12); e.poke('peri_up',1); ship(e,0,t,X+int(d*.1),X-d,64); e.w(100)
if z: e.key('N',40)
e.poke('ships+32',1); shot(e,S)
e.poke('ships+29',128); e.poke('ships+33',30); w=0
for a in (6,30,60,120,220):
    e.w(a-w); w=a; shot(e,S); print(n,a,'fl',e.b('ships+33'),'gun',e.b('ships+31'),'h',e.b('rs_h'))
shots(S,'/tmp/r/fa_%s%s.png'%(n,'z'*z)); e.p.kill()
