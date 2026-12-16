# gun sight (2026-12-16): dg22_hu / dg22_en
import sys; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
for l in ('hu','en'):
    s=S(l).boot().train(5); s.k(46,300); s.w(2100)
    v=int((19-45)/360*65536)&0xFFFF
    s.p('w16 peri_rel %d'%v).w(30).k('0A',3,80).shot('sight')
    s.p('w16 gs_rng 2000').w(10).k(46,1,6).w(10).shot('flash').w(40).shot('fly').w(14).shot('hit').w(80).shot('fire')
    s.p('w16 gs_rng 1400').w(10).k(46,1,6).w(58).shot('short')
    s.w(60).p('w16 gs_rng 2950').w(10).k(46,1,6).w(100).shot('over')
    s.save('dg22_'+l)
