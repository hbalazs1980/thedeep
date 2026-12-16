# gun sight frame, two fires, target sinking (2026-12-16): dg23_hu / dg23_en
import sys; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
for l in ('hu','en'):
    s=S(l).boot().train(5); s.k(46,300); s.w(2100)
    v=int((19-45)/360*65536)&0xFFFF
    s.p('w16 peri_rel %d'%v).w(30).k('0A',3,80).shot('frame')
    t=0
    for i in range(14):
        rng=int(2100-0.17*t)//25*25
        off=(-450 if i%2==0 else 450)
        s.p('w16 gs_rng %d'%rng).p('w16 peri_rel %d'%((v+off)&0xFFFF)).w(4).k(46,1,6).w(110); t+=130
        if i==5: s.shot('two'); s.p('pokes ships+31 30')
    s.w(30).shot('sink')
    s.save('dg23_'+l)
