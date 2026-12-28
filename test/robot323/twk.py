# twk.py ram lang [out] [build dir via mold.py]: the torpedo wake in the bridge, periscope X1/X4 view, day and night, ours and across
import sys; sys.path.insert(0,'/tmp/nv'); from film import *
from PIL import Image
r=int(sys.argv[1]); lang=sys.argv[2]; out=sys.argv[3] if len(sys.argv)>3 else 'twk'
e=game(r,lang,9,out); noconv(e); calm(e); S=[]
def torp(k,x,y,h,run=1400): e.poke('torps+%d'%(12*k+2),0,x&255,x>>8,0,y&255,y>>8,h,run&255,run>>8,0); e.poke('torps+%d'%(12*k),1)
def sc(n,h,dep,zoom,ts,rel=0,sea=0,shp=1):
    hour(e,h) if h!=getattr(sc,'h',None) else None; sc.h=h
    clr(e); e.poke('sea_state',sea); boat(e,32000,48000,0,dep,2,1,rel); e.poke('peri_up',1); e.poke('zoom',zoom)
    if shp: ship(e,0,1,32000,46500,64,0)
    for k in range(4): e.poke('torps+%d'%(12*k),0)
    e.w(30); quiet(e); boat(e,32000,48000,0,dep,2,1,rel); e.poke('peri_up',1); e.poke('zoom',zoom)
    for k,t in enumerate(ts): torp(k,*t)
    e.w(24); e.shot('s'); im=Image.open(e.d+'/s.png').convert('RGB').crop((64,20,704,330)); S.append(im); print(n,flush=True)
A=[(32000,47700,0)]
sc('bridge ours 300',11,4,0,A); sc('salvo',11,4,0,[(31960,47600,-3&255),(32000,47500,0),(32050,47400,3)]); sc('across near',11,4,0,[(32100,47800,64)])
sc('across far',11,4,0,[(32100,47000,64),(31700,47300,192)]); sc('peri ours',11,12,0,A); sc('peri X4',11,12,1,[(32000,47300,0)])
sc('coming at us',11,12,0,[(32150,47700,150)]); sc('storm',11,4,0,A,0,3); sc('night',23,4,0,A); sc('night peri X4 across',23,12,1,[(32040,47600,64)])
w,h=S[0].size; o=Image.new('RGB',(w*4,h*3))
for i,x in enumerate(S): o.paste(x,(i%4*w,i//4*h))
o.save('/tmp/r/%s.png'%out); e.p.kill()
