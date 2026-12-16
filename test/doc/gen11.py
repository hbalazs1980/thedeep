# Grand Harbour skyline from the sea, harbour distance in metres (lesson 5)
import sys, math; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
def pos(brg,d):  # sub position with the harbour at bearing brg, distance d
    r=math.radians(brg); return int(4000-d*math.sin(r)), int(61000+d*math.cos(r))
for l in ('hu','en'):
    s=S(l).boot().train(4); s.k(46,300); s.noTour()
    s.p('pokes clk_hour 10','pokes fog 0','pokes telegraph 1','w16 sub_spd 0','w16 peri_rel 0')
    for nm,d in (('a',1000),('b',2500),('c',950)):
        x,y=pos(295,d)
        s.p('w16 sub_x %d'%x,'w16 sub_y %d'%y,'pokes sub_head+1 %d'%int(295*256/360)).w(150).shot(nm+'1').w(160).shot(nm+'1b')
        s.k('00',100).shot(nm+'4').k('00',60).k('00',60).k('00',60).k('02',100).shot(nm+'b').k('02',60)
    x,y=pos(295,750)
    s.p('pokes telegraph 2','w16 sub_spd 512','w16 sub_x %d'%x,'w16 sub_y %d'%y,'pokes sub_head+1 %d'%int(115*256/360)).w(100).shot('m1').w(160).shot('m2').w(160).shot('m3')
    s.save('dg16_'+l)
for l in ('hu','en'):
    s=S(l).boot().free((1,1,0,2,0,0,0,0))
    x,y=pos(295,700)
    s.p('pokes clk_hour 10','pokes fog 0','pokes telegraph 1','w16 sub_spd 0','w16 sub_x %d'%x,'w16 sub_y %d'%y,'pokes sub_head+1 %d'%int(295*256/360)).w(150)
    s.k('17',150).k('4A',80).k('00',100).k('00',100).shot('m700').k('17',100)
    s.save('dg19_'+l)
