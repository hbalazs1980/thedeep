# idoc.py lang : the two manual pictures of the intro (no words: the same in both languages)
import sys; sys.path.insert(0,'/tmp/dt'); from nlib2 import *
from PIL import Image
D='/tmp/sub/docs/img/'; e=game(1024,'hu',15,'idoc',stop='menu')
def sv(n): e.shot('q'); Image.open(e.d+'/q.png').convert('RGB').save(D+'v341_%s.png'%n)
e.goto(3); e.key('SPACE',300); e.goto(3); e.key('SPACE',400); e.key('SPACE',2)
for i in range(900):
    e.w(1)
    if e.b('scr_n16')==19: break
e.w(255); sv('intro1'); e.w(252); sv('intro2'); e.p.kill()
