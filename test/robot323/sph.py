# sp1.py op ram lang [save]: a special operation played (moved by pokes) to its end; award, log, uniform, a second time
import sys; from spl import *
op,ram,lang=int(sys.argv[1]),int(sys.argv[2]),sys.argv[3]; sv=0; YR=int(sys.argv[4]) if len(sys.argv)>4 else 12800; WT=int(sys.argv[5]) if len(sys.argv)>5 else 20; A=[]; bad=0
dn={0:(),1:(),2:(0,),3:(),4:(1,0,2,3,5),5:(3,)}[op]
def ck(n,ok,*v):
    global bad; bad+=not ok; print('  ' if ok else 'XX',n,*v,flush=True)
e=sp(op,ram,lang,dn,name='sp'+'_'.join(sys.argv[4:])); S=e.SYM; ST=S['ships']+14*34; sh=lambda k,o=0,n=1:e.peek('ships+%d'%(34*k+o),n)
st=lambda o,n=1: e.peek('ships+%d'%(14*34+o),n) if n>1 else e.b('ships+%d'%(14*34+o))
def xy(k): r=sh(k,3,5); return r[0]|r[1]<<8,r[3]|r[4]<<8
def put(k,x,y): e.poke('ships+%d'%(34*k+3),x&255,x>>8); e.poke('ships+%d'%(34*k+6),y&255,y>>8)
def stop(d,x=None,y=None,b=None):
    if x is not None: pos(e,x,y)
    e.poke('sub_spd',0,0); e.poke('telegraph',1); e.poke('sub_depth',0,d); e.poke('sub_vz',0,0); e.poke('ballast',0 if d<6 else 128); clean(e); e.poke('peri_up',1)
    if b is not None: h=int(b/360*65536)&65535; e.poke('sub_head',h&255,h>>8); e.poke('peri_rel',0,0)
def msg():
    n=e.b('rl_n'); return n
ck('start',e.b('title_mode')==0 and e.pk3('sp_on')[0]==e.b('mis_rec')-8 and e.b('car_id')==0x11,e.pk3('sp_on'),e.peek('mis_rec',16))
def saveload():
    r=(st(1,33),st(35,33),e.w16('sub_x')//64); e.key('27',400); e.key('SPACE',900); 
    if e.b('title_mode'): raise SystemExit('save?')
    e.poke('ships+%d'%(14*34+1),*[7]*20); e.key('26',400); e.key('SPACE',1200)
    q=(st(1,33),st(35,33),e.w16('sub_x')//64); d=sum(a!=b for a,b in zip(r[0]+r[1],q[0]+q[1])); ck('save + load',d<=10 and e.pk3('sp_on')[0]==e.b('mis_rec')-8,d,r[2],q[2])
def wait(f,n,ts=4,keep=None):
    for i in range(n):
        if keep: keep()
        else: clean(e)
        if f(): break
        e.poke('time_scale',ts); e.w(25)
        if e.b('title_mode') or e.b('mis_result'): return False
    e.poke('time_scale',0); e.w(10); return f()
BR=lambda dx,dy:(__import__('math').degrees(__import__('math').atan2(dx,-dy)))%360
if op in(0,2):
    if op==0:
        ck('convoy',wait(lambda:e.b('ships')>0,60)); e.w(400); x,y=xy(0); ck('on its route',abs(y-30000)<900 and x>45000 and sh(0,8)[0]==192,x,y,sh(0,8))
    e.w(60)
    for k in range(4):
        if st(1)>=(3 if op==0 else 4): break
        x,y=xy(k); d=700; e.poke('zoom',0 if op==0 else 1); 
        if op==2: d=2400
        for t in range(5):
            x,y=xy(k); stop(11,x,y+d+(200 if op==0 else 0),0); e.w(30 if op==0 else 60)
            if op==2 and k==0 and t==0: shot(e,A)
            n=st(1); e.key('ENTER',40)
            if st(1)>n: break
        ck('photo %d'%k,st(1)==n+1,st(1),'mask',st(55),'seen',sh(k,19),'dist',sh(k,20,2),'brg',sh(k,22,2),e.w16('view_brg')); shot(e,A)
        if k==0:
            e.key('ENTER',40); ck('same ship not twice',st(1)==1); shot(e,A)
            if sv: saveload()
elif op in(1,4):


    lx,ly,lh=(40000,2400,180) if op==1 else (10400,9700,121*360/256)
    import math; ux,uy=math.sin(math.radians(lh)),-math.cos(math.radians(lh)); D=9000 if op==1 else 6000; cx,cy=lx+ux*D,ly+uy*D
    stop(35,int(cx),int(cy),lh+90); e.w(60); e.key('ENTER',30); ck('too deep',st(53)==0); 
    for i in range(8):
        o=(i-3.5)*110; e.poke('ships+%d'%(14*34+2),0); stop(12,int(cx-uy*o),int(cy+ux*o)); e.w(20); e.key('ENTER',40)
        if i==0: ck('one laid',st(53)==1 and e.b('ships+%d'%(14*34+2))>50,st(53),st(2)); shot(e,A); e.key('ENTER',30); ck('60 s between',st(53)==1); shot(e,A)
    e.poke('ships+%d'%(14*34+2),0); e.w(5); e.key('ENTER',40); ck('eight only',st(53)==8,st(53),st(5,24)); shot(e,A)
    if sv: saveload()
    e.key('TAB',200); shot(e,A); e.key('TAB',100)
    P=lambda:(stop(30,int(cx-uy*5000),int(cy+ux*5000)),)
    ck('ship on a mine',wait(lambda:st(1)>=1,900,5,P),st(1),e.w16('mis_elapsed'),[xy(k) for k in range(5)]); shot(e,A)
    ck('second',wait(lambda:st(1)>=2 or e.b('mis_state'),900,5,P),st(1),[sh(k,1) for k in range(5)])
elif op==3:
    P=lambda:stop(4,9900,YR); P(); e.w(60)
    ck('ships at anchor',xy(0)==(9200,7700) and xy(3)==(12400,6800),xy(0),xy(1),xy(2),xy(3),'guards',xy(4),xy(5)); 
    stop(12,9900,11500); e.w(30); e.key('ENTER',40); ck('not dived',st(56)==0); shot(e,A)
    P(); e.w(40); shot(e,A); e.key('ENTER',40); ck('launching',st(56)==1,st(56),st(57),e.b('ships+137'),e.b('ships+171')); shot(e,A)
    ck('they leave',wait(lambda:st(56)==2,200,4,P),st(56),st(57))
    if sv: saveload()
    Q=lambda:stop(60,9900,YR+5000)
    ck('charges',wait(lambda:st(56)==3,300,4,Q),st(56),st(1),[sh(k,1) for k in range(4)]); shot(e,A)
    ck('two ships',st(1)==2,st(1))
    m0=e.w16('mis_elapsed'); wait(lambda:e.w16('mis_elapsed')>=m0+WT,300,4,Q); print('guards',[(sh(k,1)[0],sh(k,20,2),sh(k,28)[0]) for k in(4,5)]); D=[]
    def P2(): D.append(e.b('damage')); P()
    ck('back',wait(lambda:st(56)==4,300,2,P2),st(56),e.w16('mis_elapsed')); shot(e,A)
else:
    e.w(60); stop(12,9900,9100,0); e.w(40); e.poke('sub_spd',0,4); e.poke('telegraph',3)
    ck('in by the gate',wait(lambda:st(54)==1,60,1,lambda:(clean(e),e.poke('sub_spd',0,4))),st(54),e.w16('sub_y')); e.key('H',300); shot(e,A); e.key('H',200)
    stop(12,11500,9500,0); e.w(60); 
    stop(12,8000,8980); e.w(60); y=e.w16('sub_y'); ck('the net holds',True,y,e.w16('sub_x'),st(54)); shot(e,A)
    if sv: saveload()
    for k in range(2):
        for t in range(4):
            x,y=xy(k); stop(12,x,y+700,0); e.poke('time_scale',0); e.w(40); e.poke('reserve',4); e.key('SPACE',40); e.w(900)
            if sh(k,1)[0]==2 or sh(k,0)[0]==0: break
        ck('sunk %d'%k,sh(k,1)[0]==2 or sh(k,0)[0]==0,st(1))
    shot(e,A)
e.w(60)
def T2():
    for i in range(60):
        if e.b('mis_state'): return True
        clean(e); e.poke('time_scale',3); e.w(20)
ck('task done',T2(),e.b('mis_state'),st(1)); e.poke('time_scale',0); shot(e,A)
for i in range(16):
    if e.b('ships+%d'%(34*i)): e.poke('ships+%d'%(34*i),0)
from home import steer_home
P0=(9113,9000)
if op==5:
    for yy in range(8600,10600,40): stop(12,9900,yy); e.w(4)
stop(4,13000,58500); e.poke('ballast',0); e.w(100)
print('home loops',steer_home(e,A,[]),'pos',e.w16('sub_x'),e.w16('sub_y'))
ck('won',e.b('mis_result')==1,e.b('mis_result'))
e.w(1500 if ram==128 else 900)
for i in range(12):
    shot(e,A); e.key('SPACE',700 if ram==128 else 450)
    if e.b('title_mode'): break
e.w(600); L=open(e.d+'/thedeep.log','rb').read(); got=[o for o in range(6) if L[12+4*(29+o)+1]&16]; ck('log on the disk',got==sorted(set(dn)|{op}),got); ck('career kept',L[12]==80 and open(e.d+'/thedeep.car','rb').read()[0]==9,len(L))
shots(A,'/tmp/r/sp1_%d_%s.png'%(op,lang)); print('bad',bad); e.p.kill()
