# nws.py k ram lang : newspaper k (0 lost .. 10 nothing); balance number compared with a model; picture nws_<k>_<lang>.png; the next mission's record
import sys; sys.path.insert(0,'/tmp/bot'); from nlib import *
k,ram,lang=int(sys.argv[1]),int(sys.argv[2]),sys.argv[3]
M=open('/tmp/sub/build/dat/missions.bin','rb').read(); T=lambda i:M[16*i:16*i+16]
mn={0:11,1:13,2:11,3:10,4:5,5:18,6:14,7:15,8:7,9:3,10:6}[k]; e=game(ram,lang,mn,'nws%d'%k)
L=[(40,4),(300,20),(130,9),(8,1),(0,0)][k%5]
for i in range(mn): e.poke('car_log+%d'%(4*i),L[0]&255,L[0]>>8|(0x10 if i%3 else 0),L[1],1)
sc,n,kf,kt,ke,kd,tg,air={0:(62,1,1,0,0,0,0,0),1:(0,0,0,0,0,0,2,0),2:(1234,5,3,1,0,1,0,3),3:(8,1,0,0,1,0,0,0),4:(14,1,0,0,0,1,0,0),9:(71,1,1,0,0,0,0,1)}.get(k,(0,0,0,0,0,0,0,0))
S=e.SYM; e.poke('score_n',n); e.poke('score_t',sc&255,sc>>8); e.poke('kills+1',kf,kt,kd); e.poke('kills+9',ke); e.poke('air_k',air); e.poke('tg_cnt',tg)
if ke: e.poke('kills+3',0,0)
e.poke('mis_result',3 if k==0 else 1)
A=[]; pg=None
for i in range(9):
    e.w(500 if ram==128 else 260)
    x=e.pk3('nw_t',8) if 0 else e.pk3('nw_ty',4)
    shot(e,A)
    if x==[6,7,3,4]:
        e.w(1500 if ram==128 else 60); shot(e,A)
        pg=A[-1]; pc=e.pk3('nw_pc')[0]; break
    e.key('SPACE',60)
if not pg: print('XX no paper',k,ram,lang); shots(A,'/tmp/dt/nws_%d_%s.png'%(k,lang)); e.p.kill(); sys.exit(1)
pg.save('/tmp/dt/nws_%d_%s.png'%(k,lang)); bad=0
def model(w,own):   # w won missions
    r=[]
    for j in range(max(0,w-4),w):
        t=T(j); par=30+{0:10,5:5,1:80,2:12}.get(t[0],0)*t[1]; r.append((own.get(j,L[0]),par))
    a,b=sum(q[0] for q in r),sum(q[1] for q in r); return max(20,min(100,100-40*a//b))
if k and mn>=2:
    m=model(mn+1,{mn:sc}); ok=abs(m-pc)<=1; bad+=not ok; print('  ' if ok else 'XX','paper balance',pc,'model',m)
    for i in range(14):
        e.key('SPACE',700 if ram==128 else 450)
        if e.b('mis_no')==mn+1 and e.b('title_mode')==0 and e.b('mis_result')==0 and e.b('mus_tune')==S['tune_buf']&255: break
    t=T(mn+1); ne,sk=t[4],t[5]
    if ne:
        if m>=75: ne,sk=min(4,ne+1),min(4,sk+1)
        elif m<=50: ne,sk=(ne-1 if ne-1>=(t[1] if t[0]==2 else 1) else ne),max(0,sk-1)
    r=e.peek('mis_rec',16); ok=(e.b('mis_no'),r[4],r[5])==(mn+1,ne,sk); bad+=not ok; print('  ' if ok else 'XX','next mission',e.b('mis_no')+1,'ne,skill',r[4],r[5],'expected',ne,sk,'table',t[4],t[5])
print('RES',k,ram,lang,'bad',bad); e.p.kill()
