# scenes of BUILD 333-336: torpedo wake, seabed in the outside view, echo sounder zoom, chart messages, dock on the hydrophone, rudder tap, lessons 11-18
import sys; part = sys.argv[1]
if part[:2] == 'le':                      # a lesson, staged by les3.py : le12 = lesson 12
    NL = int(part[2:]); src = open('/tmp/dt/les3.py').read(); sys.argv = ['les3.py', str(NL - 1), 'hu']; sys.path.insert(0, '/tmp/dt'); exec(src[:src.index('cur=-1; t0=e.t')]); import film; e.d = e.out; F = film.Film(e)
    def upto(s, lim=20000):
        t = e.t
        while e.t - t < lim:
            n = e.b('tut_step')
            if n > 20: e.w(50); continue
            if n >= s: break
            h(n)
    e.w(1200)
    if NL == 11: upto(1); view_to(e.ships()[0]); upto(6); e.key('V', 300); F.start(part, '11. lecke: szökés a vadászok elől, a fenéken lapulva'); F.sec(7)
    if NL == 12:
        upto(3); e.poke('td_rg', 44); e.w(60); w = round(e.ships()[0]['dist'] / 100); tr = lambda i=0: i % 5 == 0 and setview(e.ships()[0]['brg']); tr(); e.w(40); F.start(part, '12. lecke: torpedóirányító célzási segéd nélkül'); F.sec(2.5, tr)
        for i in range(24):
            a = e.b('td_rg')
            if abs(a - w) < 2: break
            tr(); F.key('0' if a < w else '9', 9, 3)
        print('rg', a, w); F.sec(5, tr)
    if NL == 15:
        F.start(part, '15. lecke: térkép jelölésekkel …'); F.key('TAB', 50); F.key('N', 30); F.key('N', 125); F.end(); e.key('TAB', 400); print('step', e.b('tut_step'))
        F.start('le15b', '… és jelölések nélkül: csak amit mi magunk láttunk'); F.key('TAB', 50); [F.key('N', 125 if e.b('map_zoom') else 30) for _ in range(0)]; F.sec(5)
    if NL == 17: upto(2); F.start(part, '17. lecke: olajnyom, ha sérült a hajó'); F.sec(6)
    F.end(); print('step', e.b('tut_step')); e.p.kill(); sys.exit()
from film import *; K['ERASE'] = '2E'
Y = 48000; X = 32000
if part == 'lmenu':
    e = game(1024, 'hu', 9, 'nlm', stop='menu'); F = Film(e); e.goto(1)
    F.start('lmenu', 'Kiképzés: tizennyolc lecke, minden nehézséghez külön'); F.r(5); F.key('SPACE', 40); F.until(lambda: 0, 1); F.key('SPACE', 40)
    for p in range(3):
        for _ in range(5): F.key('DOWN', 8, 3)
        F.sec(.6); F.key('SPACE', 30)
    F.sec(2); F.end()
if part in ('wake', 'waken', 'fan'):
    e = game(1024, 'hu', 9, 'n' + part); F = Film(e); noconv(e); calm(e); night = part == 'waken'; fan = part == 'fan'
    hour(e, 23 if night else 11); clr(e); dep = 12 if fan else 4
    def st(): boat(e, X, Y, 0, dep, 2, 1); e.poke('peri_up', 1); e.poke('zoom', 1 if fan else 0); ship(e, 0, 1, X + (40 if fan else 200), Y - 1500, 64, 4)
    e.poke('bow_sw', 0); st(); e.w(60); quiet(e); st(); e.poke('tubes', *[255] * 4); e.poke('salvo_n', 2 if fan else 0); e.poke('tf_on', 0); e.w(30)
    F.start(part, {'wake': 'A torpedó útja: buborékos, lassan szétterülő nyom', 'waken': 'Éjszaka halványan dereng a torpedó habja', 'fan': 'Hármas sorozat a periszkópban, négyszeres nagyításban'}[part])
    F.sec(1); F.key('SPACE', 5)
    if not fan:
        for r in range(1, 7): e.poke('peri_rel', 0, -r & 255); F.r(3)
    F.sec(15 if part == 'wake' else 13 if fan else 9); F.end(); print(e.b('ships'))
if part == 'floor':
    e = game(1024, 'hu', 9, 'nfl'); F = Film(e); noconv(e); clr(e); calm(e); hour(e, 10); boat(e, X, Y, 0, 16, 3, 2); e.key('V', 60); e.poke('floor_d', 46); boat(e, X, Y, 0, 16, 3, 2); e.poke('engine', 0); e.w(400); boat(e, X, Y, 0, 16, 3, 2); quiet(e)
    F.start('floor', 'Oldalnézetben feltűnik a tengerfenék, ahogy közeledünk hozzá'); z = 16.0
    for i in range(330):
        z = min(45, z + .1); q = int(z * 256); e.poke('floor_d', 46); e.poke('sub_depth', q & 255, q >> 8); e.poke('sub_vz', 0, 0); e.poke('ballast', 128); F.r(1)
        if i == 240: F.cap('Közvetlenül a fenék fölött'); e.poke('telegraph', 1)
    F.end()
if part == 'hydock':
    e = game(1024, 'hu', 9, 'nhy'); F = Film(e); noconv(e); clr(e); calm(e); hour(e, 10); boat(e, 20000, Y, 0, 35, 2, 2)
    for i, (t, dx, dy) in enumerate(((1, -900, -2500), (3, 300, -1500), (2, 200, -3000))): ship(e, i, t, 20000 + dx, Y + dy, 64, 8)
    e.w(150); quiet(e); e.w(60); F.start('hydock', 'A hidrofon a dokk irányát és távolságát is mutatja'); F.sec(2); F.hold('X', 60); F.sec(2); F.end()
if part == 'echz':
    e = game(1024, 'hu', 9, 'nez'); F = Film(e); noconv(e); clr(e); calm(e); hour(e, 10); b = []; dm = []; od = 0
    for i in range(128):
        if i % 16 == 0: dm += [od & 255, od >> 8]
        od += 33 * (3 if i < 40 else 6 if i < 95 else 2); f = 92 - 44 * math.exp(-((i - 78) / 22) ** 2) - (26 / (1 + math.exp((60 - i) / 3)) if i > 40 else 0) * 0.4 + (i * 7 % 3); b += [int(f), int(18 + 14 / (1 + math.exp((45 - i) / 4)))]
    boat(e, 20000, Y, 0, b[-1], 2, 2); e.w(30)
    for k in range(0, 256, 64): e.poke('echo_buf+%d' % k, *b[k:k + 64])
    e.poke('echo_dm', *dm); e.poke('echo_od', od & 255, od >> 8); e.poke('echo_n', 128); e.poke('echo_pos', 0); e.poke('floor_d', b[-2]); e.poke('sub_depth', 0, b[-1]); e.poke('echo_on', 1); e.poke('ech_z', 0); quiet(e)
    F.start('echz', 'L: mélységmérő. Alul a megtett út méterben'); F.r(5); F.key('L', 75); F.cap('T: nagyítás több lépésben, ERASE: vissza')
    for k in ('T', 'T', 'T', 'ERASE', 'ERASE', 'ERASE'): F.key(k, 32)
    F.end()
if part == 'chmsg':
    e = game(1024, 'hu', 9, 'ncm'); F = Film(e); clr(e); calm(e); boat(e, 20000, 40000, 0, 4); hour(e, 12); e.poke('conv_wait', 0, 0); e.w(700); boat(e, 20000, 40000, 0, 4); e.poke('msg_timer', 1, 0); e.w(60)
    F.start('chmsg', 'TAB: a rádióüzenet a térkép alatt is megjelenik'); F.key('TAB', 60); P3(e, 'ul_c', e.b('conv_num')); P3(e, 'ul_w', 1); e.poke('clk_sec', 50); print(F.until(lambda: e.b('ul_h'), 260)); F.sec(5); F.end()
if part == 'tap':
    e = game(1024, 'hu', 9, 'ntp'); F = Film(e); noconv(e); clr(e); calm(e); hour(e, 11)
    def st(): boat(e, X, Y, 0, 12, 4, 2); e.poke('peri_up', 1); e.poke('zoom', 1); ship(e, 0, 2, X + 60, Y - 2200, 64, 3)
    st(); e.w(60); quiet(e); st(); e.w(20); F.start('tap', 'Finom kormányzás: egy koppintás 0,1 fok'); F.sec(1)
    for _ in range(8): F.key('RIGHT', 13, 2)
    F.sec(1); F.end(); print(e.w16('sub_head') * 360 / 65536)
print('done', flush=True); e.p.kill()
