# aiming aid (33/b) and Malta at night (57)
import sys; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
exec(open('/tmp/sub/test/doc/gen8.py').read().split('for l in')[0].split('from lib import S')[1])
def br(d): v=int(d*65536/360)&0xFFFF; return 'pokes peri_rel %d %d'%(v&255,v>>8)
for l in ('hu','en'):
    s=S(l).boot().free(CALM)
    s.p('pokes clk_hour 11','pokes fog 0','w16 sub_x %d'%X,'w16 sub_y %d'%Y,'pokes sub_head 0 0','pokes telegraph 1','w16 sub_spd 0','w16 peri_rel 0')
    s.p(*clr()).w(30).p(ship(0,1,X-150,Y-2000,hd=64,spd=8)).w(60)
    s.p('pokes sub_depth+1 11').w(200).k('4C',150).w(100).shot('a1').k('00',100).w(60).shot('a4').k('00',100).k('4C',100)
    s.p('pokes sub_depth+1 0').w(200)
    for nm,x in (('m5',9000),('m7',11000)):
        s.p('pokes clk_hour 22','pokes clk_min 10','pokes clk_sec 58',*clr(),'w16 sub_x %d'%x,'w16 sub_y 60600',br(265)).w(400).shot(nm+'x1').k('00',100).shot(nm+'x4').k('00',60).k('00',60).k('00',60)
    s.save('dg14_'+l)
