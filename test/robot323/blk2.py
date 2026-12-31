# blk.py ram diff mode : mission 8 (THROUGH THE BLOCKADE): mode watch = the patrol while we lie deep far away;
# south / direct / coast = our way on the surface, does anybody find us?  (steered here, the game does the rest)
import sys,math; sys.path.insert(0,'/tmp/nv')
from film import *
ram,df,mode=int(sys.argv[1]),int(sys.argv[2]),sys.argv[3]; seed=int(sys.argv[4]) if len(sys.argv)>4 else 0
e=game(ram,'hu',7,'blk%d%s%d'%(df,mode,seed)); e.poke('difficulty',df); e.w(40); [e.poke('ships+%d'%(34*k),0) for k in range(10)]; e.poke('conv_obj',*[0]*8); e.poke('conv_wait',2,0); e.poke('rnd_state',seed*37+5&255,seed*91+7&255); 0
0 if 'N' not in mode else hour(e,20); hist=[]; T0=None; ev=[]; seen=0; last=''
def W(l,o=0): v=e.peek(l,o+2); return v[o]|v[o+1]<<8
def clk(): return e.b('clk_hour')*60+e.b('clk_min')
WP={'south':[(60500,49500),(57000,52600),(49500,53000),(6500,59500)],'direct':[(6500,59500)],'coast':[(12000,8000),(9000,44000),(6500,59500)]}.get(mode.rstrip('DN'),[(60000,6000)])
dive_=lambda: dn
DEP=sys.argv[5] if len(sys.argv)>5 else 90; TEL=sys.argv[6] if len(sys.argv)>6 else 1; dn=0; sub=0; mn=9e9; bat=0; wp=0; t0=clk(); dm=0; hunt=0
for i in range(640):
    e.poke('time_scale',5); e.w(40)
    x,y=e.w16('sub_x'),e.w16('sub_y'); s=e.peek('ships',34*10); T=(clk()-t0)%1440
    S=[(s[34*k],s[34*k+1],s[34*k+3]|s[34*k+4]<<8,s[34*k+6]|s[34*k+7]<<8) for k in range(10) if s[34*k]]; c=e.peek('conv_obj',8)
    if mode=='watch':
        e.poke('sub_x',0,235); e.poke('sub_y',0,20); e.poke('sub_spd',0,0); e.poke('telegraph',1); clean(e)
    else:
        if wp<len(WP)-1 and math.hypot(WP[wp][0]-x,WP[wp][1]-y)<900: wp+=1
        if math.hypot(4096-x,60928-y)<4600: ev.append((T,'ARRIVED')); break
        h=int(math.degrees(math.atan2(WP[wp][0]-x,-(WP[wp][1]-y)))%360*256/360); e.poke('sub_head',0,h); 
        near=min([math.hypot(q[2]-x,q[3]-y) for q in S if q[0] in (3,4)] or [9e9]); air=mode[-1]=='D' and T<globals().get('au',0); dive=mode[-1]=='D' and (air or near<9500 or (dn and near<10500)); dn=dive
        npl=globals().get('npl',0)+(1 if air else 0)
        bat=e.w16('battery'); sub+=bool(dive); e.poke('sub_depth',0,int(DEP) if near<9500 and dive else 20 if dive else 4); e.poke('telegraph',(int(TEL) if near<9500 else 2) if dive else 4); e.poke('sub_vz',0,0); e.poke('ballast',128 if dive else 0); e.poke('elec',1 if dive else 0) if 'elec' in e.SYM else 0; mn=min(mn,near)
    dd=e.b('damage')
    if mode!='watch' and dd!=dm: ev.append((T,'DMG',dd,'dep',e.peek('sub_depth',2)[1],x//100,y//100,int(near)));
    dm=dd
    0 if dive_() else (e.poke('battery',255,200) if mode!='watch' and 9<e.w16('battery')<40000 else 0)
    H=sum(1 for q in S if q[1]==1 or q[1]==2); st=max([q[1] for q in S],default=0)
    m=log(e)
    if m[1]!=last: last=m[1]; au=T+25 if b'MER' in bytes(m[1]) and b'LJ!' in bytes(m[1]) else globals().get('au',0); ev.append(0) if b'ROMBOL' in bytes(m[1]) else ev.append((T,bytes(m[1]).decode('latin1','replace')[:36]))
    if i%8==0: hist.append((T,x//100,y//100,c[4]*256+c[3],c[7]*256+c[6],[(q[1],q[2]//100,q[3]//100) for q in S],e.b('damage')))
    if e.b('title_mode') or e.b('damage')>=95: ev.append((T,'END damage',e.b('damage'))); break
    if T>(100 if mode=='watch' else 900): break
for q in hist: print(q)
print(mode,df,seed,'nearest',int(mn),'air',globals().get('npl',0),'clk',e.b('clk_hour'),'dived',sub,'bat',bat,'damage',e.b('damage'),'EV',[q for q in ev if q]); e.p.kill()
