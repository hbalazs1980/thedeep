# fig 54/d: harbour raid smoke in the binoculars, closer and off the centre line
import sys; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
CALM=(1,1,0,2,0,0,0,0)
def br(d): v=int(d*65536/360)&0xFFFF; return 'pokes peri_rel %d %d'%(v&255,v>>8)
for l in ('hu','en'):
    s=S(l).boot().free(CALM)
    s.p('pokes clk_hour 10','pokes fog 0','pokes sub_head 0 0','pokes telegraph 1','w16 sub_spd 0')
    for nm,x,y in (('n',5500,59200),('m',6050,58540)):
        s.p('w16 sub_x %d'%x,'w16 sub_y %d'%y,'pokes hb_t 150',br(219.8)).w(100)
        s.k('02',100)
        for dd in (0,2,3,4,-3):
            s.p('pokes hb_t 150',br(219.8+dd)).w(60).shot('r%s%d'%(nm,dd+5))
        s.k('02',60)
    s.save('dg11_'+l)
