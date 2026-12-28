# manual pictures of BUILD 335 (the torpedo wake): python3 test/doc/gen335.py hu|en   (needs tesztrobot in /tmp/dt, film.py in /tmp/nv)
#  v335_<lang>_wake1, 2 : our torpedo running away, 200 m and 450 m off, from the bridge; _wake3 : at night; _wake4 : an enemy torpedo crossing ahead
#  _fan : a salvo of three in the periscope at X4; _tbow : dead ahead, course 042
import sys, shutil, math
sys.path.insert(0, '/tmp/nv'); from film import *
lang = sys.argv[1]; e = game(1024, lang, 9, 'g335' + lang); noconv(e); calm(e)
def torp(k, x, y, h, run): x = int(x); y = int(y); r = 4570 - run; e.poke('torps+%d' % (12 * k + 2), 0, x & 255, x >> 8, 0, y & 255, y >> 8, h & 255, r & 255, r >> 8, 0); e.poke('torps+%d' % (12 * k), 1)
def sc(n, h, dep, zoom, ts, shp=(1, 0, -1500), hd=0, w=24):
    hour(e, h); clr(e); [e.poke('torps+%d' % (12 * k), 0) for k in range(4)]
    boat(e, 32000, 48000, hd, dep, 2, 1); e.poke('peri_up', 1); e.poke('zoom', zoom); shp and ship(e, 0, shp[0], 32000 + shp[1], 48000 + shp[2], 64, 4); e.w(60); quiet(e)
    boat(e, 32000, 48000, hd, dep, 2, 1); e.poke('peri_up', 1); e.poke('zoom', zoom)
    for k, t in enumerate(ts): torp(k, *t)
    e.w(w); e.shot('t'); shutil.copy(e.d + '/t.png', '/tmp/sub/docs/img/v335_%s_%s.png' % (lang, n))
def fire(n, h, dep, zoom, t, shp=(1, 0, -1500), hd=0, sal=1, rel=0):        # fired by us; the view is turned aside, so that the line does not cover it
    sc('x', h, dep, zoom, (), shp, hd); e.poke('tubes', 255, 255, 255, 255); e.poke('salvo_n', sal - 1); e.poke('tf_on', 0); e.key('SPACE', 30); e.poke('peri_rel', 0, rel & 255); e.w(t - 60); e.poke('peri_rel', 0, rel & 255); e.w(30); e.shot('t')
    shutil.copy(e.d + '/t.png', '/tmp/sub/docs/img/v335_%s_%s.png' % (lang, n))
fire('wake1', 11, 4, 0, 230, rel=-6); fire('wake2', 11, 4, 0, 400, rel=-6); fire('wake3', 23, 4, 0, 300, rel=-6)
sc('wake4', 11, 12, 0, [(32150, 47750, 64, 600)], (4, -900, -1900)); fire('fan', 11, 12, 1, 350, sal=3); fire('tbow', 11, 4, 0, 260, (1, 700, -1300), 30)
import os; os.remove('/tmp/sub/docs/img/v335_%s_x.png' % lang); e.p.kill()
