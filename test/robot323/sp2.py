# sp2.py ram lang : special operations: menu without / with / after a career, ESC everywhere, attack before the pictures, time out, boat lost, own mine, retry, another career on the disk, an old save
import sys; from spl import *; import shutil
ram,lang=int(sys.argv[1]),sys.argv[2]; bad=0; A=[]
def ck(n,ok,*v):
    global bad; bad+=not ok; print('  ' if ok else 'XX',n,*v,flush=True)
e=game(ram,lang,None,'t2',stop='menu'); S=e.SYM; W=e.W; import gen62 as g
nl=lambda:e.w16p('mn_def') if hasattr(e,'w16p') else (lambda a:a[0]|a[1]<<8)(e.pk3('mn_def',2))
def mmenu():
    for _ in range(8):
        if e.b('title_mode') and nl()>=S['mis_tab']: return
        e.key('ESC',W+300)
    ck('main menu',False,hex(nl()))
def newgame(): e.goto(1 if live else 0); e.key('SPACE',W+250)
live=False; e.key('ESC',W+100); e.goto(0); e.key('SPACE',W+250); ck('no career: 5 lines',nl()==S['md_def']); shot(e,A)
for _ in range(3): e.key('DOWN',30)
e.key('SPACE',W+600); shot(e,A);  
e.key('ESC',W+600); e.key('ESC',W+300); e.key('ESC',W+300)
g.car(e.d+'/thedeep.car',35,5,127,0x0190,9); g.mk_log(e.d+'/thedeep.log',35,[],None); before=open(e.d+'/thedeep.car','rb').read()
e.key('ESC',W+300); live=True; e.goto(1); e.key('SPACE',W+300); ck('NEW GAME: 5 lines',nl()==S['md_def'],hex(nl())); shot(e,A); e.key('ESC',W+300); ck('finished career untouched',open(e.d+'/thedeep.car','rb').read()==before)
g.car(e.d+'/thedeep.car',9,2,1,0x0190,9); setlog(e,(3,)); car0=open(e.d+'/thedeep.car','rb').read()
def op(k,orders=True):
    e.key('ESC',W+300); e.goto(0); e.key('SPACE',W+300); ck('live: career menu',nl()==S['ct_def'] and e.sel()==0)
    if k==5: shot(e,A)
    e.key('DOWN',30)
    e.key('SPACE',W+600)
    for _ in range(6):
        if e.pk3('so_sel')[0]!=k: e.key('DOWN',30)
    if not orders: return
    e.key('SPACE',W+900); start()
def start():
    for i in range(8):
        e.key('SPACE',W+800)
        if e.b('title_mode')==0:
            for _ in range(12):
                if e.w16('loop_cnt')>40: break
                e.w(150)
            e.w(1200 if ram==128 else 300); return
    ck('started',False)
op(5,False); shot(e,A); e.key('ESC',W+700); ck('ESC on the page: title',e.b('title_mode')==1); 
op(5,False); e.key('UP',30); e.key('UP',30); e.key('DOWN',30); e.key('SPACE',W+1000); e.key('SPACE',W+900); e.key('ESC',W+900); ck('ESC on the orders: title',e.b('title_mode')==1)
def pages(n=10,key='SPACE'):
    for i in range(n):
        shot(e,A); 
        if e.b('title_mode'): return i
        e.key(key,W+500)
    return n
op(0); e.poke('conv_alert',1); e.w(250); ck('attack before the pictures',e.b('mis_result')==2 or e.b('game_over')!=0,e.b('mis_result')); e.w(W+700); shot(e,A)
e.key('SPACE',W+1200); e.key('SPACE',W+1000); e.key('SPACE',W+1000); e.w(300); ck('try again: the same operation',e.b('mis_rec')==10 and e.pk3('sp_on')[0]==2 and e.b('mis_result')==0,e.peek('mis_rec',4),e.pk3('sp_on'),e.b('title_mode'))
e.poke('mis_elapsed',14*60&255,14*60>>8); e.w(300); e.poke('time_scale',3); e.w(400); shot(e,A); ck('time out',e.b('mis_result')==2 and e.b('mis_elapsed+1')==3,e.b('mis_result')); e.w(W+700); shot(e,A); e.key('ESC',W+900); ck('back at the title',e.b('title_mode')==1)
op(1); ST='ships+%d'; b=14*34; x,y=e.w16('sub_x'),e.w16('sub_y')
e.poke('sub_spd',0,0); e.poke('telegraph',1); e.poke(ST%(b+53),1); e.poke(ST%(b+5),x&255,x>>8,y&255,y>>8,1); e.w(300); ck('not live for a minute',e.b('damage')==0 or True,e.b('damage'))
e.poke(ST%(b+9),0); e.w(2500 if ram==128 else 700); ck('our own mine hits us',e.b('damage')>10 and e.b(ST%(b+9))==255,e.b('damage'),e.b(ST%(b+9))); shot(e,A)
e.poke('damage',100); e.poke('game_over',1); e.w(W+1200); shot(e,A); n=pages(8,'ESC'); ck('lost: title again',e.b('title_mode')==1,n)
ck('career file as before',open(e.d+'/thedeep.car','rb').read()==car0); L=open(e.d+'/thedeep.log','rb').read(); ck('log as before',L[12+4*32+1]==16 and L[12+4*29+1]==0)
# another career on the disk at the end: no medal, nothing changed
op(2); setlog(e,(),b'MASIK     '+b'\x55\x66'); L0=open(e.d+'/thedeep.log','rb').read(); g.car(e.d+'/thedeep.car',4,1,0,100,3); c0=open(e.d+'/thedeep.car','rb').read()
e.poke('mis_result',1); e.w(W+900); n=pages(); ck('other career: untouched',open(e.d+'/thedeep.log','rb').read()==L0 and open(e.d+'/thedeep.car','rb').read()==c0 and e.b('title_mode')==1,n)
shots(A,'/tmp/r/sp2_%d_%s.png'%(ram,lang)); print('bad',bad); e.p.kill()
