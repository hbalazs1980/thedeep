import sys; sys.path.insert(0,'/tmp/nv')
from film import *
e=game(1024,'hu',9,'bina'); noconv(e); clr(e); calm(e); hour(e,1); e.poke('aid_map',0); e.poke('bino',1); e.w(150); e.shot('/bina_off' if 0 else 'q'); import shutil; shutil.copy(e.d+'/q.png','/tmp/dt/bina.png'); e.p.kill()
