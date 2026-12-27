import sys; sys.path.insert(0,'/tmp/nv')
from film import *
from PIL import Image
l=sys.argv[1]; e=game(1024,l,3,'v23'); noconv(e); clr(e); calm(e); hour(e,12); boat(e,32000,32000,32,19,5,2); e.poke('ballast',200); e.poke('msg_timer',1,0); e.w(60); e.shot('q')
Image.open(e.d+'/q.png').convert('RGB').crop((64,330,704,578)).save('/tmp/sub/docs/img/v23_%s_tank.png'%l); print(e.b('ballast')); e.p.kill()
