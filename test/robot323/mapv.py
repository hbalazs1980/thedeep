# mapv.py lang ram: on the TAB chart Y and V close it and switch the view; TAB, ESC, M, N, arrows as before
import sys; sys.path.insert(0,'/tmp/dt'); from nlib2 import *
lang,ram=sys.argv[1],int(sys.argv[2]); e=game(ram,lang,None,'mapv'+lang,stop='menu'); A=[]; W=e.W
e.goto(0); e.key('SPACE',400); 
for _ in range(2): e.key('DOWN',60)
e.key('SPACE',900+W)
for i in range(10):
    if e.b('title_mode')==0 and e.b('mus_tune')==e.SYM['tune_buf']&255: break
    e.key('SPACE',900+W)
e.w(200); m=lambda:(e.pk2('map_on')[0],e.b('ext_view'))
def T(k,want): e.key(k,150+W); r=m(); print('  ' if r==want else 'XX',k,r,want)
print('mode',e.b('game_mode'))
T('TAB',(1,0)); T('M',(1,0)); T('N',(1,0)); T('LEFT',(1,0)); T('Y',(0,2)); shot(e,A); T('TAB',(1,2)); T('Y',(0,0)); T('TAB',(1,0)); T('V',(0,1)); shot(e,A); T('TAB',(1,1)); T('ESC',(0,1)); T('V',(0,0)); T('TAB',(1,0)); T('TAB',(0,0)); shot(e,A)
shots(A,'/tmp/dt/mv%s.png'%lang); e.p.kill()
