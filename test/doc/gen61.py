# 2026-12-20 main menu CONTINUE CAREER (with THEDEEP.CAR) + NEW GAME -> CAREER confirm
# run: python3 test/doc/gen61.py hu|en -> /tmp/c61_<l>/{m0,m1,cf,go,set,nc}.png
import sys,shutil; sys.path.insert(0,'/tmp/bot'); from emu import Emu
lang=sys.argv[1]
e=Emu('/tmp/c61n_'+lang,lang); e.boot(); e.w(100); e.shot('m0')          # no career: 6 items
e.key('SPACE',60); e.key('UP',30); e.key('UP',30); e.key('SPACE',150); e.shot('nc')   # NEW GAME -> CAREER: name entry at once
d='/tmp/c61_'+lang; e=Emu(d,lang)
shutil.copy('/tmp/c59b_%s/thedeep.car'%lang,d); shutil.copy('/tmp/c59b_%s/thedeep.log'%lang,d)
e.boot(); e.w(100); e.shot('m1')                                         # 7 items, CONTINUE first
for _ in range(5): e.key('DOWN',30)
e.key('SPACE',150); e.key('ESC',150); e.shot('set')                      # back from SETTINGS: cursor on it
e.key('UP',30); e.key('UP',30); e.key('UP',30); e.key('UP',30)
e.key('SPACE',60); e.key('UP',30); e.key('UP',30); e.key('SPACE',150); e.shot('cf')  # confirm page
e.key('DOWN',30); e.key('SPACE',150); e.shot('back')                     # BACK -> NEW GAME menu on CAREER
e.key('ESC',150); e.key('UP',30); e.key('UP',30); e.key('UP',30); e.key('UP',30); e.key('UP',30); e.key('UP',30)
e.key('SPACE',300); e.shot('go'); print('mode',e.b('game_mode'),'mis',e.b('mis_no'))
d='/tmp/c61c_'+lang; e=Emu(d,lang)
shutil.copy('/tmp/c59b_%s/thedeep.car'%lang,d); shutil.copy('/tmp/c59b_%s/thedeep.log'%lang,d)
e.boot(); e.w(100); e.key('SPACE',400); e.shot('cont'); print('cont mode',e.b('game_mode'),'mis',e.b('mis_no'))
