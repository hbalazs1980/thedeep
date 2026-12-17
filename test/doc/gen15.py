# gun sight (2026-12-16): dg22_hu / dg22_en
# timing drifts with code changes: pick the frames that show the flash (fla..fly)
# and the splash (sh*, ov*); last pick (2026-12-17, grey gun): flash = fla, short = sh4 (EN sh5), over = ov8; the hit is random:
# fig 5/a fire = dg23 "two"
import sys; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
for l in ('hu','en'):
    s=S(l).boot().train(5); s.k(46,300); s.w(2100)
    v=int((19-45)/360*65536)&0xFFFF
    s.p('w16 peri_rel %d'%v).w(30).k('0A',3,80).shot('sight')
    s.p('w16 gs_rng 2000').w(10).k(46,1,6).w(20).shot('fla').w(10).shot('flb').w(10).shot('flc').w(10).shot('fly').w(14).shot('hit').w(80).shot('fire')
    s.p('w16 gs_rng 1400').w(10).k(46,1,6)
    for i in range(8): s.w(12).shot('sh%d'%i)
    s.w(30).p('w16 gs_rng 2950').w(10).k(46,1,6)
    for i in range(10): s.w(12).shot('ov%d'%i)
    s.save('dg22_'+l)
