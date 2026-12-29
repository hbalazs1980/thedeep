# introt.py lang ram : skip with SPACE, HISTORY switched off, INTRO on the HISTORY page, briefing texts
import sys; sys.path.insert(0,'/tmp/nv'); from film import *; import emu
lang,ram=sys.argv[1],int(sys.argv[2]); d='/tmp/dt/nl_it_%s_%d'%(lang,ram); e=emu.Emu(d,lang,ram); e.d=d; e.SYM=emu.SYM
from PIL import Image
S=[]
def sh(): e.c('shot s.ppm'); b=open(d+'/s.ppm','rb').read(); S.append(Image.frombytes('RGB',(768,600),b[-768*600*3:]).crop((64,30,704,550)).resize((480,390)))
e.c('wait 700','type              load "file:thedeep.com"|')
for i in range(1500):
    e.w(1)
    if e.b('mus_act') and e.b('scr_n16')==19: break
e.w(60); sh(); e.key('SPACE',3); t=0
while e.b('scr_n16')==19 and t<50: e.w(1); t+=1
print('skipped after',t); e.w(1100 if ram==128 else 700); sh(); 
if ram==128: e.poke('dc_seg',0)
e.poke('lang',1 if lang=='en' else 0); e.key('SPACE',500); sh(); print('menu',e.b('title_mode'),e.pc()[:12])
sel=lambda:e.pk3('mn_sel')[0]
def goto(i):
    for _ in range(14):
        c=sel()
        if c==i: return
        e.key('DOWN' if c<i else 'UP',30)
W=500 if ram==128 else 200
for q in range(5): goto(q) if q else None
sh()
e.p.kill() if 0 else None
# PROGRESS -> HISTORY -> INTRO
goto(3 if e.b('car_have') else 2) if 'car_have' in e.SYM else goto(2); e.key('SPACE',W); sh(); goto(3); e.key('SPACE',2*W); sh()
e.key('SPACE',2)
for i in range(1500):
    e.w(1)
    if e.b('mus_act') and e.b('scr_n16')==19: break
e.w(230); sh(); e.w(500); sh(); e.w(W+300); sh()
o=Image.new('RGB',(3*484,3*394))
for i,x in enumerate(S[:9]): o.paste(x,(i%3*484,i//3*394))
o.save('/tmp/dt/introt_%s_%d.png'%(lang,ram)); e.p.kill()
