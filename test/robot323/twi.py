# twi.py seed n ram : random torpedoes in the picture, some turning and waiting; then the world stops: the wakes that stay in the two buffers must be
# the same in every frame and the same as a complete redraw; at the end the code over the start code is compared with the file (EXOS leaves it alone)
import sys,random; sys.path.insert(0,'/tmp/nv'); from film import *
from PIL import Image,ImageChops
sd,N,r=map(int,sys.argv[1:4]); R=random.Random(sd); e=game(r,'hu',9,'twi%d'%sd); noconv(e); calm(e); bad=mv=0
def torp(k,x,y,h,run): e.poke('torps+%d'%(12*k+2),0,x&255,x>>8,0,y&255,y>>8,h&255,run&255,run>>8,0); e.poke('torps+%d'%(12*k),1)
def shot(n): e.shot(n); im=Image.open(e.d+'/%s.png'%n).convert('RGB'); return im.crop((64,40,704,330))
import math
def stopw():       # page 2 must be code2 when its code is changed (a poke while a wake is copied went into the picture)
    while e.b('cur_p2')!=e.b('seg_x'): e.w(1)
for k in range(N):
    hour(e,R.choice((11,23))); clr(e); dep,z=R.choice(((4,0),(12,0),(12,1))); e.poke('sea_state',R.choice((0,0,3))); boat(e,32000,48000,0,dep,2,1,0); e.poke('peri_up',1); e.poke('zoom',z)
    if R.random()<.6 and sd<50: ship(e,0,R.choice((1,2,3)),32000+R.randrange(-300,300),48000-R.choice((300,700,1500)),64,0)
    e.w(30); quiet(e); nt=R.choice((1,1,2,4)); q=[]
    for i in range(nt):
        a=R.uniform(-.6,.6); d=R.randrange(60,900); h=R.choice((int(a*40.7),R.randrange(256))); q.append((int(32000+d*math.sin(a)),int(48000-d*math.cos(a)),h,4570-R.randrange(60,1500)))
    for i,t in enumerate(q): torp(i,*t)
    log=[]
    for _ in range(R.randrange(0,4)): c=R.choice(('Z','X','N','LEFT')); h=R.choice((4,20)); log.append((c,h)); e.key(c,h)
    e.w(R.randrange(20,120)); stopw(); sv=e.peek('sim_tick',1); e.poke('sim_tick',0xC9); e.w(60); a=[shot('a')]
    for i in range(5): e.w(3+2*(i&1)); a.append(shot('a'))
    e.poke('force_full',2); e.w(60); b=shot('b'); act=[e.b('torps+%d'%(12*i)) for i in range(4)]; (stopw(),e.poke('sim_tick',sv[0]))
    bx=[ImageChops.difference(x,b).getbbox() for x in a]
    if any(bx): bad+=1; print('DIFF',k,bx,'dep',dep,'zoom',z,q,log,act,flush=True); a[0].save('/tmp/r/twi_a%d_%d.png'%(sd,bad)); b.save('/tmp/r/twi_b%d_%d.png'%(sd,bad))
    if bad>3: break
def code(n,sym,skip): 
    f=open('/tmp/sub/build/dat/%s.bin'%n,'rb').read(); m=bytes(e.peek(sym,len(f))); return [hex(i) for i in range(len(f)) if f[i]!=m[i]]
if len(sys.argv)<5: print('changed bytes twa',code('twa',0x5C,0),'twb',code('twb','key_load',0)); print('seed',sd,'bits',k+1,'different',bad); e.p.kill()
