# ord8.py lang : picture of the orders page of a breakthrough (mission 8) for the manual
import sys; sys.path.insert(0,'/tmp/dt'); from nlib2 import *
from PIL import Image
lang=sys.argv[1]; e=game(1024,lang,7,'ord'+lang,stop='menu'); e.goto(0); e.key('SPACE',900); e.key('SPACE',1500)
for i in range(3):
    e.shot('q'); f=e.d+'/q.png'; im=Image.open(f if os.path.exists(f) else e.d+'/q.ppm').convert('RGB')
    if len(set(im.crop((64,140,704,300)).getdata()))<6: break
    e.key('SPACE',900)
im.save('/tmp/sub/docs/img/v355_%s_orders8.png'%lang); print(lang,i,im.size); e.p.kill()
