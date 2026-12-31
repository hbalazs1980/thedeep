# rntx.py ram lang : the radio text follows the mission type (a loaded game), the convoy goes on
import sys; sys.path.insert(0,'/tmp/nv')
from film import *
ram,lang=int(sys.argv[1]),sys.argv[2]
e=game(ram,lang,1,'rt%d%s'%(ram,lang)); e.w(300)
t=lambda: (bytes(e.peek('m_convoy',34)).split(b'\0')[0],e.b('rn_txt'),e.w16('conv_wait'))
print(t()); T=e.b('mis_rec')
e.poke('mis_rec',4); e.poke('conv_obj+7',200); e.w(200); print('run',t()); e.poke('mis_rec',T); e.w(200); print('back',t(),'pc ok',e.w16('loop_cnt')); a=e.w16('loop_cnt'); e.w(100); print('alive',e.w16('loop_cnt')-a); e.p.kill()
