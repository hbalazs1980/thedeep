# brk.py ram lang mission difficulty seed [naive] : a breakthrough played with the real keys only, by what the player can see
# (contacts that are seen or heard, the radio, the gauges), from the start to the berth.  naive: on the surface all the way
import sys,math,os; sys.path.insert(0,'/tmp/dt'); from nlib2 import *
ram,lang,mn,df,seed=int(sys.argv[1]),sys.argv[2],int(sys.argv[3]),int(sys.argv[4]),int(sys.argv[5]); naive='naive' in sys.argv
e=game(ram,lang,mn-1,'b%d_%d_%d%s%s'%(mn,df,seed,'n'*naive,os.environ.get('NIGHT',''))); e.poke('difficulty',df); e.poke('rnd_state',(seed*37+5)&255,(seed*91+7)&255); K=0
[e.poke('ships+%d'%(34*k),0) for k in range(10)]; e.poke('conv_wait',2,0)     # the patrol again, by this difficulty and seed
PX,PY=e.SYM['PORT_X'],e.SYM['PORT_Y']; ang=lambda a:(a+32768)%65536-32768; ev=[]; dm=0; last=b''; au=-1; mnd=99999; sub=0; down=False; tq=0; lim=None
def T(): return e.w16('mis_elapsed')
def tap(k,c,w):           # the telegraph, time warp
    for _ in range(6):
        v=e.b(c)
        if v==w: return
        e.key(('Q' if v<w else 'A') if c=='telegraph' else ('T' if v<w else '2E'),14,8)
def steer(x,y):
    w=int(math.atan2(x-e.w16('sub_x'),e.w16('sub_y')-y)/2/math.pi*65536)&65535
    for _ in range(14):
        q=ang(w-e.w16('sub_head'))
        if abs(q)<700: break
        if e.b('time_scale')>1: tap('T','time_scale',1)
        e.hold('RIGHT' if q>0 else 'LEFT',min(50,max(4,abs(q)//200))); e.w(6)
def trim(d):              # tanks at the red mark, planes for the depth
    if e.b('time_scale')>1: tap('T','time_scale',1)
    for _ in range(60):
        z=e.b('sub_depth+1'); b=e.b('ballast')
        if e.b('mis_result'): return
        if z<d-14: e.c('down 16','down 39','wait 20','up 16','up 39')
        elif z>d+10: e.c('down 0D','down 3B','wait 14','up 0D','up 3B')
        elif b>134: e.hold('S',max(2,(b-128)//4)); e.w(4)
        elif b<122: e.hold('W',max(2,(128-b)//4)); e.w(4)
        elif z<d-5: e.hold('DOWN',20)
        elif z>d+4: e.hold('UP',20)
        else: break
def surf():
    for _ in range(60):
        if e.b('sub_depth+1')<6 or e.b('mis_result'): break
        e.c('down 0D','down 3B','wait 30','up 0D','up 3B')
    if e.b('engine')==0: e.key('E',20)
res=None; NG=os.environ.get('NIGHT')     # NIGHT=1: wait for the night too
ph=0; WX=(25500,56700); GX=(17000,62500)
for i in range(4000):
    if e.b('mis_result') or e.b('title_mode'): break
    x,y=e.w16('sub_x'),e.w16('sub_y'); s=e.peek('ships',340); z=e.b('sub_depth+1'); fl=e.b('floor_d'); d=e.b('damage'); home=math.hypot(PX-x,PY-y)
    S=[(s[34*k+1],math.hypot((s[34*k+3]|s[34*k+4]<<8)-x,(s[34*k+6]|s[34*k+7]<<8)-y),s[34*k+19]) for k in range(10) if s[34*k] in (3,4)]
    near=min([q[1] for q in S] or [99999]); mnd=min(mnd,near); heard=min([q[1] for q in S if q[2]] or [99999]); hunt=any(q[0]==1 for q in S)
    m=log(e)[1] if 'log' in globals() else bytes(e.peek('rl_buf',36)[2:]).split(b'\0')[0]
    if m!=last:
        last=m; t=m.decode('latin1','replace')
        if 'DIVE' in t or 'LJ!' in t: au=T()+25
        ev.append((T(),t[:34]))
    if d!=dm: ev.append((T(),'DMG %d>%d z%d/%d %d,%d near %d %s'%(dm,d,z,fl,x//100,y//100,near,'hunted' if hunt else ''))); dm=d
    plane=T()<au; night=e.b('clk_hour')>=20 or e.b('clk_hour')<5
    if naive: want=4
    elif heard<9500 or hunt or (down and heard<11000): want=88
    elif plane: want=30
    elif 9000<x<24000 and home>6500: want=60            # the destroyers' waters
    else: want=4
    want=min(want,fl-22) if want>4 else 4
    if want<14: want=4
    if ph==1: want=min(60,fl-22)
    elif ph==2: want=min(88,fl-22)
    elif ph==3 and x>9000: want=min(60,fl-22)
    down=want>4; sub+=down
    if down and (abs(z-want)>9 or z>fl-14): trim(want)
    elif down and abs(e.b('ballast')-128)>8: trim(want)
    if not down and z>5: surf()
    if not down and e.b('engine')==0: e.key('E',20)
    X,Y=(PX,PY) if x<7600 else (6900,61300)
    if x>30000 and not naive: X,Y=26000,57500
    if x>24000 and ph==0 and not naive: X,Y=WX
    if ph==0 and math.hypot(WX[0]-x,WX[1]-y)<1500: ph=1; ev.append((T(),'waiting')); t1=T(); mh=99999; got=False
    if ph==1:                                            # lie still and listen until they have gone by
        X,Y=x+math.sin(e.w16('sub_head')/65536*6.2832)*900,y-math.cos(e.w16('sub_head')/65536*6.2832)*900
        if heard<9000: got=True
        if NG and not night and T()-t1<700: pass
        elif (got and heard>mh+900 and heard>5000) or T()-t1>(700 if NG else 150): ph=2; ev.append((T(),'go, heard %d'%heard))
        mh=min(mh,heard) if heard<99999 else mh
    if ph==2:
        X,Y=GX
        if math.hypot(GX[0]-x,GX[1]-y)<1500: ph=3
    steer(max(600,min(64000,X)),max(600,min(64000,Y)))
    if d>25 and not e.b('rp_on') and near>12000 and not plane: e.key('K6',20); ev.append((T(),'repair'))
    close=heard<4000 and down
    tap('Q','telegraph',1 if ph==1 else 4 if ph==2 and heard>4500 else (2 if close or heard<7000 or hunt else 3) if down else 4 if home>1100 else 3 if home>700 else 2)
    tap('T','time_scale',1 if home<3000 else 1 if plane or hunt else 2 if (heard<12000 or hunt) else 4 if home>9000 else 3)
    e.w(50 if home>3000 else 40)
    if i%40==0: K+=1; ev.append((T(),'at %d,%d z%d clk%02d bat %d ox %d near %d'%(x//100,y//100,z,e.b('clk_hour'),e.peek('battery',2)[1],e.peek('oxygen',2)[1],near//100)))
r=e.b('mis_result'); A=[]; shot(e,A); A[0].save('/tmp/r/brk_%d_%d_%d%s.png'%(mn,df,seed,'n'*naive))
if '-v' in sys.argv or r!=1: print(*ev,sep='\n')
print({1:'HOME',2:'TIME',3:'LOST',0:'STOPPED'}.get(r,r),'mission',mn,'diff',df,'seed',seed,'naive' if naive else '','t',T(),'damage',e.b('damage'),'nearest',int(mnd),'dived',sub,'of',i); e.p.kill()
