# idoc.py lang : manual pictures of the intro and of the HISTORY page at mission 16
import sys; sys.path.insert(0,'/tmp/dt'); from nlib2 import *
from PIL import Image
lang=sys.argv[1]; D='/tmp/sub/docs/img/'
e=game(1024,lang,15,'idoc',stop='menu')
def sv(n): e.shot('q'); Image.open(e.d+'/q.png').convert('RGB').save(D+'v339_%s_%s.png'%(lang,n))
e.goto(3); e.key('SPACE',300)
e.goto(3); e.key('SPACE',400); sv('hist'); e.key('SPACE',2)
for i in range(900):
    e.w(1)
    if e.b('mus_act') and e.b('scr_n16')==19: break
e.w(150); sv('intro1'); e.w(262); sv('intro2'); e.p.kill()
