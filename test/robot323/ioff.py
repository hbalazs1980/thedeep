# ioff.py : HISTORY held at OFF from the start on: the intro must play all the same, then the opening screen comes
import sys; sys.path.insert(0,'/tmp/nv'); from film import *; import emu
from PIL import Image
o=Image.new('RGB',(1930,504))
for r,ram in enumerate((1024,128)):
    d='/tmp/dt/nl_io_%d'%ram; e=emu.Emu(d,'hu',ram); e.d=d; e.c('wait 700','type              load "file:thedeep.com"|')
    e.w(30)
    for i in range(1500):
        e.poke('cin_on',0); e.w(1)
        if e.b('mus_act') and e.b('scr_n16')==19 and i>(0 if ram==1024 else 0): break
    print(ram,'intro starts',i,'cin_on',e.b('cin_on'))
    def sh(n): e.c('shot s.ppm'); b=open(d+'/s.ppm','rb').read(); o.paste(Image.frombytes('RGB',(768,600),b[-768*600*3:]).resize((480,375)),(n*482+r*964,0))
    e.w(200); sh(0); e.key('SPACE',2); e.w(500); sh(1); e.p.kill()
o.save('/tmp/dt/hh.png')
