import sys; sys.path.insert(0,'/tmp/nv')
from film import *
import os
r=int(sys.argv[1]); e=game(r,'hu',9,'f2'); noconv(e); W=600 if r==128 else 300
[os.remove(e.d+'/'+f) for f in os.listdir(e.d) if f.upper().endswith('.SAV')]
boat(e,30000,30000,0,30,3,1); e.key('27',W) ; e.key('ENTER',W*2); print([f for f in os.listdir(e.d) if 'av' in f.lower()],e.b('mis_no'))
e.poke('dr_sw',16); e.poke('dr_x',0x34,0x12); e.poke('dr_y',0x34,0x12); e.poke('dc_q',50); boat(e,20000,30000,0,30,3,1); e.w(50)
e.key('26',W); e.key('ENTER',W*3); print(r,'x',e.w16('sub_x'),'dr',e.w16('dr_x'),e.w16('dr_y'),e.b('dc_q')); l=e.b('loop_cnt'); e.w(100); print('alive',l!=e.b('loop_cnt')); e.p.kill()
