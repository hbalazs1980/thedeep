# flick.py ram lang [warp] : which pixels of the TAB chart change from picture to picture (nothing should, but what moves)
import sys; sys.path.insert(0,'/tmp/nv'); from film import *
import numpy as np; from PIL import Image
ram,lang=int(sys.argv[1]),sys.argv[2]; warp=int(sys.argv[3]) if len(sys.argv)>3 else 0; N=170
e=game(ram,lang,30,'flick%d'%warp); noconv(e); calm(e); clr(e); hour(e,8)
x,y=21500,29500; boat(e,x,y,10,4,11,3); e.poke('telegraph',3)
ship(e,15,8,x-3000,y-2600,200,12); ship(e,0,1,x+2500,y-5000,64,8); ship(e,1,3,x+4000,y-4500,64,10)
e.key('TAB',150)
for n,v in (('ul_h',0x88),('ul_y',80)):
    try: e.poke(n,v)
    except Exception as q: print(n,q)
try: e.poke('ul_h',0x88,100)
except Exception as q: print(q)
e.poke('time_scale',warp); e.w(150)
F=[]
for i in range(N):
    e.c('wait 1','shot f.ppm'); b=open(e.d+'/f.ppm','rb').read(); F.append(np.frombuffer(b[-768*600*3:],np.uint8).reshape(600,768,3)[:, :, :].astype(int).sum(2))
F=np.stack(F); ch=(np.diff(F,axis=0)!=0); cnt=ch.sum(0)
Image.open(e.d+'/f.ppm').save('/tmp/r/fl_%d_%d.png'%(ram,warp))
h=np.clip(cnt*40,0,255).astype(np.uint8); Image.fromarray(h).save('/tmp/r/fd_%d_%d.png'%(ram,warp))
import collections
bl=collections.Counter()
for yy,xx in zip(*np.nonzero(cnt)): bl[(yy//24*24,xx//24*24)]=max(bl[(yy//24*24,xx//24*24)],int(cnt[yy,xx]))
print('changing pictures',int(ch.any((1,2)).sum()),'blocks',len(bl)); print([(int(a),int(b),n) for (a,b),n in sorted(bl.items())][:40])
tgt=F[-1]; 
e.p.kill()
m=F[:,536:600,48:400]; k=[i for i in range(1,N) if (m[i]!=m[i-1]).any()]; print('message row changes at',k[:40])
for i in k[:2]: Image.open(e.d+'/f.ppm')
g=F[:,250:330,150:260]; k=[i for i in range(1,N) if (g[i]!=g[i-1]).any()]; print('marks change at',k)
