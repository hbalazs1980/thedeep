# cblank.py ram warp [zoom presses] [hour]: TAB chart and cabin chart with moving ships: how many pictures long a mark is away (A -> B -> A, B lasts n pictures)
import sys; sys.path.insert(0,'/tmp/nv'); from film import *
import numpy as np, collections
ram,warp,z=int(sys.argv[1]),int(sys.argv[2]),int(sys.argv[3]); e=game(ram,'hu',9,'cb%d%d%d'%(ram,warp,z)); noconv(e); calm(e); clr(e); hour(e,11)
W=60 if ram>128 else 300; x,y=21500,31200; boat(e,x,y,40,4,10,3); ship(e,0,1,x-600,y-4100,64,8); ship(e,1,2,x-1900,y-4300,64,8); ship(e,15,8,x-200,y-2500,64,8); e.w(W)
cab=len(sys.argv)>4
if not cab:
    e.key('TAB',W*2)
    for _ in range(z): e.key('M',W)
e.poke('time_scale',warp); e.w(100)
def cap(): e.c('wait 1','shot f.ppm'); b=open(e.d+'/f.ppm','rb').read(); a=np.frombuffer(b[-768*600*3:],np.uint8).reshape(600,768,3)[::2,64:704:2].astype(np.uint32); a=a[...,0]<<16|a[...,1]<<8|a[...,2]; return a[162:262,226:] if cab else a[:,:200]
f=cap(); cur=f.copy(); prev=np.full(f.shape,0xFFFFFFFF,np.uint32); t=np.full(f.shape,-999); H=collections.Counter(); ev=collections.Counter()
for i in range(260):
    f=cap(); ch=f!=cur; b=ch&(f==prev)&(i-t<=12)
    for n in (i-t)[b]: H[int(n)]+=1
    if b.sum()>3: ev[i]=int(b.sum())
    prev=np.where(ch,cur,prev); t=np.where(ch,i,t); cur=f
print(sys.argv[1:],'pixels by length of the gap',sorted(H.items()),'redraws seen',len(ev),sorted(ev.items())[:16]); e.p.kill()
