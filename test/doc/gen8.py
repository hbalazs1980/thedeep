# burning ships: fig 58/b (fire), v8 dfire (bridge X4), v16 tdeep (deep torpedo setting)
import sys; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
CALM=(1,1,0,2,0,0,0,0)
X,Y=20000,40000
def ship(slot,typ,x,y,hd=64,gun=0,ping=0,spd=0):
    b=[typ,0,0,x&255,x>>8,0,y&255,y>>8,hd,hd,0,spd]+[0]*17+[ping,50,gun,5,0]
    return 'pokes ships+%d %s'%(slot*34,' '.join(map(str,b)))
def clr(): return ['pokes ships+%d %s'%(i*34,' '.join(['0']*34)) for i in range(16)]
for l in ('hu','en'):
    s=S(l).boot().free(CALM)
    s.p('pokes clk_hour 11','pokes fog 0','w16 sub_x %d'%X,'w16 sub_y %d'%Y,'pokes sub_head 0 0','pokes telegraph 1','w16 sub_spd 0','w16 peri_rel 0')
    s.p(*clr()).w(30)
    s.p(ship(0,1,X+60,Y-1600,gun=1,ping=110)).w(200)
    s.p('pokes sub_depth+1 11').w(200).k('4C',150).k('00',100).w(200).shot('f1').w(37).shot('f2').w(23).shot('f3').k('00',100).k('00',100).k('00',100).w(60).shot('f4')
    s.k('4C',100).p('pokes sub_depth+1 0').w(200)
    # bridge X4: burning freighter and a destroyer
    s.p(ship(1,3,X+290,Y-2700,hd=192,spd=0)).w(100).k('00',120).shot('b4').k('00',60).k('00',60).k('00',60)
    # deep torpedo: destroyer close in front, the burning freighter behind it
    s.p(*clr()).w(20)
    s.p(ship(0,1,X+30,Y-2200,gun=1,ping=140),ship(1,3,X-40,Y-1100,hd=192)).w(60)
    s.p('pokes sub_depth+1 11').w(200).k('4C',150).k('00',100).k('0C',60).w(120).shot('td')
    s.save('dg13_'+l)
