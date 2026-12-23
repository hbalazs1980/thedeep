# gen68.py lang part : manual pictures of the history scenes (cine.asm): part 0 menus, 1..4 two scenes each;
# part 9 puts the eight stills together (docs/img/v68_<lang>_cine.png)
import sys; lang,part=sys.argv[1],int(sys.argv[2])
sys.path.insert(0,'/tmp/bot'); sys.path.insert(0,'/tmp/sub/test/doc')
I='/tmp/sub/docs/img/'; from PIL import Image
AT=[10.4,7.2,9.0,8.1,8.9,9.88,11.0,9.9]
if part==9:
    o=Image.new('RGB',(4*328-8,2*234-8),(255,255,255))
    for i in range(8): o.paste(Image.open('/tmp/v68_%s_%d.png'%(lang,i)).convert('RGB').crop((64,130,704,570)).resize((320,226),Image.LANCZOS),(i%4*328,i//4*234))
    o.save(I+'v68_%s_cine.png'%lang); sys.exit()
sys.argv=['x',lang,'none']
import shutil,gen62 as g,emu
def boot(s):                                    # with the DAT in RAM (1 MB)
    s.c('wait 700','type              load "file:thedeep.com"|','wait 1500'); s.key('SPACE',150); s.w(300)
emu.Emu.boot=boot
def go(X,mn,rank):
    e,d=g.start(X,mn,rank,1,400,9,[])
    for _ in range(4): e.key('UP',30)
    if lang=='en':                              # SETTINGS, LANGUAGE
        for _ in range(4): e.key('DOWN',30)
        e.key('SPACE',250); e.key('DOWN',30); e.key('SPACE',300); e.key('ESC',300)
        for _ in range(4): e.key('UP',30)
    return e,d
def hist(e):
    for _ in range(3): e.key('DOWN',30)
    e.key('SPACE',250)
if part==0:
    e,d=go('HA',15,3); hist(e); e.shot('p'); shutil.copy(d+'/p.png',I+'v68_%s_prog.png'%lang)
    e.key('DOWN',30); e.key('DOWN',30); e.key('SPACE',500); e.shot('h'); shutil.copy(d+'/h.png',I+'v68_%s_hist.png'%lang)
    e.key('ESC',400); e.key('UP',30); e.key('UP',30) if 0 else None
    e.p.kill()
    e,d=go('HB',15,3)
    for _ in range(4): e.key('DOWN',30)
    e.key('SPACE',300)
    for _ in range(5): e.key('DOWN',30)
    e.key('SPACE',300); e.shot('s'); shutil.copy(d+'/s.png',I+'v68_%s_set2.png'%lang); e.p.kill()
else:
    for i in (2*part-2,2*part-1):
        e,d=go('H%d'%i,3,5); hist(e); e.key('DOWN',30); e.key('DOWN',30); e.key('SPACE',500)
        for _ in range(i): e.key('DOWN',30)
        e.key('SPACE',5)
        for _ in range(400):
            if e.b('scr_n16')==19: break
            e.w(2)
        e.w(round(AT[i]*50)); e.shot('c'); shutil.copy(d+'/c.png','/tmp/v68_%s_%d.png'%(lang,i)); e.p.kill()
