# near coast as mounds (Balazs 19:12: the grey rectangle looked lame)
import sys; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
L=open('/tmp/sub/test/coast2.src').read().split('\n')
for l in ('hu','en'):
    s=S(l).boot().free((1,1,0,2,0,0,0,0))
    s.p('pokes clk_hour 10','pokes fog 0','pokes telegraph 1','w16 peri_rel 0')
    s.p(*L[67:])
    hd=int(202*256/360)
    s.p('w16 sub_x 7388','w16 sub_y 58353','pokes sub_spd 0 0','pokes sub_head+1 %d'%hd).w(100).shot('h1')
    s.k('00',100).shot('h4').k('00',60).k('00',60).k('00',60).k('02',100).shot('hb').k('02',60)
    s.p('pokes sub_head+1 %d'%int(232*256/360)).w(100).shot('g1')
    s.save('dg15_'+l)
