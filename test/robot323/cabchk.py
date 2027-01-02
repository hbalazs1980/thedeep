# cabchk.py ram lang : cabin chart: after many small redraws = drawn anew (16 ships, torpedoes, plane, 3 scales), nothing beside it
import sys; sys.path.insert(0,'/tmp/nv'); from film import *
import numpy as np, random
ram,lang=int(sys.argv[1]),sys.argv[2]; e=game(ram,lang,9,'cabc'); noconv(e); calm(e); clr(e); hour(e,11); random.seed(5); W=40 if ram>128 else 150; bad=0
def cap(): e.c('wait 1','shot f.ppm'); b=open(e.d+'/f.ppm','rb').read(); return np.frombuffer(b[-768*600*3:],np.uint8).reshape(600,768,3)[324:518:2,64+448:704:2].astype(int).sum(2)
x,y=32000,32000
for sc in range(3):
    for n in range(6):
        for k in range(16 if n%2 else 5): ship(e,k,random.choice((0+1,2,3,8)) if k<10 else 1,x+random.randint(-5000,5000)*(1 if sc<2 else 5),y+random.randint(-5000,5000)*(1 if sc<2 else 5),random.randint(0,255),random.randint(0,15)); e.poke('ships+%d'%(34*k+2),0)
        for t in range(5):
            boat(e,x+random.randint(-300,300),y+random.randint(-300,300),random.randint(0,255),4,9,3,random.randint(0,255)); e.w(W)
        boat(e,x,y,0,4,0,1); 
        for k in range(16): e.poke('ships+%d'%(34*k+10),0,0)
        P=lambda: [e.peek('ships+%d'%(34*k),9) for k in range(16)]+[e.peek('torps',48),e.peek('sub_x',5),e.peek('view_brg',2)]
        for t in range(12):                          # only when nothing moved between the two pictures
            for k in range(16): e.poke('ships+%d'%(34*k+10),0,0)
            e.w(W); p=P(); b=cap(); e.poke('map_frame',0); e.w(W+30); c=cap(); q=P(); d=int((c!=b).sum())
            if d==0 or [x[:1]+x[3:5]+x[6:8] for x in p[:16]]==[x[:1]+x[3:5]+x[6:8] for x in q[:16]] and p[16:]==q[16:]: break
        else: print('moving'); d=0
        bad+=d>0; print('scale',sc,n,'marks',e.b('mp_cnt'),'differs',d,flush=True)
    e.key('M',W*2)
e.shot('z'); print('bad',bad); e.p.kill()
