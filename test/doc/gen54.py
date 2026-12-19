# manual figures v54 (menu reorganisation 2026-12-19): main menu, settings pages,
# SAVED GAMES / CAREER menu, slot page with a career saved in the menu
import sys,os,shutil
sys.path.insert(0,'/tmp/bot'); from emu import Emu
from PIL import Image
lang=sys.argv[1]; o='/tmp/g54/'+lang; D='/tmp/sub/docs/img/'
e=Emu(o,lang)
shutil.copy('/tmp/bot/tmis/thedeep1.sav',o+'/thedeep2.sav')     # free patrol, day 1 10:00
e.boot()
def save(n,crop=None):
    e.shot('t'); im=Image.open(o+'/t.png')
    if crop: im=im.crop(crop)
    im.save(D+'v54_%s_%s.png'%(lang,n))
e.key('DOWN',60); save('menu')
e.key('DOWN');e.key('DOWN');e.key('DOWN'); e.key('SPACE',200); save('set1')
for _ in range(5): e.key('DOWN')
e.key('SPACE',200); save('set2')
e.key('ESC',100)
e.key('UP');e.key('UP');e.key('UP'); e.key('SPACE',200)
e.key('DOWN'); e.key('SPACE',60); save('cnone')
# a career: 16 missions, captain BALAZS
shutil.copy('/tmp/bot/car16.car',o+'/thedeep.car')
log=b'BALAZS    '+bytes([0x34,0x12])+bytes(35*4)
open(o+'/thedeep.log','wb').write(log)
e.key('SPACE',150); e.key('SPACE',400)               # save to slot 1
e.key('DOWN'); e.key('SPACE',200); e.key('SPACE',150)
e.w(30); save('slots',(64,136,704,540))
e.key('ESC',300)
print('ok',sorted(os.listdir(o)))
