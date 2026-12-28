import sys; from film import *
part = sys.argv[1]; X = 32000; SL = 510
g = lambda e, o: e.b('ships+%d' % (SL + o))
def put(e, fl, dx, dy, hd=64, sp=2, y0=28000):
    x, y = X + dx, y0 + dy; ship(e, 15, 0, x, y, hd, sp, o17=fl, o32=1, o30=2, o21=4, o27=0); e.poke('ships+%d' % SL, 10)
if part == 'sch':                                            # schooner and deck gun
    e = game(1024, 'hu', 9, 'vsc'); F = Film(e); noconv(e); clr(e); calm(e); hour(e, 12); boat(e, X, 28000, 0, 4); put(e, 2, -70, -1250); quiet(e); e.w(30)
    F.start('sch', 'Szkúner viszi az utánpótlást. B: binokulár'); F.sec(2); F.key('B', 90); F.key('B', 15); F.cap('G: löveg. Z / X: irányzás, ↑ ↓: lőtáv, SPACE: tűz'); F.key('G', 40); F.hold('DOWN', 400, None) if 0 else e.c('down ' + K['DOWN']); F.until(lambda: e.w16('gs_rng') <= 1100, 400); e.c('up ' + K['DOWN']); F.r(5)
    for n in range(9):
        d = e.w16('ships+%d' % (SL + 20)); b = deg(e.w16('ships+513') - X, e.w16('ships+516') - 28000); t = (b + .5) / 360 * 256
        r = e.w16('gs_rng'); w = d if n else e.w16('gs_rng')
        for q in range(40):
            r = e.w16('gs_rng')
            if abs(r - w) < 26: break
            F.key('UP' if r < w else 'DOWN', 1, 2)
        e.poke('peri_rel', int(t * 256) & 255, int(t) & 255); F.r(4); F.key('SPACE', 55); print(n, d, r, b, g(e, 31), g(e, 17), g(e, 1), g(e, 0))
        e.poke('ships+%d' % (SL + 32), 1)
        if g(e, 1) == 2 or g(e, 0) == 0: break
    F.sec(9); F.end()
if part == 'air':                                            # Lewis gun against a bomber
    e = game(1024, 'hu', 9, 'vai'); F = Film(e); noconv(e); clr(e); calm(e); hour(e, 12); boat(e, X, X, 0, 4); quiet(e)
    A = lambda: (lambda q: q[:2] + [e.b('pl_b16+1')] + q[2:])(list(e.pk3('pa_st', 16)))
    x, y = X + 500, X - 4200; P3(e, 'pa_st', 1, 0, 60, 0, 16, int(os.environ.get('TY', '1')), 0, 128, 0, 0, x & 255, x >> 8, y & 255, y >> 8)
    F.start('air', 'Riadó, bombázó! J: Lewis-géppuska'); F.until(lambda: A()[1] and (A()[4] | A()[5] << 8) < 3300, 600); print(F.f, A()); e.poke('peri_rel', 0, A()[2]); F.key('J', 20); F.cap('Z / X és ↑ ↓: célzás, SPACE nyomva tartva: tűz'); fire = 0; s0 = e.b('air_k')
    for i in range(900):
        a = A(); d = a[4] | a[5] << 8
        if a[0] in (0, 4): break
        if i % 2 == 0:
            e.poke('peri_rel', 0, a[2]); py = e.pk3('pl_y')[0]; ay = e.b('mg_ay')
            if i > 60 and abs(ay - py) > 1: e.poke('mg_ay', ay + (1 if py > ay else -1) * min(2, abs(py - ay)))
        want = d < 1500 and i % 45 < 30
        if want != fire: e.c(('down ' if want else 'up ') + K['SPACE']); fire = want
        F.r(1)
        if i % 40 == 0: print(i, a[0], d, a[2], py, ay)
        if a[0] == 3 and d > 1500: break
    e.c('up ' + K['SPACE']); print('state', A(), i); F.cap('Találat! A gép égve a tengerbe zuhan'); F.sec(16); print('air_k', e.b('air_k')); F.end()
if part == 'life':
    e = game(1024, 'hu', 9, 'vli'); F = Film(e); noconv(e); clr(e); calm(e); hour(e, 12); e.poke('conv_wait', 0, 0); e.w(700); noconv(e)
    f = lambda: (boat(e, X, 28000, 0, 4), put(e, 64, -12, -130, 64, 0), e.poke('ships+%d' % (SL + 28), 90))
    f(); e.w(60); f(); quiet(e); F.start('life', 'Túlélők mentőcsónakban: megállunk, és kikérdezzük őket'); F.sec(5); e.poke('ships+%d' % (SL + 18), 80)
    print(F.until(lambda: g(e, 17) & 128, 500, lambda i: i % 20 == 0 and e.poke('sub_spd', 0, 0)), log(e)); F.cap('Megmondják, merre ment tovább a konvoj'); F.sec(5); F.key('TAB', 100); F.end()
if part == 'radio':
    e = game(1024, 'hu', 9, 'vra'); F = Film(e); noconv(e); clr(e); calm(e); hour(e, 7); boat(e, X, 28000, 0, 4); put(e, 33, -40, -620, 64, 2); quiet(e)
    F.start('radio', 'Halászbárka: békésnek látszik, de rádió is lehet rajta'); F.sec(3); F.key('B', 75); print(g(e, 17), g(e, 18)); 
    F.until(lambda: g(e, 17) & 8, 200); e.poke('ships+%d' % (SL + 18), 2); F.cap('Ez elárult minket: hamarosan jön a repülő és a romboló'); F.until(lambda: g(e, 17) & 128, 300); print(log(e)); F.sec(5); F.end()
if part in ('moon', 'dark'):
    e = game(1024, 'hu', 31, 'v' + part); F = Film(e); noconv(e); clr(e); calm(e); e.poke('moon0', 16 if part == 'moon' else 1); boat(e, X, X, 0, 4); hour(e, 23, 31, 0); hd = 117; ux, uy = math.sin(math.radians(165)), -math.cos(math.radians(165))
    def f():
        boat(e, X, X, hd, 4)
        for k, (t, dx, dy) in enumerate(((1, -330, 3000), (2, 260, 3100), (1, -40, 2950), (3, 560, 3000))): ship(e, k, t, int(X + ux * dy - uy * dx), int(X + uy * dy + ux * dx), 53, 6); e.poke('ships+%d' % (34 * k + 28), 190)
    f(); e.w(100); f(); quiet(e)
    if part == 'moon':
        F.start('moon', 'Telihold: a konvoj 3 km-ről is látszik a holdfényben'); F.sec(4); F.key('B', 100); F.key('B', 5); F.end()
    else:
        F.start('dark', 'Újhold: ugyanez a konvoj láthatatlan. Y: radar (1943-tól)'); F.sec(4); F.key('B', 60); F.key('B', 5); F.key('Y', 25); F.key('SPACE', 150); F.key('Y', 5); F.end()
if part == 'train':
    e = game(1024, 'hu', 4, 'vtr'); F = Film(e); noconv(e); clr(e); hx, hy = 59 * 256, 13 * 256; e.poke('moon0', 13); e.poke('tg_ms', 1)
    f = lambda: (calm(e), boat(e, hx + 1500, hy, 192, 4)); f(); hour(e, 23, 0); e.poke('clk_min', 0); e.poke('tg_ms', 1); e.poke('tg_h', 4); f(); quiet(e)
    F.start('train', 'Parti célpont: lőszervonat a vasúti hídon'); kp = lambda i: i % 10 == 0 and (e.poke('clk_min', 0), e.poke('clk_sec', 30), e.poke('sea_state', 0))
    F.sec(3, kp); F.key('B', 60); F.key('B', 10); F.key('G', 50); F.cap('A löveggel lőjük, közben a parti üteg ránk tüzel')
    e.c('down ' + K['DOWN']); F.until(lambda: e.w16('gs_rng') <= 1525, 300, kp); e.c('up ' + K['DOWN']); r = e.w16('gs_rng'); F.r(5)
    for n in range(12):
        e.poke('tg_h', max(e.b('tg_h'), 4) if not e.b('tg_h') & 128 else e.b('tg_h')); F.key('SPACE', 45); print(n, e.b('tg_h'), r, e.b('tg_ms'))
        if e.b('tg_h') & 128: break
    F.cap('Telitalálat: a vonat felrobban, a híd leomlik'); F.sec(5); F.key('G', 30); F.key('B', 40); F.cap('A híd két letört vége között tűz ég'); F.sec(3); F.end()
if part == 'ultra':
    e = game(1024, 'hu', 9, 'vul'); F = Film(e); clr(e); calm(e); boat(e, 20000, 40000, 0, 4); hour(e, 12); e.poke('conv_wait', 0, 0); e.w(700); e.poke('moon0', 13)
    boat(e, 20000, 40000, 0, 4); P3(e, 'ul_c', e.b('conv_num')); P3(e, 'ul_w', 1); e.poke('clk_sec', 52); quiet(e)
    F.start('ultra', 'Ultra-jelentés: megtudjuk, hol és mikor halad át a konvoj'); print(F.until(lambda: e.b('ul_h'), 400), log(e)); F.sec(4); F.key('TAB', 125); F.key('TAB', 15)
    F.cap('H: feladat, tippek, rádiónapló, holdfázis'); F.key('H', 150); F.end()
print('done', flush=True); e.p.kill()
