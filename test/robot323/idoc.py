# idoc.py lang : the two manual pictures of the intro (no words: intro2 has the note, so hu and en)
import sys; sys.path.insert(0,'/tmp/dt'); from nlib2 import *
from PIL import Image
L=sys.argv[1]; D='/tmp/sub/docs/img/'; e=game(1024,L,15,'idoc'+L,stop='menu')
def sv(n): e.shot('q'); Image.open(e.d+'/q.png').convert('RGB').save(D+'v347_%s.png'%n)
e.goto(3); e.key('SPACE',300); e.goto(3); e.key('SPACE',400); e.key('SPACE',2)
for i in range(900):
    e.w(1)
    if e.b('scr_n16')==19: break
e.w(215); L=='hu' and sv('intro1'); e.w(368); sv('intro2' if L=='hu' else 'en_intro2'); e.p.kill()
