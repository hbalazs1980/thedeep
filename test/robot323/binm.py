# binm.py lang : manual pictures of the binoculars by day (figure 17) and by night (17/a), a freighter ahead
import sys; sys.path.insert(0,'/tmp/nv')
from film import *
lang=sys.argv[1]; e=game(1024,lang,9,'binm'); noconv(e); clr(e); calm(e)
X,Y=20000,30000
for h,n in ((12,'d'),(1,'n')):
    clr(e); hour(e,h); boat(e,X,Y,0,0,0,0); ship(e,0,1,X+60,Y-1500 if n=='d' else Y-1000,64,6); e.poke('peri_rel',0,0); e.poke('bino',1); e.w(140)
    clean(e); e.w(60); e.shot('q'); import shutil; shutil.copy(e.d+'/q.png','/tmp/dt/binm_%s_%s.png'%(lang,n)); print(e.b('bino'),e.w16('view_brg'))
print(e.d); e.p.kill()
