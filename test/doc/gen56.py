# 2026-12-19 sinking ship: flames out at SH_SINK 80 at every zoom (manual fig 58/c v56_*_sinkx1/x4 = z0_090/z1_090). run: L=hu|en python3 test/doc/gen56.py; /tmp/run.sh /tmp/sk/g.src OUT
LANG=__import__("os").environ.get("L","hu")
import sys; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
s=S(LANG).boot().train(5); s.w(600); s.k(46,600); s.k(46,600); s.w(1500)
v=int((19-45)/360*65536)&0xFFFF
s.p('w16 peri_rel %d'%v).w(30).shot('base')
s.p('peeks ships 40','peeks ships+40 40','peeks zoom 1')
for z in (0,1):
  for sk in (0,40,70,90,120,160,200):
    for i in range(6): s.p('pokes ships+12 %d'%sk,'pokes zoom %d'%z).w(2)
    s.shot('z%d_%03d'%(z,sk))
open('/tmp/sk/g.src','w').write('\n'.join(s.o)+'\n')
