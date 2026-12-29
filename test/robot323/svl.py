# save in a new lesson, load a career from it, load the lesson back: switches, step, texts
import sys,shutil; sys.path.insert(0,'/tmp/bot'); from emu import Emu,SYM
L=int(sys.argv[1]); ram=int(sys.argv[2]); s=ram==128
e=Emu('/tmp/dt/svl_%d_%d'%(L,ram),'hu',ram); shutil.copy('/tmp/dt/new.sav',e.out+'/thedeep1.sav')
e.c('wait 700','type              load "file:thedeep.com"|','wait %d'%(3000 if s else 1500)); e.key('SPACE',1100 if s else 400); e.poke('dc_seg',0)
LV=('aid_aim','aid_map','oil_sw','dr_sw','bow_sw','tf_on'); SW=('sw_aim','sw_map','sw_oil','sw_dr','sw_bow','sw_tf')
def st(t):
    print('%-14s'%t,'mode',e.b('game_mode'),'ov',e.b('mis_rcn'),'step',e.b('tut_step'),'live',[e.b(x) for x in LV],'set',[e.b(x) for x in SW],'mx',e.b('mx_on'),'dep',e.b('sub_depth+1'),flush=True)
st('title')
e.key('SPACE',500 if s else 200); e.key('SPACE',900 if s else 500)
for p in range(L//5):
    for _ in range(5): e.key('DOWN',40)
    e.key('SPACE',500 if s else 150)
for _ in range(L%5): e.key('DOWN',40)
e.key('SPACE',900 if s else 300)
for i in range(8):
    a=e.w16('loop_cnt'); e.w(100)
    if e.w16('loop_cnt')-a>20: break
    e.key('SPACE',250)
e.w(1500); st('lesson'); e.shot('a')
e.key('27',400 if s else 200); e.shot('sv'); e.key('DOWN',60); e.key('SPACE',900 if s else 500); st('saved'); e.shot('b')
e.w(300)
def load(n):
    e.key('26',400 if s else 200)
    d=(n-(e.b('SAVE_SLOT')-48))%5; print(' cursor',e.b('SAVE_SLOT')-48)
    for _ in range(d): e.key('DOWN',60)
    e.shot('ld%d'%n); e.key('SPACE',1200 if s else 600); print(' slot',e.b('SAVE_SLOT')-48)
sl=2; print('slot now',e.b('SAVE_SLOT')-48)
load(1); st('career'); e.shot('c'); e.w(1200); st('career+')
load(sl); st('lesson again'); e.shot('d'); e.w(600); st('lesson+'); e.shot('e'); e.key('H',600 if s else 200); e.shot('h'); e.p.kill()
