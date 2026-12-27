# hb.py tag diff kn : one escort hunts us for 12 game minutes: attacks (patterns), charges, damage, time in contact
import sys; sys.path.insert(0,'/tmp/nv')
from film import *
import random; DEP=int(sys.argv[4])
tag,d,kn=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]); random.seed(d*10+kn); X=32000
e=game(1024,'hu',9,'hc%s%d%d%d'%(tag,d,kn,DEP)); noconv(e); clr(e); calm(e); hour(e,12); e.poke('difficulty',d)
S=emu=e.SYM
def sh(o,n=1): return e.peek(S['ships']+o,n)
R=[]; print('skill',e.b('mis_rec+%d'%S['MR_SKILL']))
for k in range(6):
    hd=random.randrange(256); clr(e); boat(e,X,X,hd,DEP,kn,3 if kn<4 else 4); ship(e,0,3,X+1200,X+1200,224,18,st=S['ST_HUNT'], **{'o%d'%(S['SH_TX']+q):v for q,v in enumerate((X&255,X>>8,X&255,X>>8))})
    t0=e.w16('mis_elapsed'); at=ch=0; last=0; lost=None; dm=0; near=9999; t=0; hs=0; n=0
    while t<12 and t>=0:
        clean(e) if 0 else None
        e.poke('sub_depth',0,DEP); e.poke('sub_vz',0,0); e.poke('ballast',128); e.poke('sub_spd',0,kn); e.poke('battery',255,255)
        e.poke('time_scale',1); e.w(25)
        b=sh(0,34); dr=b[S['SH_DROPS']]
        if dr>last: at+=1; ch+=dr
        last=dr; dist=b[S['SH_DIST']]|b[S['SH_DIST']+1]<<8; near=min(near,dist); n+=1; hs+=b[S['SH_STATE']]==S['ST_HUNT']
        dm+=sum(100-v for v in e.peek('sec_cond',6)); clean(e)
        if e.b('mis_result') or e.b('title_mode'): print('END',e.b('mis_result')); break
        t=e.w16('mis_elapsed')-t0
        if b[0]==0: break
    R.append((at,ch,near,dm,round(100*hs/max(n,1))))
print(tag,'diff',d,'kn',kn,'att/charges/nearest/damage/hunt%',R); e.p.kill()
