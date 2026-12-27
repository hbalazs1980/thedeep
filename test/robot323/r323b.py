# r323b.py part lang : bow rise, oil trail, dead reckoning of BUILD 323 in the running game, with pictures
import sys; sys.path.insert(0,'/tmp/nv')
from film import *
part=sys.argv[1]; lang=sys.argv[2] if len(sys.argv)>2 else 'hu'; X=32000; S=[]
e=game(1024,lang,9,'b'+part); noconv(e); clr(e); calm(e); hour(e,12)
def dep(): return e.w16('sub_depth')/256
if part=='bow':
    for d,sw in ((1,32),(1,0)):
        e.poke('bow_sw',sw); boat(e,X,X,0,12,2,1); e.poke('peri_up',1); e.poke('ballast',128); e.key('P',60) if 0 else None; e.w(100); D=[dep()]
        for i in range(4): e.key('SPACE',8); e.w(50); D.append(round(dep(),1)); 
        shot(e,S)
        for i in range(12): e.w(50); D.append(round(dep(),1))
        print('bow',sw,D,'trim',e.b('trim_t'),log(e))
if part=='oil':
    e.poke('oil_sw',8); boat(e,X,X,64,30,3,1); e.poke('sec_cond+3',40); e.w(120); shot(e,S); print('oil_on',e.b('oil_on'),log(e))
    e.key('V',60); 
    for i in range(3): quiet(e); e.w(37); shot(e,S)
    e.poke('sec_cond+3',60); e.w(120); shot(e,S); print('oil_on',e.b('oil_on'),log(e))
if part=='dr':
    e.poke('dr_sw',16); sg=lambda n:(lambda v:v-65536 if v>32767 else v)(e.w16(n)); boat(e,X,X,64,30,3,1); P=[]
    for i in range(12):
        t0=e.w16('mis_elapsed')
        while e.w16('mis_elapsed')<t0+30:
            boat(e,X,X,64,30,4,1); e.poke('time_scale',3); e.w(25)
        P.append((e.w16('mis_elapsed'),sg('dr_x'),sg('dr_y')))
    e.poke('time_scale',0); print(P)
    e.key('TAB',150); shot(e,S); e.key('TAB',60)
    e.poke('dr_x',0x70,0x17); e.poke('dr_y',0x60,0xF0); ship(e,0,1,X+3000,X-2000,64,5); e.key('TAB',150); shot(e,S)
    e.key('TAB',60); e.key('N',60) ; shot(e,S)
    boat(e,X,X,0,3,0,1); e.poke('ballast',0); e.w(20)
    t0=e.w16('mis_elapsed')
    for i in range(400):
        if e.b('dr_n')>=3: break
        e.w(25)
    print('fix after',e.w16('mis_elapsed')-t0,'min',sg('dr_x'),sg('dr_y'),log(e)); shot(e,S); e.key('TAB',150); shot(e,S)
shots(S,'/tmp/r/r323%s_%s.png'%(part,lang)); e.p.kill()
