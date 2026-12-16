# menus after the KIKÉPZÉS split and BACK items (Balazs 19:22/19:23)
import sys; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
for l in ('hu','en'):
    s=S(l).boot()
    s.k(46,60).shot('mode')
    s.k(46,300).shot('tm1')
    for _ in range(5): s.k(39,30)
    s.k(46,100).shot('tm2').k(39,30).k(39,30).k(46,100).shot('back')
    s.save('dg17_'+l)
    s=S(l).boot().train(6); s.shot('l7')
    s.save('dg18_'+l)
