import sys; from nlib2 import *
from PIL import Image
# menu pictures for the manual: the first ship near the right third; also back from a mission
lang,car=sys.argv[1],int(sys.argv[2]); e=game(1024,lang,15 if car else None,'tsm%d'%car,stop='menu')
if car: e.goto(0)
else: e.goto(0)
v=e.peek(e.SYM['view_brg'],2)[1]; p=e.peek(e.SYM['peri_rel'],2)[1]; e.poke('peri_rel+1',(p+0x4b-v)&255); e.w(120); e.shot('q'); im=Image.open(e.d+'/q.png'); print(im.size); im.save('tsm_%s_%d.png'%(lang,car)); e.p.kill()
