import sys,math,time
sys.path.insert(0,'/tmp/bot')
from emu import Emu, SYM
L=int(sys.argv[1]); lang=sys.argv[2] if len(sys.argv)>2 else 'hu'
import random
R=random.Random(int(sys.argv[3])); e=Emu('/tmp/tq/j%s'%sys.argv[3],lang)
_k,_h,_w=e.key,e.hold,e.w; ON=[0]; LOGK=[]
def jk(k,w=40,h=14):
    if ON[0]: _w(R.choice((0,0,1,3,7,20,R.randrange(120)))); h=R.choice((3,5,8,14,14,25,45)); w=max(4,int(w*R.choice((.2,.5,1,1,1.5)))); LOGK.append((e.t,k,h,w))
    _k(k,w,h)
def jh(k,h):
    if ON[0]: h=max(2,int(h*R.choice((.1,.3,.6,1,1,1.7,3)))); LOGK.append((e.t,'hold '+k,h))
    _h(k,h)
e.key,e.hold=jk,jh
e.boot()
# main menu item0 -> mode menu -> KIKÉPZÉS
e.key('SPACE',100)
e.w(100)
e.key('SPACE',300)
l=L
e.w(200)
if l>=5:
    for _ in range(5): e.key('DOWN',60)
    e.key('SPACE',150); l-=5
for _ in range(l): e.key('DOWN',60)
e.shot('menu')
e.key('SPACE',300)
for i in range(8):
    a=e.w16('loop_cnt'); e.w(100); b=e.w16('loop_cnt')
    if b-a>20: break
    e.shot('brief%d'%i); e.key('SPACE',150)
for _ in range(6): e.poke('tr_seen',255); e.w(30)
log=[]
def P(*a):
    s=' '.join(str(x) for x in a); print(s,flush=True); log.append(s)
def depth(): return e.b('sub_depth+1')
def ang(a): return (a+32768)%65536-32768
def setview(brg16):   # point view (periscope/bridge) at absolute bearing
    head=e.w16('sub_head'); e.c('poke %X %X %X'%(SYM['peri_rel'],(brg16-head)&255,((brg16-head)>>8)&255))
def target(types=(1,2,3,4,9)):
    best=None
    for sh in e.ships():
        if sh['type'] in types and not sh['sink'] and sh['dist']:
            if best is None or sh['dist']<best['dist']: best=sh
    return best
def lead_brg(sh):
    b=sh['brg']; vt=sh['spd']; c=sh['head']*256
    x=vt/45*math.sin((c-b)/65536*2*math.pi); x=max(-1,min(1,x))
    return (b+int(math.asin(x)/2/math.pi*65536))&65535
def dive_to(d,maxf=3000):
    for _ in range(maxf//50):
        z=depth()
        if z>=d: e.c('up 16','up 39'); return True
        e.c('down 16','down 39','wait 50')
    e.c('up 16','up 39'); return False
def surface(maxf=6000):
    for _ in range(maxf//50):
        if depth()<=5: e.c('up 0D','up 3B'); return True
        e.c('down 0D','down 3B','wait 50')
    e.c('up 0D','up 3B'); return depth()<=5
st={}
def ingame():
    a=e.w16('loop_cnt'); e.w(20); return e.w16('loop_cnt')!=a
def unstick():
    if not ingame(): e.key('ESC',100)
def brg_to(x,y):
    sx=e.w16('sub_x'); sy=e.w16('sub_y')
    return int(math.atan2(x-sx, sy-y)/2/math.pi*65536)&65535, math.hypot(x-sx,y-sy)
def steer(want):
    for _ in range(40):
        d=ang(want-e.w16('sub_head'))
        if abs(d)<400: return
        k='RIGHT' if d>0 else 'LEFT'
        e.hold(k, min(60,max(4,abs(d)//150)))
        e.w(10)
def aim_fire(sh,n):
    if not e.b('peri_up') and depth()>2: e.key('P',60)
    e.key('R',20)
    for _ in range(120):
        sh2=[x for x in e.ships() if x['i']==sh['i']][0]
        d=ang(lead_brg(sh2)-e.w16('sub_head'))
        if abs(d)<50: break
        e.hold('RIGHT' if d>0 else 'LEFT', 3 if abs(d)<300 else min(120,14+abs(d)//25)); e.w(20)
    P('fire head',e.w16('sub_head')*360/65536,'lead',lead_brg(sh2)*360/65536,'spd',e.w16('sub_spd')/256,'peri_rel',e.w16('peri_rel'))
    e.key('SPACE',250)
def lewis():
    if e.b('gs_on')!=2: e.key('J',60)
    for _ in range(30):
        st_=e.pk3('pa_st')[0]
        if st_ not in (1,2): e.w(30); continue
        setview(e.w16('pl_b16'))
        py=e.pk3('pl_y')[0]; ay=e.b('mg_ay')
        if py and abs(py-ay)>3:
            e.hold('UP' if py<ay else 'DOWN',4)
        if e.w16('pa_dist')<1500 if False else True:
            e.c('down 46','wait 10','up 46','wait 4')
def h(step):
    n=st.get(step,0); st[step]=n+1
    if n and n%3==0: unstick()
    if step==0: e.hold('LEFT',40); e.w(60)
    elif step in (1,2,5): e.key('Q',60)
    elif step in (3,4): e.key('A',60)
    elif step==6:
        for _ in range(5): e.key('T',30)
    elif step==7: e.key('T',60)
    elif step==8: e.key('H',100); e.key('H',60)
    elif step==9: e.hold('Z',30); e.hold('X',30); e.w(30)
    elif step==10: e.key('R',60)
    elif step in (11,12): e.key('B',80)
    elif step==13: e.key('TAB',150); e.key('TAB',100)
    elif step==14:
        if e.pk2('map_on')[0]: e.key('TAB',200); return
        e.key('M',80)
    elif step==15: e.key('V',150); e.key('V',100)
    elif step==16:
        if not e.b('ext_view')&2: e.key('Y',100)
        if not e.b('rad_tx'): e.key('SPACE',60)
        e.hold('Z',90); e.w(60)
    elif step==17: e.key('Y',100)
    elif step==18: e.key('U',80)
    elif step==19: e.key('P',80)
    elif step==20: e.key('E',80)
    elif step==21: e.hold('W',60); e.w(200)
    elif step==22:
        if depth()<14: e.w(100)
        else: e.hold('S',20); e.w(100)
    elif step==23: e.key('L',150); e.key('SPACE',60); e.key('L',150)
    elif step==24: dive_to(41); e.w(100)
    elif step==25: e.key('SEMI',80)
    elif step==26: e.hold('S',100); e.w(300)
    elif step==27: e.key('E',80)
    elif step==28: e.key('F',80)
    elif step==29:
        if depth()>13: e.hold('S',20); e.hold('UP',30); e.w(200)
        else: e.key('P',100)
    elif step==30: e.hold('Z',20); e.key('N',80)
    elif step in (31,48):
        sh=target()
        if sh is None: e.w(200); return
        aim_fire(sh,n)
    elif step==53:
        sh=target((9,))
        if sh is None: e.w(200); return
        if n==0:
            while e.b('salvo_n')!=2: e.key('K4',30)
        aim_fire(sh,n)
    elif step==33:
        if e.b('docked'): e.w(100); return
        if depth()>5: surface(); return
        wp=st.setdefault('wp',[(6900,61300)])
        if wp:
            want,dist=brg_to(*wp[0])
            if dist<500: wp.pop(0); return
            dist+=3000
        else: want,dist=brg_to(SYM['PORT_X'],SYM['PORT_Y'])
        P('harbour dist',int(dist),'head',e.w16('sub_head')*360//65536,'want',want*360//65536,'dmg',e.b('damage'),'ts',e.b('time_scale'),'tel',e.b('telegraph'),'t',e.t)
        e.shot('h%03d'%n)
        steer(want)
        if dist>1100:
            if e.b('telegraph')<4: e.key('Q',30)
            if dist>2500 and e.b('time_scale')<2: e.key('T',30)
            e.w(200)
        else:
            for _ in range(5):
                if e.b('time_scale'): e.key('T',30)
            if dist>2500: pass
            for _ in range(5):
                if e.b('telegraph')>2: e.key('A',30)
            e.w(100)
            if dist<800:
                for _ in range(5):
                    if e.b('telegraph')!=1: e.key('A' if e.b('telegraph')>1 else 'Q',30)
                e.w(300)
    elif step==34:
        sh=target()
        if sh is None: e.w(200); return
        if e.b('gs_on')!=1: e.key('G',60)
        setview(sh['brg']); e.c('poke %X %X %X'%(SYM['gs_rng'],sh['dist']&255,sh['dist']>>8)); e.w(5)
        e.key('SPACE',150)
    elif step==35:
        sh=target()
        if sh is None: e.w(200); return
        if e.b('gs_on')!=1: e.key('G',60)
        setview(sh['brg']); e.c('poke %X %X %X'%(SYM['gs_rng'],sh['dist']&255,sh['dist']>>8)); e.w(5)
        e.key('SPACE',150)
    elif step==36: lewis()
    elif step in (37,40):
        if e.b('gs_on'): e.key('G' if e.b('gs_on')==1 else 'J',40)
        dive_to(17); e.w(50)
    elif step in (38,41): e.w(300)
    elif step in (39,42): surface()
    elif step in (43,49): e.key('D',200); e.key('D',100)
    elif step==44: e.key('K3',200)
    elif step==45: e.key('K7',200)
    elif step==46:
        sh=target((1,2))
        if sh: setview(sh['brg'])
        e.key('K1',200)
    elif step==47: e.key('K2',200)
    elif step==50: e.key('K6',100)
    elif step==51:
        for _ in range(4): e.key('T',20)
        e.w(1000)
    elif step==52:
        sh=target((9,))
        if sh:
            if not e.b('peri_up'): e.key('P',60)
            setview(sh['brg'])
        e.w(200)
    elif step==54: dive_to(22); e.w(100)
    elif step==55:
        if depth()<16: dive_to(17)
        e.key('K5',200)
    else:
        e.w(300)
import os,random as _r
_M=_r.Random(int(os.environ.get('MS','1')))
def mess(s):
    k,c=_M.choice((('TAB','TAB'),('V','V'),('B','B'),('Y','Y'),('G','G'),('J','J'),('H','ESC'),('K','ESC'),('D','ESC'),('L','ESC'),('27','ESC'),('26','ESC'),('ESC','Z'),('P','P'),('N','N'),('TAB','V2'),('TAB','B2'),('TAB','ESC')))
    if e.b('mis_result'): return
    def Q():
        a=e.w16('loop_cnt'); e.w(25); b=e.w16('loop_cnt'); return (a!=b,e.pk2('map_on')[0],e.b('ext_view'),e.b('bino'),e.b('gs_on'),e.b('peri_up'),e.b('tr_seen'),e.b('tut_step'),e.b('time_scale'))
    for _ in range(12):
        q0=Q()
        if q0[0]: break
        e.w(60)
        if _%4==3: e.key('ESC',400)
    e.key(k,450); q1=Q()
    if c[-1]=='2': e.key(c[0],450); c=c[0]
    e.shot('ms%02d'%s); e.key(c,450); q2=Q(); e.shot('mt%02d'%s); P('   mess',s,k,c,q0,q1,q2,'' if q0[:5]==q2[:5] else '<<<<<')
ON[0]=0; cur=-1; t0=e.t; steps_t={}
tend=e.b('tut_end')
P('lesson',L+1,'steps',e.b('tut_step'),'..',tend)
while True:
    s=e.b('tut_step'); r=e.b('mis_result'); r=0 if r>3 else r
    if r: P('mis_result',r,'at frame',e.t); break
    if s!=cur:
        P('step',s,'t=',e.t,'depth',depth()); cur=s; t0=e.t
        e.shot('s%02d'%s)
        mess(s)
    if e.t-t0>14000:
        ON[0]=0; P('STUCK at step',s); st0={n:e.peek(n,2) for n in ('rad_tx','ext_view','rad_hit','tut_step','tut_end','time_scale','bino','map_on','title_mode','gs_on','view_mode','peri_rel','sub_head','sub_x','sub_y','sub_depth','sec_cond','tr_seen','tr_last','kbd_busy','klatch','mis_state','loop_cnt','cur_p2','cur_p3','peri_up') if n in SYM}
        print(st0); print([e.pc() for _ in range(5)],e.w16('loop_cnt')); e.shot('stuck'); print(LOGK[-30:]); e.w(200); print('loop',e.w16('loop_cnt')); break
    h(s)
e.w(400); e.shot('end'); e.key('SPACE',300); e.shot('after')
open(e.out+'/bot.log','w').write('\n'.join(log)+'\n')
