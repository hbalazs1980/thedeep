# 2026-12-21 BUILD 234: NEW GAME -> CAREER with a career on the disk: "ÚJ KARRIER INDÍTÁSA"
# + warning line (Balázs). writes docs/img/v61_<l>_cf.png (manual fig 1/d). usage: gen64.py hu|en
import sys; lang=sys.argv[1]; sys.argv=['x',lang,'Z']
exec(open('/tmp/sub/test/doc/gen62.py').read().split("if 'A' in parts")[0])
import shutil
e,d=start('CF',5,1,0x05,0x0300,8,[])
for _ in range(4): e.key('UP',30)
e.key('SPACE',60); e.key('UP',30); e.key('UP',30); e.key('SPACE',150); e.shot('cf')
shutil.copy(d+'/cf.png',I+'v61_%s_cf.png'%lang)
e.w(3000); e.shot('cf2'); e.key('DOWN',30); e.key('SPACE',150); e.shot('bk'); e.key('ESC',150); e.shot('mm'); e.p.kill()
