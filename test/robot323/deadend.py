# deadend.py case lang : lessons played in an unusual order; does the lesson go on?
import sys,math,time,os
CASE=sys.argv[1]; LANG=sys.argv[2] if len(sys.argv)>2 else 'hu'
LES={'rep1':9,'rep2':9,'oil1':17,'oil2':17,'esc':11,'far4':4,'gone4':4,'sunk8':8,'sunk6':6,'esub_dive':10,'esub_far':10,'esub_sunk':10,'rec':13,'map':15,'dir':12}[CASE]
sys.argv=['x',str(LES-1),LANG,'1024']
src=open('/tmp/dt/les3.py').read(); src=src[:src.index('log=[]')].replace("'/tmp/tq/n%d_%s_%s'%(L+1,lang,ram)","'/tmp/tq/de_%s_%s%s'%(CASE,LANG,'_o' if 'BD' in os.environ else '')"); exec(src)
s=lambda:e.b('tut_step'); S0=SYM['ships']; ps=lambda k,o,*v:e.poke('ships+%d'%(34*k+o),*v); gs=lambda k,o:e.b('ships+%d'%(34*k+o)); tr=[]
def until(f,n=60,w=30,keep=None):
    for i in range(n):
        if 'DBG' in os.environ and i%4==0: print(s(),[gs(k,0) for k in range(16)],'sink',[gs(k,12) for k in range(16)],'cw',e.w16('conv_wait'),'loop',e.w16('loop_cnt'),'ts',e.b('time_scale'),'sec',e.b('clk_sec'))
        if keep: keep()
        if f(): return True
        e.w(w)
    return False
def there():
    f=lambda:0<gs(0,0)<10 and 0<gs(0,21)<99 and s()<57 and e.b('sub_y+1')>0
    if not f(): return False
    e.w(50); return f()
def there2(): return e.b('title_mode')==0 and e.b('rp_on')==0
def kill(k): ps(k,0,0)
def T(*a): tr.append(' '.join(map(str,a)))

for i in range(40):
    a=e.w16('loop_cnt'); e.w(40); b=e.w16('loop_cnt')
    if 2<(b-a)%65536<60 and e.b('title_mode')==0 and 0<e.b('tut_end')<=56: break
    if i%4==3: e.key('SPACE',60)
e.w(60); e.poke('tr_seen',255); E0=e.b('tut_end'); base=s(); T('start',base,E0,'ship',gs(0,0))
def setstep(n): e.poke('tut_step',n); e.poke('tut_t',0)
ok=False
if CASE=='rep1':     # everything repaired before D is read
    e.key('K6',60); [e.poke('sec_cond+%d'%i,80) for i in range(6)]; until(lambda:e.b('rp_on')==0,200,30,lambda:e.poke('time_scale',3)); e.poke('time_scale',0); e.key('D',150); e.key('D',150); ok=until(lambda:e.b('mis_result')==1,60)
elif CASE=='rep2':
    e.key('D',300); e.key('D',300)
    N1,N2=(50,52) if CASE=='rep2' else (2,4)
    until(lambda:s()==N1 and there2(),40); e.key('K6',100); until(lambda:s()==N1+1 and e.b('rp_on')==1,40); T('on',s(),e.b('rp_on')); e.key('K6',100); until(lambda:e.b('rp_on')==0 and s()<57,40); e.w(200); T('off',s(),e.b('rp_on')); back=s()==N1
    e.key('K6',150); T('on',s(),e.b('rp_on')); ok=until(lambda:N2<=s()<57 or s()==0 and e.b('mis_result')==1,400,40,lambda:e.poke('time_scale',4)) and back
elif CASE in('oil1','oil2'):
    setstep(2); e.w(400)
    if CASE=='oil1': e.poke('sec_cond+3',80); e.poke('damage',5); ok=until(lambda:s()>=4,60)
    else:
        N1,N2=(50,52) if CASE=='rep2' else (2,4)
        until(lambda:s()==N1 and there2(),40); e.key('K6',100); until(lambda:s()==N1+1 and e.b('rp_on')==1,40); T('on',s(),e.b('rp_on')); e.key('K6',100); until(lambda:e.b('rp_on')==0 and s()<57,40); e.w(200); T('off',s(),e.b('rp_on')); back=s()==N1
        e.key('K6',150); T('on',s(),e.b('rp_on')); ok=until(lambda:N2<=s()<57 or s()==0 and e.b('mis_result')==1,400,40,lambda:e.poke('time_scale',4)) and back
elif CASE=='esc':
    until(lambda:there(),120); e.w(60); T('dest',gs(0,0),'x',gs(0,4)); kill(0); ps(0,21,0); setstep(0); ok=until(lambda:there(),90); e.w(60); T('again',gs(0,0),'dist',gs(0,21)*256,'step',s())
elif CASE in('far4','gone4'):
    setstep(29); e.poke('peri_up',0); e.w(20); e.key('P',100); T(s()); until(lambda:there(),120); e.w(100); T('ship',gs(0,0),'dist',gs(0,21)*256); setstep(31)
    if CASE=='far4': e.poke('sub_x',*( (e.w16('sub_x')+7000)&255,(e.w16('sub_x')+7000)>>8)); e.w(150); T('dist',gs(0,21)*256)
    else: kill(0); ps(0,21,0); until(lambda:there(),90); e.w(60); T('ship',gs(0,0),'dist',gs(0,21)*256)
    ok=gs(0,0)!=0 and gs(0,21)*256<3500
elif CASE in('sunk8','sunk6'):
    if CASE=='sunk8': setstep(45); e.w(20); e.key('K3',200); e.key('K7',300); T(s())
    until(lambda:there(),120); e.w(60); T('ship',gs(0,0),s()); kill(0); ps(0,21,0); setstep(48 if CASE=='sunk8' else 35); until(lambda:there(),90); e.w(60); ok=gs(0,0)!=0 and gs(0,21)*256<3500; T('ship',gs(0,0),'dist',gs(0,21)*256,'step',s())
elif CASE[:4]=='esub':
    K=e.ships() and 15; K=14 if gs(14,0)==9 else 15 if gs(15,0)==9 else [k for k in range(16) if gs(k,0)==9][0]; T('slot',K,'step',s()); setstep(53); e.w(30)
    if CASE=='esub_dive': ps(K,28,1)
    elif CASE=='esub_far': v=e.w16('sub_x')+8000; e.poke('sub_x',v&255,v>>8)
    else: kill(K)
    e.w(150); ok=gs(K,0)==9 and gs(K,28)==0 and gs(K,21)*256<3500; T('sub',gs(K,0),'dived',gs(K,28),'dist',gs(K,21)*256)
elif CASE=='rec':
    setstep(1); e.poke('dr_n',5); until(lambda:there(),120); e.w(100); T('step',s(),'ship',gs(0,0),gs(0,21)*256); v=e.w16('sub_x')+20000; e.poke('sub_x',v&255,v>>8); e.w(250); T(gs(0,0),gs(0,21)*256); ok=gs(0,21)*256<8000
elif CASE=='map':
    setstep(2); until(lambda:there(),120); e.w(60); T(gs(0,0),gs(0,21)*256); v=e.w16('sub_x')-15000; e.poke('sub_x',v&255,v>>8); e.w(200); T(gs(0,0),gs(0,21)*256,'step',s()); ok=gs(0,21)*256<9500
elif CASE=='dir':
    until(lambda:there(),120); e.w(60); T(gs(0,0),gs(0,21)*256); kill(0); ps(0,21,0); until(lambda:there(),90); e.w(60); T(gs(0,0),gs(0,21)*256); ok=gs(0,0)!=0 and gs(0,21)*256<3500
T('result',e.b('mis_result'),'step',s()); e.shot('end'); print('NEW' if 'BD' not in os.environ else 'old',end=' '); print('ok' if ok else 'XX',CASE,LANG,'| '.join(tr)); e.p.kill()
