# 2026-12-19 BUILD 220 manual figures: dock label on the bridge, K page (T/ERASE),
# promotion line on the uniform page, auto-save slot page (all 5 slots full).
# run: python3 test/doc/gen57.py; then (per lang) /tmp/run.sh test/c57a_<l>.src OUT  (shots k, g0, f1)
# and the c57b_<l>.src run with five other-captain .sav files copied in first (shot e5).
import sys; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
def start(l):
    s=S(l).boot(); s.k(46,60)
    for _ in range(3): s.k(39,30)
    s.k(46,100); s.k(46,150)
    for c in ('0E','0E','0E'): s.k(c,20)
    s.k('3E',300)
    for i in range(5): s.k(46,250)
    s.noTour(); s.w(200); return s
for l in ('hu','en'):
    s=start(l); s.w(500); s.shot('g0'); s.k('32',150); s.shot('k'); s.k('1F',150)
    s.p('pokes mis_result 1'); s.w(500)
    for i in range(7): s.k(46,300)
    for i in range(4): s.k(46,250)
    s.noTour(); s.w(200); s.shot('g1')
    s.p('pokes mis_result 1'); s.w(500)
    for i in range(7): s.shot('f%d'%i); s.k(46,300)
    s.save('c57a_'+l)
    s=start(l); s.p('pokes mis_result 1'); s.w(500)
    for i in range(7): s.shot('e%d'%i); s.k(46,300)
    s.save('c57b_'+l)
