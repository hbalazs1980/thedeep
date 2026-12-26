# manual pictures of BUILD 313: gun and Lewis sights, depth charges in the outside view, ship before land
# python3 test/doc/gen113.py hu|en a|b|c      (needs tesztrobot in /tmp/dt, film.py in /tmp/nv)
import sys, shutil
sys.path.insert(0, '/tmp/nv'); from film import *
lang, part = sys.argv[1:3]; X = 32000; e = game(1024, lang, 9 if part != 'c' else 4, 'g113' + part); noconv(e); clr(e); calm(e); hour(e, 10)
IMG = '/tmp/sub/docs/img/'
def save(n, msg=False):
    if not msg: e.poke('msg_timer', 1, 0); e.w(14)
    e.shot(n.split('_')[-1]); shutil.copy(e.d + '/%s.png' % n.split('_')[-1], IMG + n.replace('_', '_%s_' % lang, 1) + '.png'); print(n, flush=True)
if part == 'a':                                                  # the 12-pounder
    def aim(rng, st=0): boat(e, X, X, 32); e.poke('gs_rng', rng & 255, rng >> 8); ship(e, 0, 1, X + 1520, X - 1330, 64, 0, st); e.poke('peri_rel', 0, 3); e.w(20)
    aim(2000); e.key('G', 60); aim(2000); e.poke('msg_timer', 1, 0); e.w(20); save('v41_gsight')
    def fire(rng, n, key, frames, step=5):
        aim(rng); e.key('SPACE', 1)
        for i in range(frames):
            e.w(step)
            if key(): break
        else: print('??', n)
    fire(2000, 'gflash', lambda: e.b('gd_fl'), 40, 1); save('v41_gflash', True); e.w(200)
    said = lambda: 0 < e.b('sh_spl') < 46                       # the column at its highest
    e.poke('msg_timer', 1, 0); e.w(20); fire(1400, 'gshort', said, 300, 2); save('v41_gshort', True); e.w(200)
    e.poke('msg_timer', 1, 0); e.w(20); fire(2300, 'gover', said, 300, 2); save('v41_gover', True); e.w(200)
    for k in range(8):                                           # until one hits
        aim(2000); e.poke('gs_rng', 2020 & 255, 2020 >> 8); e.key('SPACE', 170); print(k, list(e.peek('ships+16', 16)))
        if e.b('ships+31'): break
    e.poke('ships+8', 64, 64); e.w(60); save('v41_gfire')
    e.poke('ships+18', 60); e.poke('ships+29', 158); e.poke('ships+31', 2); e.poke('ships+8', 64, 64); e.poke('ships+1', 2); e.w(30); e.poke('ships+8', 64, 64); save('v42_gsink')
if part == 'b':                                                  # the Lewis gun, an SM.79
    A = lambda: e.pk3('pa_st', 17); D = lambda: A()[4] | A()[5] << 8
    def look(): a = A(); v = int(math.atan2((a[11] | a[12] << 8) - e.w16('sub_x'), e.w16('sub_y') - (a[13] | a[14] << 8)) / 2 / math.pi * 65536) & 65535; e.poke('peri_rel', v & 255, v >> 8)
    boat(e, X, X); x, y = X + 500, X - 4200; P3(e, 'pa_st', 1, 0, 0, 60, 0, 16, 1, 0, 128, 0, 0, x & 255, x >> 8, y & 255, y >> 8)
    for i in range(300):
        e.w(5)
        if A()[1] and D() < 3000: break
    look(); e.key('J', 30); got = set()
    for i in range(1500):
        a = A(); d = D(); look(); py = e.pk3('pl_y')[0]; ay = e.b('mg_ay')
        if a[0] in (0, 4): break
        if py and abs(ay - py) > 1: e.poke('mg_ay', ay + (1 if py > ay else -1) * min(3, abs(py - ay)))
        e.w(3)
        if 's' not in got and d < 1800: got.add('s'); save('v43_msight'); continue
        if a[0] == 1 and d < 230 and 'n' not in got: got.add('n'); save('v45_mnear'); break
    print('near', A(), D(), got)
    e.w(400); x, y = X + 500, X - 3300; P3(e, 'pa_st', 1, 0, 0, 60, 0, 16, 1, 0, 128, 0, 0, x & 255, x >> 8, y & 255, y >> 8); fire = False
    for i in range(2500):
        a = A(); d = D(); look(); py = e.pk3('pl_y')[0]; ay = e.b('mg_ay')
        if a[0] == 0: break
        if py and abs(ay - py) > 1 and a[0] == 1: e.poke('mg_ay', ay + (1 if py > ay else -1) * min(3, abs(py - ay)))
        w = 200 < d < 1400 and a[0] == 1
        if w != fire: e.c(('down ' if w else 'up ') + K['SPACE']); fire = w
        e.w(2)
        if a[0] != got and a[0] > 1: print(i, a[0], d)
        if a[0] == 4 and 'f' not in got: got.add('f'); look(); e.c('down ' + K['SPACE']); e.w(16); save('v43_mfire', True); e.w(45); look(); e.w(5); save('v43_mfall', True); e.c('up ' + K['SPACE']); fire = False
        if a[0] == 4 and a[3] == 0 and 'k' not in got: got.add('k'); look(); e.w(60); save('v43_msink'); break
    e.c('up ' + K['SPACE']); print(got)
if part == 'c':                                                  # depth charges, damage where they burst, ship before the coast
    def put(ds):                                                 # list of (ahead, abeam, depth, set depth)
        v = []
        for al, ab, d, sd in ds: x, y = X + ab, X - al; v += [1, d, sd, x & 255, x >> 8, 0, y & 255, y >> 8]
        e.poke('dcs', *(v + [0] * (64 - len(v))))
    def sub(): boat(e, X, X, 0, 34, 2, 2)
    e.poke('difficulty', 1); sub(); e.key('V', 60); sub(); ship(e, 0, 3, X + 30, X - 30, 0, 12); e.w(40); sub()
    ship(e, 0, 3, X + 20, X - 35, 0, 12); put([(-32, 3, 26, 60), (-16, -3, 20, 60), (2, 3, 14, 60), (18, -3, 5, 60)]); e.w(30); save('v113_dcfall', True)
    clr(e); e.w(100); e.poke('dcs', *[0] * 64); e.w(100); sub(); e.poke('sec_cond', *[100] * 6); put([(27, 3, 27, 32), (-8, 3, 23, 60)])
    for i in range(60):
        e.w(3)
        if e.b('dcs') > 1: break
    e.w(10)
    for i in range(25):                                          # a picture with the alarm frame on
        e.w(1); e.c('shot q.ppm'); r = open(e.d + '/q.ppm', 'rb').read()[-768 * 600 * 3 + 768 * 300 * 3 + 60:][:3]
        if r[0] > 180 and r[1] < 60: break
    save('v113_dcburst', True); print(list(e.peek('sec_cond', 6)))
    e.poke('dcs', *[0] * 64); e.poke('sec_cond', 38, 100, 100, 100, 100, 100); e.poke('damage', 0); e.w(200); e.poke('sub_depth', 0, 34); save('v113_dcbow')
    e.poke('sec_cond', 100, 100, 100, 100, 35, 100); e.w(100); e.poke('sub_depth', 0, 34); save('v113_dcstern'); e.key('V', 60)
    hx, hy = 59 * 256 + 2300, 13 * 256 + 900
    for n, h in (('day', 10), ('night', 23)):
        clr(e); calm(e); hour(e, h); boat(e, hx, hy, 192, 4); ship(e, 0, 2, hx - 900, hy - 30, 0, 0); e.w(120); boat(e, hx, hy, 192, 4); e.w(20); save('v113_coast' + n)
    tr = lambda: (clr(e), calm(e), boat(e, 59 * 256 + 1500, 13 * 256, 192, 4))
    tr(); e.poke('tg_ms', 7); e.poke('tg_h', 0, 0, 0, 0); e.w(120); tr(); e.key('B', 30); tr(); e.poke('clk_min', 0); e.poke('clk_sec', 45); e.w(30); save('v113_train')
e.p.kill()
