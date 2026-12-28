# maptour.py lang ram : the tour of the full chart (lesson 1), then the chart again
import sys; sys.path.insert(0,'/tmp/nv'); from film import *
import emu
l,ram=sys.argv[1],int(sys.argv[2]); d='/tmp/dt/mt%s%d'%(l,ram); e=emu.Emu(d,'hu',ram); e.SYM=emu.SYM; e.d=d
e.c('wait 700','type              load "file:thedeep.com"|','wait %d'%(3000 if ram==128 else 1500)); e.key('SPACE',300); e.poke('lang',1 if l=='en' else 0); k=600 if ram==128 else 300
e.key('SPACE',k); e.key('SPACE',k); e.w(200)
if e.b('title_mode'): e.key('DOWN',60); e.key('UP',60)
S=[]; e.key('SPACE',k)
for i in range(8):
    a=e.w16('loop_cnt'); e.w(100)
    if e.w16('loop_cnt')-a>20: break
    e.key('SPACE',250)
e.poke('tr_seen',0xEF); e.w(100); e.key('TAB',k//2); shot(e,S); e.w(400); shot(e,S); e.key('SPACE',150); shot(e,S); e.key('SPACE',150); shot(e,S)
for i in range(8): e.key('SPACE',100)
e.w(200); shot(e,S); print('seen',e.b('tr_seen'),'map',e.b('map_on')); e.key('TAB',150); shot(e,S); shots(S,'/tmp/r/mt_%s%d.png'%(l,ram)); e.p.kill()
