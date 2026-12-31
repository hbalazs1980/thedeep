# exec'd from gen.py (after cine.py, whose drawing tools and 3D boat it uses): opening screen picture, 160 x 152,
# 19 bands of 8 own colours.  Balázs 2026-12-31: "A címképet is frissítsd! Most már profibb a tűz, a vízoszlop stb. a játékban."
# A night convoy battle off Malta: a tanker blazes after a torpedo hit, an Italian destroyer sweeps the sea with its
# searchlight, shells fall round the periscope, and HMS UNDERTOW lies in wait below.
# Painted in RGB at 640 x 304 (one picture pixel = 4 x 2), reduced, then every band gets its best 8 Nick colours.
_tr = _r.Random(1941)
_ng = [[_tr.random() for _ in range(64)] for _ in range(64)]
def _vn(x, y):                                              # smooth noise 0..1
    xi, yi = _m.floor(x), _m.floor(y); u, v = x - xi, y - yi; u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
    a, b = _ng[yi & 63], _ng[yi + 1 & 63]; i, j = xi & 63, xi + 1 & 63
    return (a[i] * (1 - u) + a[j] * u) * (1 - v) + (b[i] * (1 - u) + b[j] * u) * v
def _fbm(x, y, n=4):
    s_, a, t = 0, .5, 0
    for _ in range(n): s_ += a * _vn(x, y); t += a; a /= 2; x, y = x * 2 + 5.3, y * 2 + 1.7
    return s_ / t
def _ramp(cols, v):
    v = max(0, min(.9999, v)) * (len(cols) - 1); i = int(v); f = v - i
    return tuple(cols[i][k] + (cols[i + 1][k] - cols[i][k]) * f for k in range(3))
def _mix(a, b, f): return tuple(a[k] + (b[k] - a[k]) * f for k in range(3))
def _cl(c): return tuple(max(0, min(255, int(v))) for v in c)
HZ, UW = 150, 206                       # horizon; surface of the cut-away foreground
FX, DX, DY = 176, 510, 117              # middle of the fire; searchlight of the destroyer
tp = Pic(); px = tp.im.load()
def _cells(x0, y0, x1, y1, f):          # f(x, y, old colour) -> new colour or None, in cells of 2 x 2
    for y in range(max(0, y0), min(304, y1), 2):
        for x in range(max(0, x0), min(640, x1), 2):
            c = f(x, y, px[x, y])
            if c:
                c = _cl(c); px[x, y] = px[x + 1, y] = px[x, y + 1] = px[x + 1, y + 1] = c

# ---- the night sky, glowing over the fire
def _sky(x, y, c):
    c = _ramp([(0, 0, 60), (4, 4, 84), (30, 10, 92), (74, 24, 92)], y / HZ)
    g = _m.exp(-_m.hypot((x - FX) / 210, (y - 140) / 74) * 1.5)
    return _mix(c, (255, 116, 30), min(1, g * 1.05))
_cells(0, 0, 640, HZ, _sky)
for _ in range(34):
    x, y = _tr.randrange(160) * 4, _tr.randrange(40) * 2; tp.r(x, y, x + 4, y + 2, (190, 190, 210) if _tr.random() < .4 else (110, 110, 170))
# ---- star shells under their parachutes
for sx, sy, r in ((40, 44, .9), (560, 40, .7)):
    def _st(x, y, c):
        d = _m.hypot(x + 1 - sx, (y + 1 - sy) * 1.05) / r
        return _mix(c, _ramp([(150, 60, 60), (255, 150, 40), (255, 230, 90), (255, 255, 220)], 1.15 * _m.exp(-d / 13)), min(1, 1.9 * _m.exp(-d / 12)))
    _cells(sx - 60, sy - 44, sx + 60, sy + 50, _st); tp.r(sx - 4, sy - 2, sx + 4, sy + 2, (255, 255, 255))
    tp.p([(sx - 10, sy - 16), (sx - 6, sy - 21), (sx + 6, sy - 21), (sx + 10, sy - 16)], (146, 146, 170))
# ---- the searchlight, up to the left through the smoke
def _beam(x, y, c):
    dx, dy = DX - x, DY - y
    if dy < 0 or dx <= 0: return None
    a = _m.atan2(dy, dx) - .74; d = _m.hypot(dx, dy)
    k = _m.exp(-(a / .085) ** 2) * (.74 - d / 520)
    return _mix(c, (170, 205, 255), k) if k > .02 else None
_cells(330, 0, DX, DY, _beam)
# ---- the smoke: billows, lit by the fire from below
def _bil(x, y):
    x += _vn(y * 1.7 + 3, x * .9) * .8; y += _vn(x * 1.3, y + 20) * .5      # lumps: rounded, with dark folds between them
    return 1 - abs(2 * _vn(x, y) - 1) * .62 - abs(2 * _vn(x * 2.1 + 9, y * 2.1 + 4) - 1) * .38
def _smoke(x, y, c):
    t = max(0, (x - FX - 6 + (y - 60) * .12) / 262) ** .74; cy = 120 - 150 * t ** .9; hw = 15 + 44 * t
    b = _bil(x / 46, y / 33); v = 1.12 - abs(y - cy) / hw + (b - .62) * 1.3
    if v <= 0 or x < FX: return None
    s_ = (b - _bil((x - 10) / 46, (y + 10) / 33)) * -1.7 + .40 + (y - cy) / hw * .22       # the fire lights it from below, on the left
    lit = max(0, 1 - t * 1.5)
    k = _ramp([(8, 6, 24), (36, 36, 60), (76, 74, 104), (146, 146, 176)], s_); k = _mix(k, _ramp([(20, 4, 8), (80, 16, 10), (200, 70, 20), (255, 150, 50)], s_), lit * .85)
    return _mix(c, k, min(1, v * 5))
_cells(FX, 0, 640, 140, _smoke)
# ---- the sea
def _sea(x, y, c):
    d = (y - HZ) / (UW - HZ); w_ = _fbm(x / 34 / (.35 + d), y / 3.2 / (.5 + d), 3)
    c = _mix((8, 8, 60), (0, 20, 92), d); c = _mix(c, (30, 60, 130), max(0, w_ - .56) * 3.2)
    g = _m.exp(-((x - FX) / (92 + 40 * d)) ** 2) * (1 - .35 * d); q = (w_ - .40) * 5 * g
    return _mix(c, _ramp([(120, 20, 10), (230, 70, 10), (255, 170, 40), (255, 236, 130)], q * .8), min(1, q * 1.5)) if q > 0 else c
_cells(0, HZ, 640, UW + 6, _sea)
# ---- the tanker, down by the bow, and the destroyer
merchant(tp, 52, 153, 262, (18, 10, 18), (190, 70, 20), (44, 18, 22), -1, True)
warship(tp, 446, 153, 186, (14, 14, 30), (66, 74, 110), 'dd', -1)
tp.r(DX - 4, DY - 2, DX + 6, DY + 6, (255, 255, 255))
# ---- the fire: tongues that lean with the wind
def _fire(x, y, c):
    h = 136 - y; u = x - h * .22
    if h < -6: return None
    ta = 12 + 62 * _m.exp(-((u - 172) / 26) ** 2) + 30 * _m.exp(-((u - 116) / 18) ** 2) + 26 * _m.exp(-((u - 226) / 16) ** 2)
    e_ = _m.exp(-(max(0, abs(u - 168) - 84) / 12) ** 2); n = _fbm(u / 15, y / 30 + 3, 4)
    v = e_ * (1.2 - h / ta) + (n - .5) * 1.7 * min(1, .35 + h / 40) * e_ - .10
    if v <= 0: return None
    return _mix(c, _ramp([(150, 20, 10), (226, 50, 8), (255, 120, 16), (255, 190, 40), (255, 240, 100), (255, 255, 200)], v * .84), min(1, v * 7))
_cells(60, 0, 330, 144, _fire)
def _tk(pts, c=(14, 6, 14)): tp.p(pts, c)                   # what still stands of her, black before the flames
_tk([(66, 134), (300, 136), (306, 153), (72, 153)]); tp.l([(60, 133), (306, 135)], (230, 90, 20), 2)
_tk([(140, 136), (143, 108), (168, 108), (172, 136)]); _tk([(147, 108), (147, 100), (163, 100), (163, 108)])      # bridge
_tk([(252, 136), (254, 112), (290, 112), (292, 136)]); _tk([(262, 112), (264, 90), (278, 90), (278, 112)])        # engine house, funnel
for a in (104, 212): _tk([(a, 136), (a + 8, 82), (a + 12, 82), (a + 5, 136)])                                      # masts, leaning
def _col(cx, foot, h, w1, lit, sd):                         # a column of water: jets that rise side by side and burst into spray
    J = [(0, 1.0, .30)] + [((k - 2.5) / 2.5 * .62 + _tr.uniform(-.07, .07), _tr.uniform(.45, .85) * (1 - .25 * abs(k - 2.5) / 2.5), _tr.uniform(.17, .26)) for k in range(6)]
    def f(x, y, c):
        t = (foot - y) / h
        if t < 0: return None
        n = _fbm(x / 7 + sd, y / 11 + sd, 4); v = -1
        for a, hh, ww in J:
            q = t / hh
            if q < 1.2: v = max(v, 1 - abs((x + 1 - cx) / w1 - a * (.55 + .6 * q)) / (ww * (.9 + .5 * q)) - max(0, q - .8) * 3)
        v += (n - .5) * (.7 + 1.5 * t)
        if v <= 0: return None
        s_ = max(0, min(1, .12 + v * .85 + (n - .5) * 2.0 - .3 * (x - cx) / w1 * (-1 if cx < FX else 1)))
        k = _ramp([(36, 73, 170), (109, 146, 220), (182, 219, 255), (255, 255, 255)], s_)
        return _mix(c, _mix(k, (255, 182, 100), lit * max(0, .45 - .8 * (x - cx) / w1)), min(1, .55 + v * 4))
    _cells(int(cx - w1 * 1.6), foot - int(h * 1.25), int(cx + w1 * 1.6), foot, f)
    for i in range(int(w1 * .9)):                           # drops, and the foam round the foot
        x = int(cx + _tr.gauss(0, w1 * .8)) // 4 * 4; y = int(foot - h * (.72 + .36 * _tr.random())) // 2 * 2
        if 0 <= x < 636 and y > 0: tp.r(x, y, x + 4, y + 2, (190, 208, 236))
    for i in range(int(w1 * 1.5)):
        x = int(cx + _tr.gauss(0, w1 * .75)) // 4 * 4; y = foot - 3 + _tr.randrange(4) * 2; tp.r(x, y, x + 8, y + 2, (220, 232, 250) if i % 3 else (130, 160, 210))
_col(320, 158, 112, 36, .7, 3)                          # the torpedo hit
_col(402, 176, 66, 22, .1, 11); _col(576, 184, 50, 17, 0, 23)        # shells
# ---- muzzle flash of the destroyer, her bow wave
def _fl(x, y, c):
    d = _m.hypot((x - 448) / 1.5, y - 134); k = 1.2 * _m.exp(-d / 7)
    return _mix(c, _ramp([(200, 60, 10), (255, 150, 30), (255, 250, 200)], k), min(1, k * 1.6)) if k > .1 else None
_cells(410, 110, 486, 152, _fl)
for i in range(26): x = 440 + int(196 * _tr.random() ** 1.6) // 4 * 4; y = 151 + _tr.randrange(2) * 2; tp.r(x, y, x + 12, y + 2, (170, 190, 225))
# ---- below the surface: light from above, the depth
def _wl(x): return UW + 2.4 * _m.sin(x / 41) + 1.6 * _m.sin(x / 17 + 1)
def _deep(x, y, c):
    if y < _wl(x): return None
    d = (y - UW) / (304 - UW); c = _ramp([(0, 96, 190), (0, 66, 170), (0, 40, 130), (0, 18, 96), (0, 6, 80)], d)
    an = _m.atan2(x - 250, y + 60); v = .5 + .32 * _m.sin(an * 21 + .7) + .24 * _m.sin(an * 37 + 2) + .16 * _m.sin(an * 59)
    k = max(0, min(1, v)) ** 2 * _m.exp(-d * 2.1) * .75
    return _mix(c, _mix((110, 200, 255), (255, 170, 90), .55 * _m.exp(-((x - FX) / 90) ** 2) * (1 - d)), k)
_cells(0, UW - 6, 640, 304, _deep)
for x in range(0, 640, 4):
    y = int(_wl(x)) // 2 * 2; tp.r(x, y, x + 4, y + 2, (190, 226, 255) if _vn(x / 14, 3) > .36 else (90, 160, 230))
# ---- HMS UNDERTOW, bow to the left, at periscope depth
def _tq(p):
    a = _m.radians(14); u, z = p[0] - 28, p[2]; X = u * _m.cos(a) + z * _m.sin(a); Z = 90 + u * _m.sin(a) - z * _m.cos(a); k = 90 / Z * 7.6
    return 326 + X * k, 268 - (p[1] - .5) * k + (Z - 90) * .10, Z
_nod = set(); _bF, _bL = boat3d(); _b = draw3d(_tq, _bF, [q for q in _bL], 1, 0); _bp = _b.im.load()
for y in range(UW, 304):
    for x in range(640):
        c = _bp[x, y]
        if c != KEY:                                        # five plain shades, without the line pattern of the intro's sprites; no dither there
            v = (sum(c) / 3 + (-9 if y >> 1 & 1 else 9)) / 255
            px[x, y] = ((0, 0, 0), (36, 36, 85), (73, 73, 85), (109, 109, 170), (182, 219, 255))[(v > .075) + (v > .30) + (v > .47) + (v > .68)]; _nod.add((x // 4, y // 2))
x0, y0, _ = _tq((26, 11, 0)); x0 = int(x0) // 4 * 4
tp.r(x0, UW - 18, x0 + 4, int(y0) + 12, (109, 109, 170)); tp.r(x0 - 4, UW - 24, x0 + 4, UW - 18, (182, 182, 170))
for a, b, y in ((11, 45, 3.6), (22.5, 30.5, 7.1)):         # the light on the edge of the casing and of the tower
    A, B = _tq((a, y, 0)), _tq((b, y, 0)); tp.l([A[:2], B[:2]], (109, 109, 170), 2)
A = _tq((57.5, -.6, 0)); tp.r(int(A[0]) + 2, int(A[1]) - 8, int(A[0]) + 8, int(A[1]) + 8, (36, 36, 85))     # rudder
for i in range(16): x = x0 + int(46 * _tr.random() ** 1.4) // 4 * 4 - 8; y = UW - 4 + _tr.randrange(3) * 2; tp.r(x, y, x + 8, y + 2, (230, 240, 255))

# ---- reduce, build id, 8 colours a band
_sm = tp.im.resize((PW, PH), _Im.BOX); px = _sm.load()
SPL_BIAS = 17                           # the best of the 32 for this picture (tried them all)
TP_DITH = 9
# build id (Balázs 2026-12-18): commit count + short hash of the commit the build
# was made from; '+' = uncommitted changes in the tree. `git show <hash>` finds it.
import subprocess as _sp
def _git(*a):
    try:
        return _sp.run(('git',) + a, cwd=os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
                       capture_output=True, text=True).stdout.strip()
    except OSError:
        return ''
_bn, _bh = _git('rev-list', '--count', 'HEAD'), _git('rev-parse', '--short=7', 'HEAD')
_bd = '+' if _git('status', '--porcelain', '--untracked-files=no') else ''
BUILD_ID = ('BUILD %s %s%s' % (_bn, _bh, _bd)).upper() if _bh else 'BUILD ?'
# drawn into the picture, top right (his wish), 3 x 5 picture-pixel glyphs
_F35 = {'0':'111101101101111','1':'010110010010111','2':'111001111100111','3':'111001111001111',
 '4':'101101111001001','5':'111100111001111','6':'111100111101111','7':'111001001001001',
 '8':'111101111101111','9':'111101111001111','A':'010101111101101','B':'110101110101110',
 'C':'011100100100011','D':'110101101101110','E':'111100110100111','F':'111100110100100',
 'U':'101101101101111','I':'111010010010111','L':'100100100100111','+':'000010111010000',' ':'000000000000000','?':'111001011000010'}
_bx = PW - 2 - (4 * len(BUILD_ID) - 1)
for _i, _ch in enumerate(BUILD_ID.replace('  ', ' ')):
    for _k, _bit in enumerate(_F35[_ch]):
        if _bit == '1':
            px[_bx + 4 * _i + _k % 3, 1 + _k // 3] = (255, 255, 255)
fbytes, fpals = [], []
_pv = _Im.new('RGB', (PW, PH)); _pp = _pv.load()
def _hist(b):
    cnt = {}
    for y in range(b * 8, b * 8 + 8):
        for x in range(PW):
            c = px[x, y]; c = (c[0] & 0xF8, c[1] & 0xF8, c[2] & 0xF0); cnt[c] = cnt.get(c, 0) + 1
    cand = {nearest(tuple(max(0, min(255, k + e_)) for k in c), ALLN) for c in cnt for e_ in (-24, 0, 24)}
    return cnt, {v: [cdist(c, NRGB[v]) for c in cnt] for v in sorted(cand)}, [n ** .8 for n in cnt.values()]
def _best(h, bias, more=0):                                 # 8 colours beside the 8 of the Nick bias -> (error, palette)
    cnt, cand, ns = h; fix = [min(cdist(c, NRGB[bias * 8 + i]) for i in range(8)) for c in cnt]; err = fix; pal = []
    def pick(err): return min(cand, key=lambda v: sum(n * (p if p < q else q) for n, p, q in zip(ns, err, cand[v])))
    for _ in range(8): pal.append(pick(err)); err = [min(p, q) for p, q in zip(err, cand[pal[-1]])]
    for _ in range(more):                                   # better one by one
        for i in range(8):
            err = [min([f] + [cand[v][j] for k, v in enumerate(pal) if k != i]) for j, f in enumerate(fix)]
            pal[i] = pick(err); err = [min(p, q) for p, q in zip(err, cand[pal[i]])]
    return sum(n * e_ for n, e_ in zip(ns, err)), tuple(pal)
_hs = [_hist(b) for b in range(NB)]
for b in range(NB):
    pal = _best(_hs[b], SPL_BIAS, 3)[1]; fpals += list(pal); pal += tuple(SPL_BIAS * 8 + i for i in range(8))
    for y in range(b * 8, b * 8 + 8):
        v = []
        for x in range(PW):
            q = (BAY[y & 3][x & 3] - 7.5) / 7.5 * (0 if (x, y) in _nod else TP_DITH); c = tuple(max(0, min(255, int(k + q))) & 0xFC for k in px[x, y])
            v.append(nearest(c, pal)); _pp[x, y] = NRGB[pal[v[-1]]]
        fbytes += [enc16(v[x], v[x + 1]) for x in range(0, PW, 2)]
wbin('splashpic.bin', fbytes + fpals)
_pv.resize((PW * 4, PH * 2), _Im.NEAREST).save(os.path.join(OUT, 'splashpic_preview.png'))
# texts under the picture (encoded here: the overlay has no code3 text block)
SPL = [('THE DEEP', 'THE DEEP'), ('TENGERALATTJÁRÓ-SZIMULÁTOR', 'SUBMARINE SIMULATOR'),
       ('MÁLTA, 1940-1944', 'MALTA, 1940-1944'), ('NYOMD MEG A SPACE-T!', 'PRESS SPACE!')]

_sl = ['SPL_BIAS equ %d' % SPL_BIAS, 'spl_tab:'] + ['    dw spl_%d_0, spl_%d_1' % (i, i) for i in range(len(SPL))]
for i, pair in enumerate(SPL):
    for j, s in enumerate(pair):
        _sl.append('spl_%d_%d: db %s,0' % (i, j, ','.join(str(c) for c in enc(s))))
w('splash.inc', _sl)

# free patrol setup menu (src/fpmenu.asm, DAT overlay fpm): labels and values, HU/EN
FPM = [
    (('IDŐJÁRÁS: ', 'WEATHER: '), [('VÉLETLEN', 'RANDOM'), ('DERÜLT', 'CLEAR'), ('KÖD', 'FOG'),
                                     ('BORÚS', 'OVERCAST'), ('ESŐ', 'RAIN'), ('VIHAR', 'GALE')]),
    (('NAPSZAK: ', 'TIME OF DAY: '), [('HAJNAL, 05:00', 'DAWN, 05:00'), ('NAPPAL, 10:00', 'DAY, 10:00'),
                                       ('ALKONY, 18:00', 'DUSK, 18:00'), ('ÉJSZAKA, 23:00', 'NIGHT, 23:00'),
                                       ('VÉLETLEN', 'RANDOM')]),
    (('ELLENSÉGES HAJÓK: ', 'ENEMY SHIPS: '), [('EGYRE TÖBB', 'MORE AND MORE'), ('2', '2'), ('3', '3'),
                                                ('5', '5'), ('6', '6'), ('8', '8')]),
    (('KÓRHÁZHAJÓ: ', 'HOSPITAL SHIP: '), [('VÉLETLEN', 'RANDOM'), ('VAN', 'YES'), ('NINCS', 'NO')]),
    (('BARÁTI HAJÓK: ', 'FRIENDLY SHIPS: '), [('NINCS', 'NONE'), ('1 TENGERALATTJÁRÓ', '1 SUBMARINE'),
                                               ('2 TENGERALATTJÁRÓ', '2 SUBMARINES'), ('3 TENGERALATTJÁRÓ', '3 SUBMARINES'),
                                               ('FORCE K', 'FORCE K'), ('3 TENG. + FORCE K', '3 SUBS + FORCE K')]),
    (('FELDERÍTŐ REPÜLŐ: ', 'SCOUT PLANES: '), [('NINCS', 'NONE'), ('KB. 1 / ÓRA', 'ABOUT 1 / HOUR'), ('KB. 2 / ÓRA', 'ABOUT 2 / HOUR'),
                                                 ('KB. 4 / ÓRA', 'ABOUT 4 / HOUR'), ('KB. 8 / ÓRA', 'ABOUT 8 / HOUR')]),
    (('BOMBÁZÓ: ', 'BOMBERS: '), [('NINCS', 'NONE'), ('KB. 1 / ÓRA', 'ABOUT 1 / HOUR'), ('KB. 2 / ÓRA', 'ABOUT 2 / HOUR'),
                                   ('KB. 4 / ÓRA', 'ABOUT 4 / HOUR'), ('KB. 8 / ÓRA', 'ABOUT 8 / HOUR')]),
    (('OLASZ TENGERALATTJÁRÓ: ', 'ITALIAN SUBMARINES: '), [('NINCS', 'NONE'), ('1', '1'), ('2', '2')]),
]
_fl = ['FP_ITEMS equ %d' % len(FPM), 'fp_n: db ' + ','.join(str(len(v)) for _, v in FPM),
       'fp_lt: dw ' + ', '.join('fpl_%d_%d' % (i, j) for i in range(len(FPM)) for j in range(2)),
       'fp_vt: dw ' + ', '.join('fpv_%d' % i for i in range(len(FPM)))]
for i, (lab, vals) in enumerate(FPM):
    for j in range(2):
        assert len(lab[j]) + max(len(v[j]) for v in vals) <= 39, lab
        _fl.append('fpl_%d_%d: db %s,0' % (i, j, ','.join(str(c) for c in enc(lab[j]))))
    _fl.append('fpv_%d: dw ' % i + ', '.join('fpv_%d_%d_%d' % (i, k, j) for k in range(len(vals)) for j in range(2)))
    for k, v in enumerate(vals):
        for j in range(2):
            _fl.append('fpv_%d_%d_%d: db %s,0' % (i, k, j, ','.join(str(c) for c in enc(v[j]))))
_fl.append('fp_st: dw fps_0, fps_1')
for j, s in enumerate(('INDULÁS', 'START')):
    _fl.append('fps_%d: db %s,0' % (j, ','.join(str(c) for c in enc(s))))
w('fpm.inc', _fl)
