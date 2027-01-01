import os,sys,math,time
sys.path.insert(0,'/tmp/bot')
from emu import Emu, SYM
L=int(sys.argv[1]); lang=sys.argv[2] if len(sys.argv)>2 else 'hu'
ram=int(sys.argv[3]) if len(sys.argv)>3 else None
e=Emu('/tmp/tq/n%d_%s_%s_%s'%(L+1,lang,ram,os.environ.get('MS')),lang,ram)
if ram==128:   # slower loading: wait, set the language directly
    e.c('wait 700','type              load "file:thedeep.com"|','wait 3000'); e.key('SPACE',1100); e.poke('dc_seg',0)
    e.poke('lang',1 if lang=='en' else 0); e.w(100)
else: e.boot()
# main menu item0 -> mode menu -> KIKÉPZÉS
e.key('SPACE',500 if ram==128 else 100)
e.w(100)
e.key('SPACE',300)
e.w(600 if ram==128 else 200)
l=L%5
for p in range(L//5):
    d=5
    for _ in range(d): e.key('DOWN',40)
    e.key('SPACE',400 if ram==128 else 120)
    if p<L//5: pass
    # the new page starts on its first line
for _ in range(l): e.key('DOWN',40)
e.shot('menu')
e.key('SPACE',900 if ram==128 else 300)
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
import emu as _em
_em.K['8']='28'; _em.K['9']='2A'; _em.K['0']='2C'
def aim_fire(sh,n):
    if not e.b('peri_up') and depth()>2: e.key('P',60)
    e.key('R',20)
    for _ in range(120):
        sh2=[x for x in e.ships() if x['i']==sh['i']][0]
        d=ang(lead_brg(sh2)-e.w16('sub_head'))
        if abs(d)<150: break
        e.hold('RIGHT' if d>0 else 'LEFT', 3 if abs(d)<300 else min(120,14+abs(d)//25)); e.w(20)
    P('  fire head',e.w16('sub_head')*360/65536,'lead',lead_brg(sh2)*360/65536,'spd',e.w16('sub_spd')/256,'peri_rel',e.w16('peri_rel'))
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

def view_to(sh):
    setview(sh['brg']); e.w(20)
def h(step):
    n=st.get(step,0); st[step]=n+1
    if n and n%5==0: unstick()
    if e.pk2('map_on')[0]: e.key('TAB',150)
    s0=e.ships()[0]
    if L+1==11:
        P('  esc',step,'d',depth(),'fl',e.b('floor_d'),'dist',s0['dist'],'st',s0['state'],'dmg',e.b('damage'),'bt',e.b('bt_on'),'lost',e.peek(SYM['ships']+28)[0]) if n%4==0 else 0
        if step==0: view_to(s0); e.w(60)
        elif step==1: e.key('A',60)
        elif step==2: dive_to(81,4000)
        elif step==3: e.hold('LEFT',150); e.w(100)
        elif step==4:
            if n%10==0: e.key('K5',100)
            e.w(200)
        elif step==5:
            if e.b('telegraph')!=1: e.key('A' if e.b('telegraph')>1 else 'Q',40)
            else: e.hold('W',60); e.w(100)
        elif step==6:
            if e.b('time_scale')<2: e.key('T',30)
            e.w(300)
    elif L+1==12:
        if step==0:
            if not e.b('peri_up'): e.key('P',60)
            view_to(s0); e.w(60)
        elif step==1:
            if e.b('td_f')==0: e.key('8',60); e.shot('d1')
            e.key('8',60)
        elif step==2:
            P('  truth ang',((s0['brg']+32768-s0['head']*256)&65535)*360/65536,'dist',s0['dist'],'spd',s0['spd'],'td',e.peek('td_ty',4)); e.shot('d2'); e.key('8',60)
        elif step==3:
            w=round(s0['dist']/100); e.poke('td_rg',w&254); e.w(20); e.shot('d3'); e.key('8',60)
        elif step==4: e.shot('d4'); e.key('8',60)
        elif step in (5,6):
            e.shot('lead%d'%step) if n==0 else 0; e.key('R',30)
            aim_fire(s0,n); e.shot('d5_%d'%n); P('  dist',e.ships()[0]['dist'],'rec',e.peek('td_r',7))
        else: e.w(200)
    elif L+1==13:
        if step in (0,): e.key('TAB',450); e.shot('m0'); e.key('TAB',250)
        elif step==1:
            if e.b('time_scale')<2: e.key('T',30)
            e.w(100)
        elif step==2: P('  conv',s0['type'],s0['dist'],s0['seen'],s0['brg']*360/65536); view_to(s0) if s0['type'] else 0; e.w(100)
        elif step==3: e.key('K1',150)
        elif step==4:
            if e.b('time_scale')<2: e.key('T',30)
            e.w(100); P('  dist',s0['dist'],e.peek('ships+%d'%(14*34+1),4)) if n%5==0 else 0
        elif step==5: dive_to(17); e.w(300)
        else: e.w(200)
    elif L+1==14:
        P('  tg',e.b('tg_n'),e.w16('tg_d'),'hits',e.peek('tg_h',4),'ms',e.b('tg_ms'),'dmg',e.b('damage'),'d',depth(),'clk',e.b('clk_hour'),e.b('clk_min')) if n%5==0 else 0
        if step==0: e.key('TAB',450); e.shot('m0'); e.key('TAB',250)
        elif step==1: setview(0); e.w(100)
        elif step in (2,3):
            if e.b('gs_on')!=1: e.key('G',60)
            tb,d=brg_to(59*256,13*256); setview(tb); d=e.w16('tg_d'); e.poke('gs_rng',d&255,d>>8); e.w(5)
            e.key('SPACE',150)
            if n%4==1: e.shot('g%d_%02d'%(step,n))
        elif step==4:
            if e.b('gs_on'): e.key('G',60)
            dive_to(17)
    elif L+1==15:
        P('  map',step,'aid',e.b('aid_map'),'dist',s0['dist'],'seen',s0['seen'],'vis',e.w16('cur_vis'),'fog',e.b('fog'),'xy',s0['x']-e.w16('sub_x'),s0['y']-e.w16('sub_y'))
        if step in (0,1,3): e.key('TAB',450); e.shot('m%d'%step); e.key('TAB',250)
        elif step==2:
            P('  dist',s0['dist'],s0['seen'],s0['spd']) if n%4==0 else 0
            if e.b('time_scale')<2: e.key('T',30)
            e.w(100)
        else: e.w(200)
    elif L+1==16:
        if step==0:
            if e.b('salvo_n')!=1: e.key('K4',40)
            else: e.key('SPACE',300)
            P('  trim',e.b('trim_t'),depth())
        elif step==1:
            P('  trim',e.b('trim_t'),depth(),e.b('ballast')); e.w(100)
            if e.b('trim_t')==0 and depth()<11: e.hold('DOWN',40)
        elif step==2: P('  hold',depth(),e.b('ballast')); e.w(100)
        else: e.w(200)
    elif L+1==17:
        P('  sec',e.peek('sec_cond',6),'oil',e.b('oil_on'),depth()) if n%4==0 else 0
        if step==0: w=600 if ram==128 else 200; e.key('D',w); e.shot('d'); e.key('D',w)
        elif step==1:
            if depth()<15: dive_to(20); e.hold('S',50); e.hold('UP',60); return
            if e.b('ext_view')!=1: e.key('V',60)
            e.w(200); e.shot('ext%d'%n)
        elif step==2: e.key('K6',100)
        elif step==3:
            if e.b('time_scale')<3: e.key('T',30)
            e.w(200)
        else: e.w(200)
    elif L+1==18:
        P('  torps',[e.peek(SYM['torps']+12*i,12)[0:1]+e.peek(SYM['torps']+12*i+11) for i in range(4)],'dist',s0['dist'],'sink',s0['sink'],'rec',e.peek('th_rec',15)) if n%2==0 else 0
        if step in (0,2,4):
            if step==4 and e.b('salvo_n')!=1: e.key('K4',40)
            if not s0['type']: e.w(100); return
            if step==0: view_to(s0); e.shot('aim')
            aim_fire(s0,n)
        elif step==1: e.w(400); e.key('TAB',450); e.shot('m'); e.key('TAB',250)
        elif step==3:
            e.w(400)
            if n%8==7: aim_fire(s0,n)
        else: e.w(200)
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
n_sh={}; cur=-1; t0=e.t; steps_t={}
tend=e.b('tut_end')
P('lesson',L+1,'steps',e.b('tut_step'),'..',tend)
while True:
    s=e.b('tut_step'); r=e.b('mis_result'); r=0 if r>3 else r
    if r: P('mis_result',r,'at frame',e.t); break
    if s!=cur:
        mess(s)
        P('step',s,'t=',e.t,'depth',depth()); cur=s; t0=e.t
        e.shot('s%02d'%s)
    if e.t-t0>(20000):
        P('STUCK at step',s); e.shot('stuck%02d'%s); break
    if n_sh.get(s,0)<2:
        x=(e.t-t0)//150
        if x>=n_sh.get(s,0): n_sh[s]=n_sh.get(s,0)+1; e.shot('t%02d_%d'%(s,x))
    h(s)
e.w(400); e.shot('end'); e.key('SPACE',300); e.shot('after')
open(e.out+'/bot.log','w').write('\n'.join(log)+'\n')
