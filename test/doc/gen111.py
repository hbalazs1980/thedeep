# manual pictures of BUILD 311, recognition chapter (no text): v111_id_{schooner,fishing,lifeboat}.png as gen97.py does, ingame/{schooner,fishing,lifeboat}.png
# : python3 test/doc/gen111.py   (needs /tmp/dt/pf.py, tesztrobot); the pages with text: gen111t.py hu|en moon|ultra|boats|sch
import sys; src = open('/tmp/dt/pf.py').read().split("for n in sc or SC")[0]; sys.argv = ['x', 'new']; exec(src)
from PIL import Image
O = '/tmp/sub/docs/img/'; X, Y = 32000, 32000
def pic(fl, dist, head, hr=12, rel=0):
    e.poke('torps', *[0] * 48); e.poke('mis_no', 9); e.poke('sky_on', 0); e.poke('aid_aim', 0); e.poke('aid_map', 0)
    P(X, Y, 0, hr=hr, dep=12, rel=rel, ships=((10, 0, -dist),), zoom=1); e.poke('pal_idx', 255)
    hold = lambda: [e.poke('ships+%d' % k, *v) for k, v in ((8, (head, head)), (3, (X & 255, X >> 8)), (6, ((Y - dist) & 255, (Y - dist) >> 8)), (10, (0, 0)), (32, (9,)), (28, (90,)), (17, (fl,)), (12, (0, 0, 0)))]
    hold(); e.poke('force_full', 2); e.w(20)
    # another kind's picture first: the size and picture of the last one in the table win (evt.asm ev_kd)
    for _ in range(9): hold(); e.poke('sub_depth', 0, 12); e.poke('peri_rel', 0, rel); e.w(10)
    e.shot('p'); return Image.open(d + '/p.png').convert('RGB')
K = (('schooner', 2, 1100), ('fishing', 34, 500), ('lifeboat', 66, 120))
pic(2, 2000, 64, hr=12); e.poke('clk_sec', 58); e.w(300)
for n, f, near in K:
    pic(f, 2500, 64, rel=3).crop((102, 124, 366, 200)).save(O + 'v111_id_%s.png' % n)
    pic(f, near, 64).crop((84, 70, 684, 220)).save(O + 'ingame/%s.png' % n)
for n, f, near in K:
    pic(f, 1000, 64); w = e.w16('rs_l'); print(n, w, 'cross at %.2f km' % (w / 80), e.b('ty_tab+77'))
e.p.kill()
