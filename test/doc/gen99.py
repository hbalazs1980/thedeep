# manual pictures of BUILD 299: v99_<lang>_<name>.png (schooners, escorts in pairs, newspaper) : python3 test/doc/gen99.py hu|en a|b|c|d|e   (needs /tmp/dt/nlib.py, tesztrobot)
import sys, shutil
sys.path.insert(0, '/tmp/dt'); from nlib import *
lang, part = sys.argv[1], sys.argv[2]; e = game(1024, lang, {'a': 12, 'b': 11, 'c': 5, 'd': 9, 'e': 4}[part], 'g99' + part)
def save(n): e.shot(n); shutil.copy(e.d + '/%s.png' % n, '/tmp/sub/docs/img/v99_%s_%s.png' % (lang, n)); print(n, flush=True)
def clr():
    for i in range(16): e.poke('ships+%d' % (34 * i), 0)
def ship(ty, x, y, hd=64, spd=0):
    if not e.b('ships'): e.poke('ships', *[0] * 34)          # (zeroed again its distance is 0 for a second: a huge ship)
    e.poke('ships+3', x & 255, x >> 8); e.poke('ships+6', y & 255, y >> 8); e.poke('ships+8', hd, hd); e.poke('ships+10', 0, 8 if spd else 0); e.poke('ships+30', 40); e.poke('ships+32', 1); e.poke('ships+27', 200); e.poke('ships', ty)
def at(x, y, brg, dep=4):
    e.poke('fog', 0); e.poke('sea_state', 0); e.poke('wx_t', 200); pos(e, x, y); clean(e); e.poke('sub_head', 0, brg); e.poke('sub_spd', 0, 0); e.poke('telegraph', 1); e.poke('sub_depth', 0, dep); e.poke('ballast', 100 if dep < 6 else 128); e.poke('sub_vz', 0, 0); e.poke('peri_rel', 0, 0)
def Z(v):
    if e.b('zoom') != v: e.key('N', 40)
def B():
    e.key('B', 40)
def dl(h, m, f):                                                   # hour and its palette (it follows the clock with the next minute)
    f(); day(h, m, 58); e.w(150); f(); e.w(260); f()
def day(h, m=0, s=0): e.poke('clk_hour', h); e.poke('clk_min', m); e.poke('clk_sec', s)
e.poke('conv_wait', 0xF0, 0x7F); clr()
def sch(x, y, fl=0, hd=64):                                        # schooner in slot 15
    if not e.b('ships+510'): e.poke('ships+510', *[0] * 34)
    e.poke('ships+513', x & 255, x >> 8); e.poke('ships+516', y & 255, y >> 8); e.poke('ships+518', hd, hd); e.poke('ships+540', 2); e.poke('ships+542', 1); e.poke('ships+527', fl); e.poke('ships+510', 10)
if part == 'a':                                                  # schooners
    f = lambda d, fl=0, n=0: (at(32000, 32000, 0), sch(32000 + n, 32000 - d, fl or e.b('ships+527')))
    dl(12, 5, lambda: f(1900)); e.poke('ships+527', 0); f(1900); e.poke('msg_timer', 1, 0); e.w(30); save('seen')
    B(); f(1900); e.poke('msg_timer', 1, 0); e.w(60); f(1900); e.w(20); save('sch4'); f(700); e.w(40); f(700); e.w(20); save('near4')
    f(2500, 0, 60); e.w(40); f(2500, 0, 60); e.w(20); save('far4'); B()
    e.poke('ships+510', 0); f(1500, 3); e.poke('gun_ammo', 40); e.key('G', 60); e.poke('ships+510', 0); e.w(20); e.poke('msg_timer', 1, 0); f(1500, 3)
    for k in range(60):
        e.w(4)
        if e.b('ships+527') & 4: break
    e.w(24); f(1500); e.w(6); save('trapmsg')
    for k in range(200):
        f(1500)
        if e.b('ships+543') and not e.b('flash_t') and k > 3: break
        e.w(5)
    save('trap')
    e.key('G', 40); e.poke('ships+510', 0); e.w(20); f(1300, 2); e.key('G', 60)
    for k in range(30):
        f(1300); e.poke('gs_rng', 1300 & 255, 1300 >> 8); e.w(8); e.key('SPACE', 1)
        for _ in range(16):
            e.w(6)
            if e.b('ships+541'): break
        if e.b('ships+541'): break
    e.w(40); save('stop')
elif part == 'b':                                                # escorts in pairs: two pictures of the outside / panel chart
    e.poke('difficulty', 2); e.poke('clk_hour', 12); at(32000, 28000, 0, 45); e.poke('telegraph', 2)
    for i, (dx, dy) in enumerate(((-900, -1500), (1700, 600))):
        o = 34 * i; x, y = 32000 + dx, 28000 + dy
        for q, v in ((3, (x & 255, x >> 8)), (6, (y & 255, y >> 8)), (8, (128, 128)), (10, (0, 15)), (30, (17,)), (32, (1,)), (29, (i * 7,)), (1, (1,)), (0, (3,))): e.poke('ships+%d' % (o + q), *v)
    for k in range(400):
        clean(e); e.poke('sub_depth', 0, 45); e.poke('sub_vz', 0, 0); e.poke('ballast', 128); e.poke('sub_spd', 0, 3); e.w(8)
        l = e.pk3('pr_l', 2)
        if l[0] | l[1]: break
    e.poke('msg_timer', 1, 0); e.w(30); save('pair')
    for k in range(60): clean(e); e.poke('sub_depth', 0, 45); e.poke('sub_vz', 0, 0); e.w(12)
    e.key('TAB', 300); e.key('N', 100); e.key('N', 100); save('pairmap')
elif part == 'e':                                                # the coast battery (beside the bridge at 59, 13), sprite pictures
    X, Y = 59 * 256, 13 * 256; f = lambda: at(X + 2300, Y - 256, 192)
    dl(12, 1, f); B()
    for k in range(200):
        f(); e.poke('ships+510', 0)
        if e.b('tg_mf') and not e.b('flash_t'): break
        e.w(4)
    f(); e.w(30); e.poke('tg_mf', 40); e.w(6); save('battery'); B()
    from PIL import Image
    D = '/tmp/sub/docs/img/'; shutil.move(D + 'v99_%s_battery.png' % lang, D + 'v98_%s_battery.png' % lang)
    if lang == 'hu': Image.open(D + 'v98_hu_battery.png').crop((84, 50, 684, 200)).save(D + 'ingame/battery.png')
else:                                                            # the newspaper: a smashed convoy, and a warship sunk with little tonnage
    M = {'c': (14, 1, 0, 0, 1), 'd': (212, 4, 3, 1, 0)}[part]
    if part == 'd': [e.poke('car_log+%d' % (4 * i), 160, 0, 3, 1) for i in range(9)]
    if part == 'c': [e.poke('car_log+%d' % (4 * i), 30, 0, 1, 1) for i in range(5)]
    e.poke('score_n', M[1]); e.poke('score_t', M[0], 0); e.poke('kills+1', M[2], M[3], M[4]); e.poke('air_k', 1); e.poke('mis_result', 1)
    for i in range(9):
        e.w(260)
        if e.pk3('nw_ty', 4) == [6, 7, 3, 4]: break
        e.key('SPACE', 60)
    e.w(100); save('news' + part)
    e.key('SPACE', 500); e.key('SPACE', 500); save('next' + part)
    for i in range(3): e.key('SPACE', 400); save('next%s%d' % (part, i))
e.p.kill()
