#!/usr/bin/env python3
# career balance check: python3 tools/balance.py  (rough model, see CLAUDE.md)
import sys, math
sys.path.insert(0,'tools')
g={'wbin':lambda *a,**k:None,'w':lambda *a,**k:None,'u8':lambda *a,**k:None}
s=open('tools/missions.py').read(); s=s[:s.index('def textblock')]; exec(s, g)
names='TONS TANK DEST RECON RUN FLEET LAND RESC SUB'.split()
SUBV=10*0.5144   # m/s, 10 kn
print("no type goal  nm ne sk lim  start      dir cspd wait | lat_avg lat_max  sub_t(min) conv_arr(min) passes  1pass_GRT goal_GRT ratio torps")
for i,(r,hu,en) in enumerate(g['M']):
    t,goal,fl,nm,ne,sk,hr,lim,sx,sy,hd,cw,cd,cs,tp=r[:15]
    x,y=sx*256,sy*256
    lim=(lim*2 if t==4 else (lim*3+1)//2) if lim else lim   # as at emit (64 km area)
    # lateral = coordinate across the path, along = coordinate on path
    if cd in (0,1): lat,al=y,x
    else: lat,al=x,y
    # convoy lateral uniform 16000..48640 (64 km area)
    lats=[16000+k*128 for k in range(256)]
    lat_avg=sum(abs(lat-l) for l in lats)/256; lat_max=max(abs(lat-l) for l in lats)
    start=2400 if cd in (0,2) else 62600
    v=cs*0.5144*132/256*1.944  # conv_spd*132/256 m/s ~ kn*0.5144
    v=cs*132/256
    arr=cw*60+abs(al-start)/v
    subt=lat_avg/SUBV
    cross=60200/v
    passes=(lim*3600-cw*60)/(cross+900)
    avg=0.31*85.5+0.69*49.5
    one=nm*avg*100
    gg=goal*1000 if t in (0,5) else (goal*8550 if t==1 else 0)
    print(f"{i+1:2} {names[t]:5} {goal:3} {nm:3} {ne:2} {sk:2} {lim:3}  ({x:5},{y:5}) {cd} {cs:3} {cw:4} | {lat_avg:6.0f} {lat_max:6.0f} {subt/60:7.0f} {arr/60:9.0f} {passes:7.1f} {one:9.0f} {gg:8.0f} {gg/one if one else 0:5.2f} {tp}")

def frac(r, vs_kn, R=3000):
    t,goal,fl,nm,ne,sk,hr,lim,sx,sy,hd,cw,cd,cs,tp=r[:15]
    P=(sx*256,sy*256); vs=vs_kn*0.5144; vc=cs*132/256
    ok=0; N=64
    for k in range(N):
        L=16000+k*510
        if cd==0: C=(2400,L);u=(1,0)
        elif cd==1: C=(62600,L);u=(-1,0)
        elif cd==2: C=(L,2400);u=(0,1)
        else: C=(L,62600);u=(0,-1)
        good=False
        for st in range(0,int(60200/vc),30):
            T=cw*60+st
            X=(C[0]+u[0]*vc*st, C[1]+u[1]*vc*st)
            d=max(0,math.hypot(X[0]-P[0],X[1]-P[1])-R)
            if d/vs<=T: good=True;break
        ok+=good
    return ok/N
print()
print("first-pass intercept chance (sub 10/8/6 kn, 3 km detection); ships needed if all freighters")
for i,(r,hu,en) in enumerate(g['M']):
    if r[0] in (4,6,7): continue
    need=-(-r[1]*1000//4950) if r[0]==0 else '-'
    print(f"{i+1:2} {names[r[0]]:5} {frac(r,10):.2f} {frac(r,8):.2f} {frac(r,6):.2f}  need {need} of {r[3]}")
