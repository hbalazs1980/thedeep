# warp.py lang : manual figure 28/c: orders page and radio line of a mission against warships; then Ultra and the survivors
import sys; sys.path.insert(0,'/tmp/dt'); from nlib2 import *
from PIL import Image
lang=sys.argv[1]; A=[]; e=game(1024,lang,16,'wp'+lang,stop='menu')
def pic(n):
    e.shot('q'); Image.open(e.d+'/q.png').convert('RGB').save('/tmp/sub/docs/img/v356_%s_%s.png'%(lang,n))
e.goto(0); e.key('SPACE',900); e.key('SPACE',1500); e.key('SPACE',900); pic('ord17')
for i in range(6):
    if e.b('title_mode')==0 and e.b('mus_tune')==e.SYM['tune_buf']&255: break
    e.key('SPACE',900)
e.w(300); e.poke('sub_depth',0,0); pos(e,30000,30000); e.poke('conv_wait',2,0); e.w(150); pic('war17')
for m in range(14):
    n=e.b('rl_n'); t=e.w16('mis_elapsed')
    while e.w16('mis_elapsed')<t+1: clean(e); e.poke('air_st',0); e.poke('sub_depth',0,4); e.poke('time_scale',2); e.w(20)
    if e.b('rl_n')!=n: e.poke('time_scale',0); e.w(10); shot(e,A)
e.key('H',200); shot(e,A); shots(A[:12],'/tmp/dt/wp_%s.png'%lang); print(len(A)); e.p.kill()
