# twr.py ram lang out : a torpedo running away from us, 60 .. 900 m (bridge), then X4
import sys; sys.path.insert(0,'/tmp/nv'); from film import *
from PIL import Image
r=int(sys.argv[1]); lang=sys.argv[2]; out=sys.argv[3]
e=game(r,lang,9,out); noconv(e); calm(e); hour(e,11); clr(e); S=[]
for dep,zoom in ((4,0),(12,1)):
    boat(e,32000,48000,0,dep,0,1); ship(e,0,1,32000,46500,64,0); e.poke('peri_up',1); e.poke('zoom',zoom); e.w(30); quiet(e)
    for d in (60,150,250,350,500,900):
        if zoom: d*=2
        e.poke('zoom',zoom); y=48000-d; R=4570-d; x=32000+d//12
        e.poke('torps+2',0,x&255,x>>8,0,y&255,y>>8,2,R&255,R>>8,0); e.poke('torps',1); e.poke('time_scale',0); e.w(9)
        e.shot('s'); S.append(Image.open(e.d+'/s.png').convert('RGB').crop((64,60,704,330)))
w,h=S[0].size; o=Image.new('RGB',(w*4,h*3))
for i,x in enumerate(S): o.paste(x,(i%4*w,i//4*h))
o.save('/tmp/r/%s.png'%out); e.p.kill()
