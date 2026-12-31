# koo.py ram lang : our place (km from the south-west corner) on the status line in every view and on the TAB chart
import sys; sys.path.insert(0,'/tmp/nv')
from film import *
from PIL import Image
import shutil
ram=int(sys.argv[1]); lang=sys.argv[2]; W=150 if ram==1024 else 400; e=game(ram,lang,9,'koo'); noconv(e); clr(e); calm(e); hour(e,10); L=[]
X,Y=24310,32750
def s(n,**k):
    e.w(W); e.shot('q'); p='/tmp/dt/koo_%s_%s.png'%(lang,n); shutil.copy(e.d+'/q.png',p); L.append(Image.open(p).convert('RGB'))
e.poke('dr_x',0,0); e.poke('dr_y',0,0); boat(e,X,Y,60,0,0,0); s('bridge'); e.poke('bino',1); e.poke('need_pal',1); s('bino'); e.key('B',W)
e.key('V',W); s('ext'); e.key('V',W); e.key('TAB',W); boat(e,X,Y,60,0,0,0); s('tab'); e.key('M',W); s('tab2'); e.key('TAB',W)
boat(e,3950,60990,0,40,2,2); s('hyd'); boat(e,63950,60,0,40,2,2); s('corner'); e.poke('dr_x',0x88,0x13); boat(e,X,Y,60,0,0,0); s('dr')
o=Image.new('RGB',(4*768,2*600))
for i,m in enumerate(L): o.paste(m,(i%4*768,i//4*600))
o.resize((2*768,600)).save('/tmp/dt/koo_%d_%s.png'%(ram,lang)); e.p.kill()
