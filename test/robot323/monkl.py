# monkey.py seed ram lang mode nkeys : random keys, checks hang + code integrity
import sys,random; sys.path.insert(0,'/tmp/bot'); from emu import Emu,SYM,K
seed,ram,lang,mode,nk=int(sys.argv[1]),int(sys.argv[2]),sys.argv[3],sys.argv[4],int(sys.argv[5])
R=random.Random(seed); o='/tmp/dt/mk_%d'%seed; e=Emu(o,'hu',ram)
e.c('wait 700','type              load "file:thedeep.com"|','wait %d'%(3000 if ram==128 else 1800)); e.key('SPACE',300)
e.poke('lang',1 if lang=='en' else 0)
def snap(): 
    a=e.peek(0x100,0x4000-0x100); b=e.peek(0x4000,0x3FEC); return a+b
def seg3():
    s=e.b('seg_x'),e.b('seg_y'); return s
if len(sys.argv)>6: e.poke('difficulty',2); e.poke('bow_sw',32); e.poke('oil_sw',8); e.poke('dr_sw',16)   # hard, the BUILD 323 switches on
s0=snap(); base={}
keys=[k for k in K.values()]+['27','26','22','2E']
w=[k for k in keys if k not in (K['ESC'],'27','26')]
if mode[0]=='L':
    L=int(mode[1:]); s=ram==128
    e.w(700 if s else 200); e.key('SPACE',500 if s else 200); e.key('SPACE',900 if s else 500)
    for p in range(L//5):
        for _ in range(5): e.key('DOWN',40)
        e.key('SPACE',500 if s else 150)
    for _ in range(L%5): e.key('DOWN',40)
    e.key('SPACE',900 if s else 300)
    for i in range(8):
        x=e.w16('loop_cnt'); e.w(100)
        if e.w16('loop_cnt')-x>20: break
        e.key('SPACE',250)
    print('lesson',e.b('mis_rcn'))
if mode=='load':
    import shutil; shutil.copy('/tmp/dt/new.sav',o+'/thedeep1.sav'); e.w(300); e.key('DOWN',60); e.key('SPACE',200); e.key('SPACE',300); e.key('SPACE',900)
def alive():
    e.poke('kpress+9',0xAA)
    for _ in range(60):
        e.w(10)
        if e.b('kpress+9')!=0xAA: return True
    return False
last=-1; still=0; bad=None
for i in range(nk):
    if len(sys.argv)>6 and i%60==0: e.poke('sec_cond+3',R.choice((30,45,100))); e.poke('dr_x',R.randrange(256),R.choice((0,5,0x1E,0xE2,0xF8))); e.poke('dr_y',R.randrange(256),R.choice((0,9,0x1E,0xE2,0xF0)))
    k=R.choice(w if R.random()<.93 else keys); h=R.choice((4,8,14,40,90)); e.c('down '+k,'wait %d'%h,'up '+k,'wait %d'%R.choice((2,10,30,120)))
    if i%50==49:
        # alive? the frame interrupt must run and the main loop must react
        a=e.b('frame_cnt'); e.w(7)
        if e.b('frame_cnt')==a:
            for q in range(40):
                e.w(50)
                if e.b('frame_cnt')!=a: break
            else: bad='ISR dead at %d'%i; break
        if not alive(): bad='main loop dead at %d'%i; break
s1=snap(); e.shot('last')
inv={}
for n,v in SYM.items():
    if 0x100<=v<0x8000: inv.setdefault(v,n)
import bisect; ks=sorted(inv)
d={}
for j,(x,y) in enumerate(zip(s0,s1)):
    if x!=y:
        a=0x100+j; n=inv[ks[bisect.bisect_right(ks,a)-1]]; d[n]=d.get(n,0)+1
print(seed,ram,lang,mode,'dc',e.b('dc_seg'),'bad',bad,'pc',e.pc()[:60],'mode',e.b('game_mode'),'day/h',e.b('clk_hour'),'changed',len(d))
open('/tmp/dt/mk_%d.txt'%seed,'w').write('\n'.join('%s %d'%x for x in d.items()))
# still answers? ESC a few times then loops
r=[]
for t in range(6):
    a=e.b('frame_cnt'); e.key('ESC',150); r.append(e.b('title_mode'))
e.shot('esc'); print(seed,'after ESC title',r); e.p.kill()
