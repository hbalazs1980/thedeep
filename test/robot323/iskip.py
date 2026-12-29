# iskip.py : SPACE in the second intro scene; HISTORY switched off: no intro
import sys; sys.path.insert(0,'/tmp/nv'); from film import *; import emu
from PIL import Image
for ram,mode in ((1024,'s2'),(128,'s2'),(1024,'off')):
    d='/tmp/dt/nl_is_%d%s'%(ram,mode); e=emu.Emu(d,'hu',ram); e.d=d
    e.c('wait 700','type              load "file:thedeep.com"|')
    if mode=='off':
        for i in range(2500):
            e.w(1)
            if e.b('cin_on')==1 and e.b('dat_ok' if 'dat_ok' in emu.SYM else 'cin_on'): break
        # after key_load: hold it at 0 until the scene would start
        n=0
        for j in range(900):
            e.poke('cin_on',0); e.w(1); n+=e.b('mus_act')and e.b('scr_n16')==19
        print(ram,mode,'after load line +',i,'scene frames',n)
    else:
        for i in range(1500):
            e.w(1)
            if e.b('mus_act') and e.b('scr_n16')==19: break
        e.w(330); e.key('SPACE',3); t=0
        while e.b('scr_n16')==19 and t<100: e.w(1);t+=1
        print(ram,mode,'left after',t)
        e.w(500)
    e.c('shot s.ppm'); b=open(d+'/s.ppm','rb').read(); Image.frombytes('RGB',(768,600),b[-768*600*3:]).save('/tmp/dt/is_%d%s.png'%(ram,mode)); e.p.kill()
