# r323.py part : the realism rules of BUILD 323 (real.asm)
import sys; sys.path.insert(0,'/tmp/nv')
from film import *
part=sys.argv[1]; lang=sys.argv[2] if len(sys.argv)>2 else 'hu'; X=32000
if part=='menu':
    e=game(1024,lang,1,'rm'+part,stop='menu')
    S=[]
    e.goto(4); e.key("SPACE",200); shot(e,S)
    e.goto(6); e.key('SPACE',150); shot(e,S); e.goto(6); e.key('SPACE',150); shot(e,S)
    v=lambda:(e.b('difficulty'),e.b('tf_on'),e.b('bow_sw'),e.b('oil_sw'),e.b('dr_sw')); print('start',v())
    for i in range(4): e.goto(i); e.key('SPACE',150); print('line',i,v(), open(e.d+'/thedeep.key','rb').read()[:2])
    shot(e,S); e.goto(4); e.key('SPACE',150); e.goto(5); e.key('SPACE',150); 
    for i in range(3): e.goto(0); e.key('SPACE',150); print('diff',v(), open(e.d+'/thedeep.key','rb').read()[:2])
    shot(e,S); e.key('ESC',200); shot(e,S)
    shots(S,'/tmp/r/r323menu_%s.png'%lang)
else:
    e=game(1024,lang,9,'r'+part); noconv(e); clr(e); calm(e); hour(e,12); 
    for d in (0,1,2):
        e.poke('difficulty',d); e.poke('dr_sw',0); e.poke('bow_sw',32 if d else 0)
        exec(open('/tmp/dt/r323_%s.py'%part).read())
e.p.kill()
