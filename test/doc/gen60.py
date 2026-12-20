# 2026-12-20 promo J-card uniform (docs/img/uni/<l>_35.png): a finished career (35 missions,
# Captain, every medal + mention) via the main menu ZUBBONYOM / MY UNIFORM page.
# THEDEEP.CAR = mis_no, mis_rec[16], car_rank, car_medals, car_tons (x100 GRT), car_ships
import sys,shutil; sys.path.insert(0,'/tmp/bot'); from emu import Emu
lang=sys.argv[1]; d='/tmp/c60_'+lang
e=Emu(d,lang)
open(d+'/thedeep.car','wb').write(bytes([35]+[0]*16+[5,0xFF,0x1A,0x0E,87,0]))
shutil.copy('/tmp/c59b_%s/thedeep.log'%lang,d+'/thedeep.log')
e.boot()
for _ in range(3): e.key('DOWN',30)
e.key('SPACE',400); e.shot('uni')
