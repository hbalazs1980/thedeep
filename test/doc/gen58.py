# 2026-12-20 enemy torpedoes on the TAB chart in red (ours white): manual fig 21/g (v58_*_etorp = shot m)
import sys; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
for l in ('hu','en'):
    s=S(l).boot().train(9); s.w(600); s.k(46,600); s.k(46,600); s.w(1500)
    s.p('pokes sub_depth+1 12','pokes ballast 128'); s.w(50)
    s.k('46',30)                         # our torpedo
    s.p('pokes torps+12 1 0 0 0x00 0x24 0 0x00 0xCC 0x20 0 0x10 0x80')   # an enemy one
    s.w(160)
    s.k('17',100); s.k('00',60); s.k('00',80); s.shot('m'); s.p('peeks torps 24','peeks sub_x 4')
    s.save('t58_'+l)
