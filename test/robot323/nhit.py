# nhit.py ram : a torpedo at night from the shot to the hit (pictures), then star shell, dusk, rain at night
import sys; sys.path.insert(0,'/tmp/nv'); from film import *
from PIL import Image
r=int(sys.argv[1]); e=game(r,'hu',9,'nhit%d'%r); noconv(e); calm(e); S=[]; e.poke('tf_on',0)
def sh(): e.shot('s'); S.append(Image.open(e.d+'/s.png').convert('RGB').crop((64,20,704,330)))
def scene(h,y=47300,z=0,dep=12):
    hour(e,h); clr(e); [e.poke('torps+%d'%(12*k),0) for k in range(4)]; boat(e,32000,48000,0,dep,2,1); e.poke('peri_up',1); e.poke('zoom',z); ship(e,0,1,32000,y,64,0); e.w(60); quiet(e); e.poke('tubes',255,255,255,255); e.key('SPACE',30); e.poke('peri_rel',0,252)
scene(23); 
for w in (120,130,150): e.w(w); sh()
for i in range(200):
    if not e.b('torps'): break
    e.w(5)
for w in (8,20,40,60,120): e.w(w); sh()
scene(23,46500,1); e.w(300); sh()
scene(21,46500,0,4); e.w(250); sh(); scene(5,46500,0,4); e.w(250); sh()
scene(23,46500); e.w(100); e.poke('fog',3); e.w(150); sh(); e.poke('fog',0)
o=Image.new('RGB',(4*640,3*310))
for i,x in enumerate(S): o.paste(x,(i%4*640,i//4*310))
o.save('/tmp/r/nhit%d.png'%r); e.p.kill()
