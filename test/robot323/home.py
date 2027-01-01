# home.py ram lang mission.. : a career mission from the start to the debriefing: real torpedoes at ships we are put beside,
# the way home from 9 km steered with the real keys, docking, all end pages, career file moved on
import sys,math; sys.path.insert(0,'/tmp/dt'); from nlib2 import *
ram,lang=int(sys.argv[1]),sys.argv[2]; T=['TONS','TANK','DEST','RECON','RUN','FLEET','LAND','RESC','SUB']
def sh(e,k): r=e.peek('ships+%d'%(34*k),34); return dict(k=k,t=r[0],st=r[1],x=r[3]|r[4]<<8,y=r[6]|r[7]<<8,h=r[8],v=(r[10]|r[11]<<8)/256,sink=r[12],d=r[20]|r[21]<<8)
def scale(e,n): e.poke('time_scale',n)
def go(mn):
    for t in range(3):
        try: e=game(ram,lang,mn-1,'h%d'%mn); break
        except RuntimeError as x: err=x
    else: return 'NOSTART %s'%err
    W=e.W; S=e.SYM; A=[]; rec=e.peek('mis_rec',16); ty=rec[0]; note=[]
    px,py=rec[8]*256,rec[9]*256
    def put(x,y,h,d): pos(e,int(x)&65535,int(y)&65535); h=int(h*65536/360)&65535; e.poke('sub_head',h&255,h>>8); e.poke('sub_depth',0,d); e.poke('sub_spd',0,0); e.poke('telegraph',1); e.poke('sub_vz',0,0); e.poke('ballast',0 if d<6 else 128); clean(e)
    def over(): return e.b('mis_result') or e.b('title_mode')
    fired=0
    if ty!=4:
        put(px,py,90,12 if ty<6 or ty==8 else 4); e.w(60)
        if e.w16('conv_wait')>3: e.poke('conv_wait',2,0)
        e.w(200)
    if ty in (0,1,2,5,8):
        want={0:(1,2),5:(1,2),1:(2,),2:(3,4),8:(9,)}[ty]
        for i in range(90):
            if e.b('mis_state') or over(): break
            L=[s for s in (sh(e,k) for k in range(16)) if s['t'] in want and s['st']!=2 and not s['sink']]
            if not L:
                clean(e); e.poke('sub_depth',0,12)
                for q in range(10): e.poke('ships+%d'%(34*q),0)
                if e.w16('conv_wait')>3 and not any(sh(e,k)['t'] for k in range(10)): e.poke('conv_wait',2,0)
                scale(e,3); e.w(60); scale(e,0); continue
            s=L[0]; k=s['k']
            if ty==8: e.poke('ships+%d'%(34*k+28),0); e.poke('ships+%d'%(34*k+1),0)
            s=sh(e,k); a=s['h']/256*2*math.pi; R=700; f=s['v']/45*R; fx,fy=math.sin(a),-math.cos(a)
            ok=0
            for side in (1,-1):
                X=s['x']+fx*f-fy*R*side; Y=s['y']+fy*f+fx*R*side
                if 500<X<65000 and 500<Y<65000: ok=1; break
            hd=math.degrees(math.atan2(s['x']+fx*f-X,-(s['y']+fy*f-Y)))%360
            put(X,Y,hd,12); e.poke('reserve',4); e.poke('tubes',255,255,255,255); scale(e,0); e.w(6); e.key('SPACE',20); fired+=1; scale(e,1)
            for _ in range(16):
                e.w(25); clean(e); e.poke('sub_depth',0,12); q=sh(e,k)
                if q['sink'] or q['st']==2 or not q['t'] or over(): break
            scale(e,0)
            if i==60 and ty in (0,5): note.append('tonnage helped'); g=rec[1]*10; e.poke('score_t' if ty==0 else 'team_t',g&255,g>>8)
    elif ty==3:
        for i in range(120):
            if e.b('mis_state') or over(): break
            L=[s for s in (sh(e,k) for k in range(10)) if s['t'] in (1,2)]
            if not L: 
                if e.w16('conv_wait')>3: e.poke('conv_wait',2,0)
                e.w(50); continue
            s=L[0]; put(s['x'] if 6000<s['y']<60000 else s['x'],s['y']+(4000 if s['y']<32000 else -4000),0,30); scale(e,2); e.w(30)
        scale(e,0)
    elif ty in (6,7):
        pt=[i for i in range(1)]; 
        e.poke('clk_hour',0); e.key('H',W); shot(e,A); e.w(400 if ram==128 else 0); e.key('H',W+(600 if ram==128 else 0))
        for _ in range(6):
            a=e.w16('loop_cnt'); e.w(120)
            if e.w16('loop_cnt')!=a: break
            e.key('ESC',700)
        # the point: from the chart mark routine's table sp_tab (code2)
        g=rec[1]; 
        r=e.peek('sp_tab',4*(g+1))[4*g:]; x,y=r[0]*256+128,r[1]*256+128; note.append('point %d %d %02x %d'%(x,y,r[2],r[3]))
        for i in range(150 if ram>128 else 400):
            if e.b('mis_state') or over(): break
            for k in range(16): e.poke('ships+%d'%(34*k),0)
            put(x,y,0,4); i%40==0 and ram==128 and print('   land',i,e.w16('mis_elapsed'),e.w16('loop_cnt'),e.b('time_scale')); e.poke('clk_hour',1); scale(e,2); e.w(25)
        scale(e,0); fired=0
    return e,A,note,ty,fired
def steer_home(e,A,note):
    K='/'; X,Y=e.SYM['PORT_X'],e.SYM['PORT_Y']
    def brg(x,y): sx,sy=e.w16('sub_x'),e.w16('sub_y'); return int(math.atan2(x-sx,sy-y)/2/math.pi*65536)&65535,math.hypot(x-sx,y-sy)
    ang=lambda a:(a+32768)%65536-32768
    last=None; dm=0
    for i in range(420):
        m=e.peek('rl_buf',40) if 'rl_buf' in e.SYM else None; d0=e.b('damage')
        if d0!=dm or e.b('air_st' if 'air_st' in e.SYM else 'damage')!=last: last=e.b('air_st' if 'air_st' in e.SYM else 'damage'); print('   way',i,'dmg',dm,'->',d0,'air',last,'sec',e.peek('sec_cond',6),'pos',e.w16('sub_x'),e.w16('sub_y'),'dep',e.b('sub_depth+1'),'fl',e.b('floor_d'),'clk',e.b('clk_hour'),e.b('clk_min'),'ts',e.b('time_scale')); dm=d0
        if e.b('mis_result') or e.b('title_mode'): return i
        if e.b('sub_depth+1')>5: e.hold('S',60); e.w(60); continue
        w,d=brg(X,Y)
        x=e.w16('sub_x')
        if x>7600: w,d2=brg(6900,61300)
        for _ in range(12):
            q=ang(w-e.w16('sub_head'))
            if abs(q)<500: break
            e.hold('RIGHT' if q>0 else 'LEFT',min(60,max(4,abs(q)//150))); e.w(8)
        tel=4 if d>1100 else 3 if d>700 else 2
        for _ in range(4):
            c=e.b('telegraph')
            if c==tel: break
            e.key('Q' if c<tel else 'A',16)
        ts=3 if d>3000 else 1 if d>600 else 1
        for _ in range(6):
            c=e.b('time_scale')
            if c==ts: break
            e.key('T' if c<ts else '2E',16)
        e.w(60)
    return None
if __name__=='__main__':
  for mn in map(int,sys.argv[3:]):
    r=go(mn)
    if isinstance(r,str): print(mn,r,flush=True); continue
    e,A,note,ty,fired=r; W=e.W; st=e.b('mis_state'); res=e.b('mis_result'); msg=[]
    shot(e,A)
    if ty!=4 and not st: print('XX',mn,T[ty],'objective not done','res',res,'fired',fired,'kills',e.peek('kills',10),'score',e.w16('score_t'),[sh(e,k)['t'] for k in range(16)],flush=True); shots(A,'/tmp/dt/hm_%02d.png'%mn); e.p.kill(); continue
    for k in range(16):
        if ty!=4: e.poke('ships+%d'%(34*k),0)
    pos(e,13000,58500); e.poke('sub_depth',0,4); e.poke('ballast',0); clean(e); e.poke('mis_elapsed',100,0); e.w(30)
    n=steer_home(e,A,note); res=e.b('mis_result'); P=(e.w16('sub_x'),e.w16('sub_y'),e.b('telegraph'),e.w16('sub_spd')/256,e.b('docked'))
    if res!=1: shot(e,A); print('XX',mn,T[ty],'not home',res,P,n,flush=True); shots(A,'/tmp/dt/hm_%02d.png'%mn); e.p.kill(); continue
    e.w(900)
    for i in range(24):
        if e.b('title_mode') : break
        shot(e,A); e.key('SPACE',450+W)
    e.w(500); shot(e,A); c=open(e.d+'/thedeep.car','rb').read(); L=open(e.d+'/thedeep.log','rb').read()
    print('ok' if c[0]==mn else 'XX',mn,T[ty],lang,'fired',fired,'dock loops',n,'car',c[0],'log',list(L[12+4*(mn-1):16+4*(mn-1)]),'pages',i,note,flush=True); shots(A,'/tmp/dt/hm_%02d.png'%mn); e.p.kill()
