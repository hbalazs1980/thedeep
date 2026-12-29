# lesson -> pause -> menu -> SETTINGS change -> THEDEEP.KEY keeps the player's switches
import sys,os; sys.path.insert(0,'/tmp/bot'); from emu import Emu,SYM
e=Emu('/tmp/dt/keyf','hu',1024); e.boot()
e.key('SPACE',200); e.key('SPACE',500)
for p in range(2):
    for _ in range(5): e.key('DOWN',40)
    e.key('SPACE',150)
e.key('SPACE',300) if 0 else None
for _ in range(4): e.key('DOWN',40)
e.key('SPACE',300)
for i in range(8):
    x=e.w16('loop_cnt'); e.w(100)
    if e.w16('loop_cnt')-x>20: break
    e.key('SPACE',250)
e.w(1500); f=lambda t: print(t,'ov',e.b('mis_rcn'),'title',e.b('title_mode'),'live',[e.b(x) for x in('aid_aim','aid_map','oil_sw','dr_sw','bow_sw','tf_on')],'set',[e.b(x) for x in('sw_aim','sw_map','sw_oil','sw_dr','sw_bow','sw_tf')])
f('lesson'); e.key('ESC',150); e.key('M',700); f('menu'); e.shot('m')
e.key('DOWN',40); e.key('DOWN',40); e.key('SPACE',300)
for _ in range(6): e.key('DOWN',40)
e.key('SPACE',300); e.shot('p2'); f('p2')

for _ in range(6): e.key('DOWN',40)
e.key('SPACE',300); e.key('SPACE',400); e.shot('p2b'); f('changed'); e.key('ESC',500); e.key('ESC',300); f('left')
for x in os.listdir(e.out):
    if x.upper().endswith('.KEY'): print(x,open(e.out+'/'+x,'rb').read()[:3],list(open(e.out+'/'+x,'rb').read()[-8:]))
