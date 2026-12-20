# 2026-12-20 manual chapter "Chart marks": scene A = every ship / torpedo / plane mark
# around our boat near minefield 1 (free patrol), TAB chart X4 + cabin chart 12 km.
# run: python3 test/doc/gen59.py hu|en  -> /tmp/c59_<l>/{tab,tab1,cab}.png
import sys; sys.path.insert(0,'/tmp/bot'); from emu import Emu
lang=sys.argv[1]
e=Emu('/tmp/c59_'+lang,lang); e.boot()
e.key('SPACE',60); e.key('DOWN'); e.key('SPACE',60)
for v in (1,1,0,2,0,0,0,0):
    for _ in range(v): e.key('SPACE',30)
    e.key('DOWN',30)
e.key('SPACE',400)
for i in range(8):
    a=e.w16('loop_cnt'); e.w(100); b=e.w16('loop_cnt')
    if b-a>20: break
    e.key('SPACE',150)
for _ in range(6): e.poke('tr_seen',255); e.w(30)
e.w(200)
SX,SY=24000,18000
def place():
    e.poke('sub_x',SX&255,SX>>8); e.poke('sub_y',SY&255,SY>>8)
    e.poke('sub_head+1',0x20)
    L=[(1,0,2200,-3000),(2,0,3600,-3400),(1,0,800,-3900),(3,0,-600,-4600),(4,0,-1800,-1300),
       (5,0,-4200,2600),(6,0,-5200,4200),(8,0,4600,3000),(1,2,3000,-1200)]
    for i in range(16):
        if i<len(L):
            t,st,dx,dy=L[i]; x=SX+dx; y=SY+dy
            r=[t,st,0,x&255,x>>8,0,y&255,y>>8,0,0,0,0,0]
            e.poke('ships+%d'%(i*34),*r); e.poke('ships+%d'%(i*34+19),1)
            e.poke('ships+%d'%(i*34+32),3)
            if st==2: e.poke('ships+%d'%(i*34+12),10)
        else: e.poke('ships+%d'%(i*34),0)
    # torpedoes: ours NE of the boat, an enemy one coming from the SW
    x,y=SX+1700,SY-1500; e.poke('torps',1,0,0,x&255,x>>8,0,y&255,y>>8,0x20,0,0x10,0)
    x,y=SX-2600,SY+1700; e.poke('torps+12',1,0,0,x&255,x>>8,0,y&255,y>>8,0x30,0,0x10,0x80)
    from emu import SYM
    a=e.b('seg_y')*0x4000+SYM['pa_st']-0x8000       # airc (code3 page): physical write
    x,y=SX-3000,SY-1800                               # a plane flying away west, spotted
    e.c('pokep %X 3 1 0 3C 0 0 0 0 C0 0 0 %X %X %X %X'%(a,x&255,x>>8,y&255,y>>8))
place(); e.w(60); place(); e.w(30)
print('scale',e.b('map_scale'))
place(); e.w(150); e.shot('cab'); print('aircab',e.pk2('air_st',6))
e.key('TAB',150); e.key('N',100); e.key('N',100); place(); e.w(150); e.shot('tab')
print(e.ships()[:10]); print('torps',e.peek('torps',24)); print('air',e.pk2('air_st',6),e.pk3('pa_st',18))
e.poke('aid_map',0); place(); e.w(150); e.shot('taboff'); e.poke('aid_map',1)

# scene B: career mission 1 at the Malta dock: harbour + distance label, land shading, patrol point

e2=Emu('/tmp/c59b_'+lang,lang); e2.boot()
e2.key('SPACE',60)
for _ in range(3): e2.key('DOWN',30)
e2.key('SPACE',100); e2.key('SPACE',150)
for _ in range(3): e2.key('A',20)
e2.key('ENTER',300)
for i in range(5): e2.key('SPACE',250)
for _ in range(6): e2.poke('tr_seen',255); e2.w(30)
e2.w(300); e2.shot('bridge')
e2.key('TAB',200); e2.w(150); e2.shot('x1')
e2.key('N',100); e2.w(150); e2.shot('x2')
e2.key('N',100); e2.w(150); e2.shot('x4')
e2.key('N',100); e2.w(150); e2.shot('x8')
