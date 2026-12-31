# spl2.py ram lang : after the intro: the opening picture while the file is copied, with the prompt, then the main menu
import sys; sys.path.insert(0,'/tmp/nv'); from film import *
import emu,shutil
from PIL import Image
ram,l=int(sys.argv[1]),sys.argv[2]; d='/tmp/dt/sp%s%d'%(l,ram); e=emu.Emu(d,'hu',ram); e.SYM=emu.SYM; e.d=d; L=[]
e.c('wait 700','type              load "file:thedeep.com"|')
for i in range(40):
    e.w(50); e.shot('q'); m=Image.open(d+'/q.png').convert('RGB'); L.append(m)
    if i==3: e.poke('lang',1 if l=='en' else 0)
    if len(set(m.crop((60,60,700,300)).resize((80,30),0).getdata()))>14: m.save('/tmp/dt/spl_%s%d_%02d.png'%(l,ram,i))
o=Image.new('RGB',(8*240,5*188))
for i,m in enumerate(L): o.paste(m.resize((240,188)),(i%8*240,i//8*188))
o.save('/tmp/dt/spl_%s%d.png'%(l,ram)); e.p.kill()
