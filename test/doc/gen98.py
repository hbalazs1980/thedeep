# manual pictures of BUILD 298: v98_<lang>_<name>.png (bottom, director, coast targets, crew) : python3 test/doc/gen98.py hu|en a|b   (needs /tmp/dt/nlib.py, tesztrobot)
import sys, shutil
sys.path.insert(0, '/tmp/dt'); from nlib import *
lang, part = sys.argv[1], sys.argv[2]; e = game(1024, lang, 12 if part == 'a' else 4, 'g98' + part)
def save(n): e.shot(n); shutil.copy(e.d + '/%s.png' % n, '/tmp/sub/docs/img/v98_%s_%s.png' % (lang, n)); print(n, flush=True)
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
if part == 'a':                                                  # director, analysis with estimate, crew
    warp(e, 4); clr(); day(12, 5, 58); e.w(200)
    def st(): at(32000, 32000, 0, 12); e.poke('peri_up', 1); ship(1, 32000, 30000, 85); e.poke('msg_timer', 1, 0)
    st(); e.w(60); Z(1)
    for i, n in enumerate(('type', 'angle', 'range', 'speed', 'ready')):
        for _ in range(4):
            if e.b('td_f') == i + 1: break
            e.key('28', 20)
        st()
        if n == 'angle': e.poke('td_an', 6)
        if n == 'range': e.poke('td_rg', 20)
        st(); e.w(40); n != 'ready' and save('td_' + n)
    def g(rel): st(); e.poke('sub_head', 0, 6); e.poke('peri_rel', 0, rel); ship(1, 32000, 30000, 85, 8)
    for _ in range(3): g(250); e.w(20)
    save('td_gate'); Z(0)
    for _ in range(3): g(0); e.w(20)
    save('td_gate1'); g(0); e.key('SPACE', 60)
    e.poke('tg_cnt', 2); e.poke('mis_result', 1)
    for _ in range(60):
        e.w(100)
        if e.b('pic_on'): break
    e.w(700); save('deb')
    for i in range(5): e.key('SPACE', 700); save('deb%d' % i)
else:                                                            # bottom, coast
    e.poke('clk_hour', 12); at(15900, 6700, 192, 36); e.poke('ballast', 190); e.poke('engine', 0)
    for i in range(80):
        e.w(50)
        if e.b('bt_on'): break
    e.w(20); save('bottom'); e.key('Q', 60); save('noisy'); e.key('A', 60)
    X, Y = 59 * 256, 13 * 256; e.poke('ballast', 100)
    f = lambda: at(X + 2200, Y, 192)
    dl(12, 1, f); e.poke('tg_ms', 1); e.poke('msg_timer', 1, 0); e.w(20); save('bridge'); B(); f(); e.w(40); save('bridge4'); B()
    for k in range(60):
        f(); e.w(20)
        if e.b('tg_ms') & 128: break
    e.w(20)                                                      # (the picture of the battery: gen99.py e)
    D = (229 * 256, 217 * 256); f = lambda: at(D[0], D[1] - 1800, 128)
    dl(12, 3, f); B(); f(); e.poke('msg_timer', 1, 0); e.w(40); save('depot4'); e.poke('tg_h+3', 0x84); f(); e.poke('msg_timer', 1, 0); e.w(60); save('depotfire'); e.poke('tg_h+3', 0); B()
    at(X + 4000, Y + 3000, 192); e.w(60); e.key('TAB', 300); e.key('N', 200); save('map'); e.key('TAB', 100)
    e.poke('tg_ms', 1); f = lambda: at(X + 2000, Y, 192); dl(23, 12, f); day(23, 14, 58); e.poke('msg_timer', 1, 0); e.w(110); save('trainmsg')
    f = lambda: at(X + 1500, Y, 192); B(); day(23, 0, 20); f(); e.poke('msg_timer', 1, 0); e.w(40); save('train4'); B()
    e.poke('tg_h', 5); e.key('G', 60)
    for k in range(40):
        day(23, 0, 30); f(); e.poke('gs_rng', 1500 & 255, 1500 >> 8); e.poke('gun_ammo', 50); e.w(12)
        if k == 0: e.poke('msg_timer', 1, 0); e.w(30); save('gun')
        e.key('SPACE', 1)
        for _ in range(20):
            e.w(6)
            if e.b('tg_h') & 128: break
        if e.b('tg_h') & 128: break
    e.w(15); save('boom'); e.key('G', 60); f(); B(); f(); e.poke('msg_timer', 1, 0); e.poke('tg_fl', 0); e.w(60); save('down4')
e.p.kill()
