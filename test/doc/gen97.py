# manual pictures of BUILD 297, recognition chapter (no text in them, one set for both languages): v97_id_<type>[_n].png,
# v97_ang_<type>_<deg>.png, v97_dist_<km>.png : python3 test/doc/gen97.py   (needs /tmp/dt/pf.py, tesztrobot); prints the widths on the screen
# the pages with text: python3 test/doc/gen97t.py hu|en
import sys; src = open('/tmp/dt/pf.py').read().split("for n in sc or SC")[0]; sys.argv = ['x', 'new']; exec(src)
from PIL import Image, ImageChops
O = '/tmp/sub/docs/img/'; X, Y = 32000, 32000
def pic(ty, dist, head, hr=12, zoom=1, mis=9, rel=0):
    e.poke('torps', *[0] * 48); e.poke('mis_no', mis); e.poke('sky_on', 0); e.poke('aid_aim', 0); e.poke('aid_map', 0)
    P(X, Y, 0, hr=hr, dep=12, rel=rel, ships=((ty, 0, -dist),), zoom=zoom); e.poke('pal_idx', 255)
    hold = lambda: [e.poke('ships+%d' % k, *v) for k, v in ((8, (head, head)), (3, (X & 255, X >> 8)), (6, ((Y - dist) & 255, (Y - dist) >> 8)), (10, (0, 0)), (32, (9,)), (28, (0,)), (17, (200,)), (12, (0, 0, 0)))]
    hold(); e.poke('force_full', 2); e.w(20)
    for _ in range(3): hold(); e.poke('sub_depth', 0, 12); e.poke('peri_rel', 0, rel); e.w(10)
    e.shot('p'); return Image.open(d + '/p.png').convert('RGB')
T = (('merchant', 1, 9), ('tanker', 2, 9), ('destroyer', 3, 9), ('torpboat', 4, 9), ('esub', 9, 9), ('hospital', 8, 9), ('allysub', 5, 9), ('arethusa', 6, 9), ('dido', 6, 30), ('allydd', 7, 9))
def day(h):                                                     # the palette follows the clock with the next minute
    pic(1, 2000, 64, hr=h); e.poke('clk_sec', 58); e.w(300)
if __name__ == '__main__':
    crop = lambda im, y0=124, y1=200, w=132: im.crop((234 - w, y0, 234 + w, y1))
    day(12)
    for n, t, m in T: crop(pic(t, 2500, 64, mis=m, rel=3)).save(O + 'v97_id_%s.png' % n)
    for n, t in (('merchant', 1), ('destroyer', 3)):
        for a, h in ((0, 128), (30, 107), (60, 85), (90, 64)): crop(pic(t, 2500, h, rel=3)).save(O + 'v97_ang_%s_%d.png' % (n, a))
    for k in (1, 2, 4, 6): pic(1, k * 1000, 64).crop((234, 100, 534, 230)).save(O + 'v97_dist_%d.png' % k)
    for n, t, m in T:                                           # width at X4 in game pixels (the cross is 80 wide)
        pic(t, 2000, 64, mis=m); w = e.w16('rs_l'); print(n, w, 'cross at %.1f km, one arm at %.1f km' % (2 * w / 80, 2 * w / 30), flush=True)
    day(23)
    for n, t, m in T[:4] + T[5:6]: crop(pic(t, 2500, 64, hr=23, mis=m, rel=3)).save(O + 'v97_night_%s.png' % n)
    e.p.kill()
