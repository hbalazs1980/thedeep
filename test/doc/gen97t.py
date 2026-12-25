# manual pictures of BUILD 297: v97_<lang>_{tq,fail,fog}.png, v95_<lang>_flag comes from gen95.py : python3 test/doc/gen97t.py hu|en   (needs /tmp/dt/nlib.py)
import sys, shutil
sys.path.insert(0, '/tmp/dt'); from nlib import *
lang = sys.argv[1]; e = game(1024, lang, 4, 'g97')
def save(n): e.shot(n); shutil.copy(e.d + '/%s.png' % n, '/tmp/sub/docs/img/v97_%s_%s.png' % (lang, n))
# day fog, a freighter at 1.8 km in the periscope
for _ in range(2):
    clean(e); pos(e, 32000, 32000); e.poke('sub_head', 0, 0); e.poke('peri_rel', 0, 4); e.poke('sub_depth', 0, 11); e.poke('ballast', 128); e.poke('sub_vz', 0, 0); e.poke('sub_spd', 0, 0); e.poke('telegraph', 1)
    e.poke('peri_up', 1); e.poke('zoom', 1); e.poke('clk_hour', 10); e.poke('clk_sec', 58); e.poke('conv_wait', 0xF0, 0x7F); e.poke('sea_state', 0); e.poke('fog', 1); e.poke('msg_timer', 1, 0)
    for i in range(16): e.poke('ships+%d' % (34 * i), 0)
    x, y = 32000, 30200; e.poke('ships+3', x & 255, x >> 8); e.poke('ships+6', y & 255, y >> 8); e.poke('ships+8', 78, 78); e.poke('ships+10', 0, 0); e.poke('ships+32', 1); e.poke('ships+27', 200); e.poke('ships+1', 0); e.poke('ships', 1)
    e.poke('force_full', 2); e.w(300)
save('fog'); e.poke('ships', 0); warp(e, 3)
# five shots: a miss astern, two hits, a dud, one ahead
R = [(80, 3 << 4 | 1, 62, 200, 118), (20, 1 << 4 | 2, 71, 190, 30), (18, 7 << 4 | 2, 74, 192, 40), (12, 2 << 4 | 3, 48, 70, 20), (48, 3 << 4 | 3, 52, 60, 10)]
e.poke('th_rec', *[v for r in R for v in r]); e.poke('th_n', 5); e.poke('th_h', 2)
for o, v in ((0, 17), (11, 7)):
    for i in range(11): a = 'car_log+%d' % (4 * (o + i) + 1); e.poke(a, e.b(a) & 0xEF | (v >> i & 1) << 4)
e.poke('mis_result', 2)
for _ in range(60):
    e.w(100)
    if e.b('pic_on'): break
e.w(500); save('fail'); e.key('R', 700); e.key('SPACE', 300); save('tq'); e.p.kill()
