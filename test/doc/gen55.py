import sys; sys.path.insert(0,'/tmp/bot'); from emu import Emu
lang=sys.argv[1]
e=Emu('/tmp/ttp_'+lang,lang); e.boot()
e.key('SPACE',60); e.key('DOWN'); e.key('SPACE',60)
for v in (1,1,0,2,0,0,0,0):
    for _ in range(v): e.key('SPACE',30)
    e.key('DOWN',30)
e.key('SPACE',400)
for i in range(8):
    a=e.w16('loop_cnt'); e.w(100); b=e.w16('loop_cnt')
    if b-a>20: break
    e.key('SPACE',150)
for _ in range(6): e.poke('tr_seen',255); e.w(30)
e.key('SPACE',60); e.w(150); e.key('X',8); e.key('SPACE',60); e.w(200)
print('torps',e.peek('torps',8),flush=True)
e.key('TAB',200); e.key('N',150); e.key('N',150); e.w(1200); e.shot('tab4'); e.w(1500); e.shot('tab4b'); print('t2',e.peek('torps',8),e.b('clk_min'),e.b('clk_sec'))
e.poke('aid_map',0); e.w(200); e.shot('tab4off'); e.poke('aid_map',1)
e.key('N',150); e.key('N',150); e.key('N',150); e.w(100); e.shot('tab1')
