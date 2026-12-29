# cin.py scene ram lang : plays a history scene, a shot every STEP frames; montage /tmp/dt/cin_<n>.png
import sys,time; sc=int(sys.argv[1]); ram=int(sys.argv[2]); lang=sys.argv[3]; step=int(sys.argv[4]) if len(sys.argv)>4 else 45; ns=int(sys.argv[5]) if len(sys.argv)>5 else 18
sys.path.insert(0,'/tmp/sub/test/doc'); sys.path.insert(0,'/tmp/bot'); sys.argv=['x','hu','none']
import emu; SYM=emu.SYM
_i=emu.Emu.__init__
emu.Emu.__init__=lambda s,out,l='hu',r=None:_i(s,out,l,ram)
def boot(s):
    s.c('wait 700','type              load "file:thedeep.com"|','wait %d'%(3000 if ram==128 else 1500)); s.key('SPACE',150); s.w(300)
emu.Emu.boot=boot
import gen62 as g
e,d=g.start('H%s%s'%(lang,__import__('os').environ['H']),min(sc,6)*5 if sc<7 else 3,1 if sc<7 else 5,1,0x0190,9,[])
if sc==7: pass
e.w(300 if ram==128 else 0); e.shot('m0'); [e.key('UP',60) for _ in range(4 if ram==1024 else 0)]; e.shot('m1')
if lang=='en': e.poke('lang',1)
if sc==7:   # replay menu: PROGRESS / HISTORY / last item
    for _ in range(3): e.key('DOWN',30)
    e.shot('m2'); e.key('SPACE',400); [e.key('DOWN',60) for _ in range(3)]; e.shot('pmenu'); e.key('SPACE',400); e.shot('hmenu'); [e.key('DOWN',30) for _ in range(int(__import__('os').environ['H']))]; e.shot('hmenu2')
e.c('clearaudio')
e.key('SPACE',2)
for i in range(200):
    e.w(5)
    if not e.b('mus_act'): break
sh=[]; 
for i in range(0):
    e.w(5)
    if e.peek('ci_lf')[0] or 0: break
t0=0
cs=SYM['ci_dl']
for i in range(100):
    if e.b('mus_act') and e.b('scr_n16')==19: break
    e.w(5)
print('starts after',i*5)
fr=[]
for i in range(ns):
    e.shot('q%02d'%i); a=e.b('ci_buf'); n=0
    for _ in range(step//3): 
        e.w(3); b=e.b('ci_buf'); n+=a!=b; a=b
    fr.append(n)
print('flips per',step,'frames:',fr,'n16',e.b('scr_n16'),e.pc()[:14])
e.c('wav /tmp/dt/cin%d.wav'%sc); e.p.kill()
from PIL import Image
W=4; H=(ns+W-1)//W
o=Image.new('RGB',(W*480,H*290))
for i in range(ns): o.paste(Image.open('%s/q%02d.png'%(d,i)).convert('RGB').crop((64,0,704,600)).crop((0,130,640,540)).resize((476,286)),(i%W*480,i//W*290))
o.save('/tmp/dt/hist_%s%s.png'%(lang,__import__('os').environ['H']))
