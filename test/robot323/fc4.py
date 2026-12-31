# fincar.py ram lang : the main menu, PROGRESS and its pages with a finished career (35 missions) on the disk
import sys; sys.path.insert(0,'/tmp/dt')
from nlib import *
from PIL import Image
ram,lang=int(sys.argv[1]),sys.argv[2]
e=game(ram,lang,35,'fin1',stop='menu'); sys.path.insert(0,'/tmp/sub/test/doc'); import gen62 as g; g.car(e.d+'/thedeep.car',35,5,127,0x0190,9); e.key('SPACE',e.W+300); e.key('ESC',e.W+300)
def pic(): e.shot('q'); f=e.d+'/q.png'; P.append(Image.open(f if os.path.exists(f) else e.d+'/q.ppm').convert('RGB').resize((384,300)))
W=e.W; P=[]
for k in ('UP','UP'): e.key(k,40)
e.key('SPACE',W+400); pic(); e.key('DOWN',40); e.key('SPACE',W+600); pic(); e.key('ENTER',W+900); pic(); e.goto(2); e.key('SPACE',W+400); e.key('SPACE',W+600); pic(); e.key('ENTER',W+900); pic()
e.goto(3); e.key('SPACE',W+400); e.key('SPACE',W+700); pic(); e.key('SPACE',W+700); pic()
o=Image.new('RGB',(384*3,900)); [o.paste(q,(k%3*384,k//3*300)) for k,q in enumerate(P)]; o.save('/tmp/dt/x1.png'); e.p.kill()
