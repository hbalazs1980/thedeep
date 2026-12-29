# ireplay.py ram : a mission, back to the menu, the intro again from the HISTORY page, then the career mission once more: code2 must be as in the file at first, and the game must run
import sys; sys.path.insert(0,'/tmp/dt'); from nlib2 import *
ram=int(sys.argv[1]); S=128==ram; e=game(ram,'hu',9,'irp%d'%ram); f=open('/tmp/sub/build/dat/code2.bin','rb').read(); A=[]
def diff():
    sx=e.b('seg_x'); m=[]
    for a in range(0,len(f),256): m+=[int(x,16) for x in e.c('ppeek %X %X'%(sx*0x4000+a,min(256,len(f)-a)))[-1].split()]
    return sum(x!=y for x,y in zip(m,f))
shot(e,A); print('game',e.b('title_mode'),'loop',e.w16('loop_cnt'),'differs',diff())
e.key('ESC',100); shot(e,A); e.key('M',1500 if S else 700); shot(e,A); print('menu',e.b('title_mode'))
e.goto(3); e.key('SPACE',700 if S else 300); e.goto(3); e.key('SPACE',900 if S else 400); shot(e,A); e.key('SPACE',2)
for i in range(1500):
    e.w(1)
    if e.b('scr_n16')==19: break
e.w(420); shot(e,A)
for i in range(400):
    e.w(1)
    if e.b('scr_n16')!=19: break
print('ended',i,'code2 differs',diff()); e.w(700 if S else 400); shot(e,A); e.key('ESC',500); e.goto(0); e.key('SPACE',1500)
for i in range(12):
    if e.b('title_mode')==0 and e.b('mus_tune')==e.SYM['tune_buf']&255: break
    e.key('SPACE',900 if S else 700)
e.w(300); shot(e,A); a=e.w16('loop_cnt'); e.key('TAB' if 'TAB' in __import__('emu').K else 'P',200); shot(e,A); e.w(100); print('loops',e.w16('loop_cnt')-a,'mode',e.b('title_mode'))
shots(A,'/tmp/dt/irp_%d.png'%ram); e.p.kill()
