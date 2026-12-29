# pv.py : quick look at the intro scene without a build: background + every boat frame
import sys,os,re; sys.path.insert(0,'/tmp/sub/tools')
src=open('/tmp/sub/tools/cine.py').read(); PW,PH,NB=160,152,19
g=open('/tmp/sub/tools/gen.py').read()
def enc16(a, b):
    v = 0
    for k, bit in enumerate((7, 3, 5, 1)):
        if a >> k & 1: v |= 1 << bit
    for k, bit in enumerate((6, 2, 4, 0)):
        if b >> k & 1: v |= 1 << bit
    return v

src=src[:src.index('SCENES = []')]
OUT='/tmp/dt'; exec(src)
sc=open('/tmp/sub/tools/cinescn.py').read(); sc=sc[:sc.index('SCENES = [')]; exec(sc)
PICS=[]
_os=Scene.sprite
def _sp(s,name,pics,odd=True): s.pics=getattr(s,'pics',{}); s.pics[len(s.frames)]=pics; s.odd=getattr(s,'odd',{}); s.odd[len(s.frames)]=odd; _os(s,name,pics,odd)
Scene.sprite=_sp
import time; t=time.time(); S=scene_intro(); 
sz=[len(f[2]) for f in S.frames]; print('frames',len(sz),'bytes',sum(sz),sz,'time',time.time()-t,'room',CI_SPA+CI_SPB)
def view(n,x,y):
    v=S.view.copy(); w,h,b=S.frames[n]; return v
# decode by packing again in colours
acts=[(t,d) for t,_,d in S.ev if d[0]==1]
ims=[]
import builtins
def spr(pic):
    w,h=pic.w//4,pic.h//2; o={}
    px=pic.im.load()
    for y in range(h):
        for x in range(w):
            q=[px[4*x+i,2*y+j] for i in range(4) for j in range(2)]; k=[c for c in q if c!=KEY]
            if len(k)>=4: o[x,y]=NRGB[S.shared[nearest(tuple(sum(v[i] for v in k)//len(k) for i in range(3)),S.shared)]]
    return o

def film(ts,f,W=4,z=2):                 # the state at the times ts
    o=_Im.new('RGB',(W*(160*2*z//2+6),((len(ts)+W-1)//W)*(152*z//2*1+6)))
    for i,T in enumerate(ts):
        v=S.view.copy(); p=v.load(); act={}
        for t,_,d in sorted(S.ev,key=lambda e:e[:2]):
            if t>T*25: break
            if d[0]==1: act[d[1]]=(t,d)
            if d[0]==2: act.pop(d[1],0)
        g=lambda a,b:(a+256*b)-(65536 if b>127 else 0)
        for k in sorted(act):
            t,d=act[k]; n=int(T*25)-t; fr=n//d[5] if d[4]>1 else 0
            if d[6]==1 and fr>=d[4]: continue
            fr%=d[4]; x=(g(d[7],d[8])+n*g(d[11],d[12]))//128; y=(g(d[9],d[10])+n*g(d[13],d[14]))//128
            b=max(q for q in S.pics if q<=d[3])
            for (a,c),col in spr(S.pics[b][fr]).items():
                if 0<=x+a<160 and 0<=y+c<152: p[x+a,y+c]=col
        o.paste(v.resize((160*z,152*z//2),0),(i%W*(160*z+6),i//W*(152*z//2+6)))
    o.save(f)
film([2,3.0,3.3,3.6,4.2,8.7,9.3,9.6,9.9,10.1,10.3,10.5,10.7,10.8,10.9,11.0],"/tmp/dt/pv.png",4,3); print(max(e[0] for e in S.ev)/25)
film([9.6],'/tmp/dt/pvlast.png',1,8)
