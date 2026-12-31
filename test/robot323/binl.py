# binl.py ram lang : the label row in the binoculars at night, dawn, day, dusk; flash of a hit; and the bridge again after it
import sys; sys.path.insert(0,'/tmp/nv')
from film import *
from PIL import Image
ram=int(sys.argv[1]); lang=sys.argv[2]; e=game(ram,lang,9,'binl'); noconv(e); clr(e); calm(e); L=[]
def s(n):
    e.w(150); e.shot('q'); L.append(Image.open(e.d+'/q.png').convert('RGB').crop((60,40,710,325)))
e.poke('bino',1); print('bino',e.b('bino'))
for h in (23,5,12,20): hour(e,h); e.poke('bino',1); s(h)
ship(e,0,1,32000,33000,0,8); hour(e,1); e.poke('bino',1); s('ship'); e.poke('bino',0); s('bridge')
o=Image.new('RGB',(1300,860))
for i,m in enumerate(L): o.paste(m,(i%2*650,i//2*287))
o.save('/tmp/dt/binl_%d_%s.png'%(ram,lang)); e.p.kill()
