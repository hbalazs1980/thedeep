# 2026-12-21 bonus tasks (manual ch. 4 "Bónuszfeladatok", figs 34/b-f):
# A: career mission 5 (CAR mis_no 4): orders page, objective poked -> radio
#    announcement, H page in progress / done, debriefing, uniform (Greek War Cross)
# B: MY UNIFORM with all 10 bonus tasks; C: patrol log with B marks; D: mission 9 orders
# usage: gen62.py hu|en [A|B|C|D ...] -> /tmp/c62_<lang>_<X>/*.png, copied to docs/img/v62_*
import sys,shutil,os; sys.path.insert(0,'/tmp/bot'); from emu import Emu
lang=sys.argv[1]; parts=sys.argv[2:] or ['A','B','C','D']; I='/tmp/sub/docs/img/'
LOG='/tmp/c59b_%s/thedeep.log'%lang
def mk_log(path,mn,bm,tries=None):
    L=bytearray(open(LOG,'rb').read())
    for i in range(35):
        o=12+i*4
        if i<mn: t=60+i*37; L[o]=t&255; L[o+1]=t>>8; L[o+2]=2+i%3; L[o+3]=(tries[i] if tries else 1)|(0x80 if i in bm else 0)
        else: L[o:o+4]=bytes(4)
    open(path,'wb').write(L)
def car(path,mn,rank,med,tons,ships):
    open(path,'wb').write(bytes([mn]+[0]*16+[rank,med,tons&255,tons>>8,ships,0]))
def start(X,mn,rank,med,tons,ships,bm,tries=None):
    d='/tmp/c62_%s_%s'%(lang,X); e=Emu(d,lang); e.boot()
    car(d+'/thedeep.car',mn,rank,med,tons,ships); mk_log(d+'/thedeep.log',mn,bm,tries)
    for _ in range(2): e.key('DOWN',30)       # SETTINGS (no career: item 2) and back: the menu re-reads THEDEEP.CAR
    e.key('SPACE',200); e.key('ESC',200)
    return e,d
def save(e,d,n): e.shot(n); shutil.copy('%s/%s.png'%(d,n), I+'v62_%s_%s.png'%(lang,n))
from PIL import Image
def px(e,d,x,y):
    e.shot('_t'); return Image.open(d+'/_t.png').convert('RGB').getpixel((x,y))
def bluepage(e,d):                            # text page: dark blue at (300,180)
    r,g,b=px(e,d,300,180); return r<40 and g<40 and b>60
def brief(e,d,n):
    for _ in range(4): e.key('UP',30)         # KARRIER FOLYTATÁSA (from SETTINGS, item 4 of 6)
    e.key('SPACE',1500)
    for i in range(8):
        if bluepage(e,d): break
        e.key('SPACE',700)
    save(e,d,n)
def hpage(e,d,n):
    for i in range(4):
        e.key('H',700)
        if bluepage(e,d): break
        e.key('ESC',200); e.key('SPACE',100)
    save(e,d,n); e.key('ESC',300); e.key('SPACE',100)
def calm(e,n=10):
    for i in range(n):
        e.w(60)
        if e.b('alarm_t')==0: return
if 'A' in parts:
    e,d=start('A',4,1,0x01,0x0190,9,[])
    brief(e,d,'orders5')
    e.key('SPACE',2400)
    e.poke('kills+2',1); e.poke('score_n',1); e.poke('score_t',0x52,0)   # the tanker: 8200 GRT
    e.poke('time_scale',4)
    for i in range(60):
        e.w(10)
        if e.b('bn_st')&0x40: break
    e.poke('time_scale',0); calm(e); save(e,d,'ann')
    hpage(e,d,'h1')
    e.poke('kills+4',1); e.poke('score_n',2); e.poke('score_t',0x59,0); hpage(e,d,'h2')
    for i in range(80):
        e.poke('sub_x',0xA0,0x0F); e.poke('sub_y',0x48,0xEE); e.poke('sub_spd',0,0); e.poke('telegraph',1); e.poke('time_scale',3); e.w(20)
        if e.b('mis_result'): break
    e.w(2500); save(e,d,'deb')
    e.key('SPACE',100); e.w(700); save(e,d,'uni5'); e.p.kill()
if 'B' in parts:
    e,d=start('B',35,5,0xFF,0x0E1A,87,[4,6,8,11,16,19,22,26,29,32])
    e.key('UP',30); e.key('SPACE',400); save(e,d,'uni35'); e.p.kill()
if 'C' in parts:
    e,d=start('C',13,2,0x07,0x0700,30,[4,6,11],[1,2,1,1,3,1,1,2,1,1,1,2,1,1])
    for _ in range(2): e.key('UP',30)
    e.key('SPACE',400); save(e,d,'log'); e.p.kill()
if 'D' in parts:
    e,d=start('D',8,2,0x07,0x0500,20,[4,6]); brief(e,d,'orders9'); e.p.kill()
