# exec'd from cine.py: the pictures and the scripts of the history scenes.
# Facts: checked 2026-12-23 (sources in CLAUDE.md, "History scenes").
NAMESZ = [('TARANTO, 1940. NOVEMBER', 'TARANTO, NOVEMBER 1940'),
          ('KERKENNAH, 1941. ÁPRILIS', 'KERKENNAH, APRIL 1941'),
          ('FORCE K, 1941. OKTÓBER', 'FORCE K, OCTOBER 1941'),
          ('MÁLTA OSTROMA, 1942. FEBRUÁR', 'SIEGE OF MALTA, FEBRUARY 1942'),
          ('KONVOJOK, 1942. JÚNIUS', 'THE CONVOYS, JUNE 1942'),
          ('EL ALAMEIN, 1942. OKTÓBER', 'EL ALAMEIN, OCTOBER 1942'),
          ('TUNISZ, 1943. MÁJUS', 'TUNIS, MAY 1943'),
          ('HAZATÉRÉS, 1944', 'HOMECOMING, 1944'),
          ('INTRÓ', 'INTRO')]
# (unit, volumes, melody, bass), at most 132 bytes each
ZTUNES = [
 # 0 night attack (D minor, tense)
 (5, 38, 30, 'D4/q. E4/e F4/q D4/q A4/h G#4/h D4/q. E4/e F4/q A4/q BB4/h A4/h '
             'D5/q. C5/e BB4/q A4/q G4/q F4/q E4/h F4/q E4/q C#4/q E4/q D4/w',
             'D2/q D3/q D2/q D3/q D2/q D3/q E2/q E3/q D2/q D3/q D2/q D3/q G2/q D3/q A2/q E3/q '
             'BB2/q F3/q BB2/q F3/q G2/q D3/q A2/q E3/q A2/q E3/q A2/q E3/q D2/w'),
 # 1 naval march (G major)
 (5, 40, 28, 'G4/q G4/e A4/e B4/q D5/q D5/q. C5/e B4/h A4/q A4/e B4/e C5/q A4/q B4/h G4/h '
             'E5/q. D5/e C5/q B4/q A4/q B4/q C5/h B4/q A4/q G4/q F#4/q G4/h. r/q',
             'G2/q D3/q G2/q D3/q G2/q D3/q G2/q D3/q D3/q A2/q D3/q A2/q G2/q D3/q G2/q D3/q '
             'C3/q G2/q C3/q G2/q D3/q A2/q D3/q A2/q G2/q D3/q D3/q A2/q G2/h. r/q'),
 # 2 siege / battle (C minor)
 (5, 38, 30, 'C4/e C4/e G4/q EB4/e D4/e C4/q AB4/q. G4/e F4/h D4/e D4/e AB4/q F4/e EB4/e D4/q G4/w '
             'C5/q. BB4/e AB4/q G4/q F4/q AB4/q G4/h EB4/q D4/q G4/q B3/q C4/w',
             'C2/q C3/q C2/q C3/q F2/q C3/q F2/q C3/q D2/q D3/q D2/q D3/q G2/q D3/q G2/q D3/q '
             'AB2/q EB3/q AB2/q EB3/q F2/q C3/q C2/q C3/q G2/q D3/q G2/q D3/q C2/w'),
]

# the intro has no tune (ztune3 = silence); its sonar is made of two effect voices (Balázs 2026-12-29 20:19: "legyen sejtelmes"):
# a soft low ping with a long tail, and the same a little later, detuned by one clock step (6 Hz): the two beat against
# each other.  Steps as in sound.asm: frames, clock, volume, decay, slide
def ping(v, last=False):
    """one sonar ping on one voice: struck softly, dying away, then its faint echo from the deep (the last one gives way to the shot)"""
    o = []
    for n, a in ((1, .5), (5, 1), (6, .72), (7, .5), (8, .32), (9, .18)) + (() if last else ((3, .27), (7, .18), (8, .1), (9, .05))): o += [n, 139, 0, max(1, round(v * a)), 0, 0]
    return o + [0]
FXN = dict(PING=0, TORP=1, BOOM=2, KLAXON=3, BEEP=4, DCHG=5, CREAK=6, SPLASH=7, FAR=8, BELL=9, GUN=10, MG=11, PLANE=12, BOMB=13)
# ---- small drawings used by several scenes -------------------------------------------------
def moon(p, x, y, r, c=(255, 250, 215)):
    for k in (3, 2):                                     # glow
        for a in range(0, 360, 6):
            pass
    p.e(x - r, y - r, x + r, y + r, c)
    for dx, dy, q in ((-.3, -.2, .25), (.25, .3, .2), (.2, -.4, .13)):
        p.e(x + dx * r - q * r, y + dy * r - q * r, x + dx * r + q * r, y + dy * r + q * r, tuple(int(v * .86) for v in c))
def boom_frames(big=1.0, pal=((255, 255, 255), (255, 235, 90), (255, 140, 30), (190, 40, 10), (70, 60, 60)), water=False):
    """an explosion: flash, ball, smoke; w 80 x h 72 units"""
    out = []; rr = _r.Random(4)
    W, H = int(80 * big) // 8 * 8, int(72 * big) // 2 * 2
    for k in range(5):
        p = spic(W, H); cx = W / 2; by = H
        g = (0.35, 0.7, 1.0, 1.0, 0.9)[k]
        if water:                                        # a column of water
            for j in range(26):
                a = (rr.random() - .5) * 1.0; r = H * g * (0.35 + .65 * rr.random())
                x = cx + a * r * .8; y = by - r * (1 if k < 3 else .8)
                q = (5, 7, 7, 5, 3)[k] * big
                p.e(x - q * 1.4, y - q, x + q * 1.4, y + q, pal[0] if j % 3 else pal[1])
                if k < 4: p.l([(cx + a * 12, by), (x, y)], pal[0], 3)
        else:
            rad = H * .5 * g
            cy = by - rad * .9
            lumps = [(rr.random() * 6.283, rr.random() ** .5, .2 + .22 * rr.random()) for _ in range(20)]
            for lay, sc in ((3, 1.0), (2, .8), (1, .56), (0, .3)):      # lumps, hotter inside and low down
                if k == 0 and lay > 1: continue
                if k >= 3 and lay == 0: continue
                if k == 4 and lay <= 1: continue
                c = pal[min(4, lay + (1 if k >= 3 else 0))]
                for a, r_, q in lumps:
                    x = cx + _m.cos(a) * rad * sc * r_ * .95; y = cy + _m.sin(a) * rad * sc * r_ * .8 + (1 - sc) * rad * .35
                    q *= rad * (.55 + .45 * sc) * (.75 if k == 4 else 1)
                    p.e(x - q * 1.1, y - q, x + q * 1.1, y + q, c)
            if k < 3:
                for j in range(9):                       # sparks
                    a = -rr.random() * 3.14; r = rad * (1.0 + .3 * rr.random())
                    x = cx + _m.cos(a) * r; y = cy + _m.sin(a) * r
                    p.r(int(x) - 2, int(y) - 1, int(x) + 3, int(y) + 2, pal[1])
        out.append(p)
    return out
def fire_frames(w=40, h=40, cols=((255, 240, 120), (255, 150, 30), (200, 50, 10))):
    out = []; rr = _r.Random(9)
    for k in range(3):
        p = spic(w, h)
        for lay, sc in ((2, 1.0), (1, .72), (0, .42)):
            pts = [(w * (.5 - .46 * sc), h)]
            n = 5
            for j in range(n):
                x = w * (.5 - .46 * sc) + w * .92 * sc * (j + .5) / n
                pts += [(x - w * .06, h * (1 - sc * (.25 + .15 * rr.random()))), (x, h * (1 - sc * (.55 + .45 * rr.random() * (1.3 - abs(j - 2) * .3))))]
            pts += [(w * (.5 + .46 * sc), h)]
            p.p([(x, max(0, y)) for x, y in pts], cols[lay])
        out.append(p)
    return out
def swordfish(prop, s=1.0, c=((60, 60, 70), (110, 110, 110), (30, 30, 36)), torp=True, face=1):
    W, H = int(104 * s) // 8 * 8, int(50 * s) // 2 * 2
    p = spic(W, H); q = lambda pts: [((x if face > 0 else 104 - x) * s, y * s) for x, y in pts]
    b, hi, dk = c
    p.p(q([(6, 22), (30, 20), (66, 17), (84, 18), (90, 24), (84, 31), (60, 31), (24, 27), (6, 26)]), b)      # fuselage
    p.p(q([(4, 8), (16, 8), (22, 22), (6, 24)]), b)                                                        # fin
    p.p(q([(0, 23), (24, 21), (24, 25), (0, 26)]), dk)                                                    # tailplane
    p.p(q([(50, 3), (84, 1), (86, 5), (52, 7)]), hi); p.p(q([(46, 32), (80, 30), (82, 34), (48, 36)]), hi)    # wings
    for x in (56, 78): p.l(q([(x, 5), (x - 3, 33)]), dk, max(1, int(2 * s)))                                 # struts
    p.p(q([(82, 17), (92, 18), (92, 30), (82, 31)]), dk)                                                   # engine
    for x in (40, 50): p.e(*(lambda z: (min(z[0][0], z[1][0]), z[0][1], max(z[0][0], z[1][0]), z[1][1]))(q([(x - 3, 11), (x + 4, 19)])), dk)  # crew
    p.l(q([(70, 31), (70, 42)]), dk, max(1, int(2 * s))); p.e(*(lambda z: (min(z[0][0], z[1][0]), z[0][1], max(z[0][0], z[1][0]), z[1][1]))(q([(64, 38), (76, 47)])), dk)
    if torp: p.l(q([(34, 38), (74, 36)]), (170, 170, 170), max(2, int(5 * s)))
    if prop == 0: p.l(q([(94, 10), (94, 38)]), hi, max(2, int(3 * s)))
    elif prop == 1: p.l(q([(94, 19), (94, 29)]), hi, max(2, int(4 * s)))
    return p
def warship(p, x, y, L, c, hi, kind='bb', face=1):
    """a warship on the waterline y, length L (units), bow to the right (face 1)"""
    k = L / 200.0
    q = lambda pts: [(x + (a if face > 0 else 200 - a) * k, y - b * k) for a, b in pts]
    P = lambda pts, col=c: p.p(q(pts), col)
    P([(2, 0), (0, 13), (60, 11), (120, 12), (200, 18), (190, 0)])
    P([(4, 11), (0, 14), (60, 12.5), (120, 13.5), (200, 19.5), (199, 17)], hi)
    if kind == 'bb':
        P([(66, 11), (68, 24), (132, 24), (136, 12)])
        P([(112, 24), (113, 50), (118, 56), (124, 50), (127, 24)]); P([(110, 44), (128, 44), (128, 40), (110, 40)], hi)     # tower
        P([(78, 24), (79, 42), (90, 42), (91, 24)]); P([(95, 24), (96, 42), (106, 42), (107, 24)])                     # funnels
        P([(77, 42), (91, 42), (91, 39), (77, 39)], hi); P([(95, 42), (107, 42), (107, 39), (95, 39)], hi)
        for a, b, d in ((140, 13, 1), (157, 14, 1), (52, 12, -1), (34, 12, -1)):
            up = 6 if a in (140, 52) else 0
            P([(a - 9, b + up), (a - 7, b + 8 + up), (a + 7, b + 8 + up), (a + 9, b + up)])
            if up: P([(a - 6, b), (a - 6, b + up), (a + 6, b + up), (a + 6, b)])
            P([(a + 6 * d, b + 6 + up), (a + 26 * d, b + 9 + up), (a + 26 * d, b + 7 + up), (a + 6 * d, b + 3 + up)])
        P([(119, 56), (119, 72), (120.5, 72), (120.5, 56)]); P([(72, 24), (72, 58), (73.5, 58), (73.5, 24)])
    elif kind == 'ca':
        P([(70, 11), (72, 20), (128, 20), (134, 12)]); P([(116, 20), (117, 38), (128, 38), (131, 20)])
        P([(94, 20), (90, 40), (101, 40), (106, 20)]); P([(76, 20), (72, 37), (82, 37), (87, 20)])
        P([(90, 40), (101, 40), (101.5, 37), (90.5, 37)], hi); P([(72, 37), (82, 37), (82.5, 34), (72.5, 34)], hi)
        for a, b, d in ((150, 14, 1), (142, 18, 1), (46, 12, -1)):
            P([(a - 7, b), (a - 6, b + 7), (a + 6, b + 7), (a + 7, b)]); P([(a + 5 * d, b + 5.5), (a + 21 * d, b + 8), (a + 21 * d, b + 6), (a + 5 * d, b + 3)])
        P([(121, 38), (121, 62), (122.5, 62), (122.5, 38)]); P([(66, 11), (66, 50), (67.5, 50), (67.5, 11)])
    else:                                                    # destroyer
        P([(100, 11), (102, 21), (140, 21), (146, 14)]); P([(126, 21), (126, 33), (138, 33), (140, 21)])
        P([(98, 12), (92, 32), (106, 32), (114, 12)]); P([(92, 32), (106, 32), (107, 28), (93, 28)], hi)
        for a, b, d in ((160, 15, 1), (148, 20, 1), (36, 12, -1)):
            P([(a - 7, b), (a - 6, b + 8), (a + 6, b + 8), (a + 7, b)]); P([(a + 5 * d, b + 6), (a + 22 * d, b + 9), (a + 22 * d, b + 6.5), (a + 5 * d, b + 3)])
        P([(121, 33), (118, 58), (120, 58), (123.5, 33)]); P([(60, 11), (62, 16), (84, 16), (84, 11)])
def tracer(up=40, c=(255, 230, 90)):
    p = spic(16, up)
    for y in range(0, up, 14): p.r(4 if y < up / 2 else 0, y, 8 if y < up / 2 else 4, y + 6, c)
    return p
def puff_frames(c1, c2, c3):
    out = []
    for k, r in enumerate((5, 9, 12, 13)):
        p = spic(32, 28); cx, cy = 16, 14
        p.e(cx - r * 1.2, cy - r, cx + r * 1.2, cy + r, (c1, c2, c3, c3)[k])
        if k in (1, 2): p.e(cx - r * .6, cy - r * .6, cx + r * .4, cy + r * .2, (c1, c2)[k - 1])
        if k == 3: p.r(8, 10, 14, 14, KEY); p.r(18, 16, 24, 20, KEY)
        out.append(p)
    return out

# ============================================================ 1. Taranto, the night of 11 November 1940
def scene_taranto():
    s = Scene(0x48 >> 3, [(0, 0, 0), (110, 120, 160), (255, 255, 200)], 0)
    p = Pic(); rr = _r.Random(2)
    p.grad(0, 172, (6, 8, 78), (10, 22, 90), (30, 50, 112), (72, 92, 140))
    for i in range(46):
        x, y = rr.randrange(640), rr.randrange(110); p.r(x // 4 * 4, y // 2 * 2, x // 4 * 4 + 4, y // 2 * 2 + 2, rr.choice(((255, 255, 220), (150, 160, 200))))
    moon(p, 116, 46, 22)
    for x, y, w_ in ((40, 74, 90), (210, 34, 70), (420, 60, 110), (560, 28, 60)):          # thin clouds in the moonlight
        p.e(x, y, x + w_, y + 9, (44, 58, 100)); p.e(x + 20, y - 4, x + w_ - 24, y + 5, (76, 92, 134))
    # the town and the castle
    x = 0
    while x < 640:
        bw = rr.choice((20, 28, 36, 44)); h = rr.choice((10, 14, 18, 24)); p.r(x, 164 - h, x + bw, 172, (34, 44, 84))
        if rr.random() < .3: p.r(x + bw // 2, 164 - h - 8, x + bw // 2 + 5, 164 - h, (34, 44, 84))
        x += bw
    for cx in (30, 74, 118): p.e(cx - 14, 134, cx + 14, 146, (28, 36, 74)); p.r(cx - 14, 140, cx + 15, 172, (28, 36, 74))
    p.r(30, 148, 118, 172, (24, 32, 66))
    # barrage balloons
    for bx, by in ((250, 96), (372, 84), (520, 92)):
        p.e(bx - 18, by - 7, bx + 18, by + 7, (74, 82, 112)); p.p([(bx - 14, by), (bx - 28, by - 8), (bx - 28, by + 8)], (60, 66, 98)); p.l([(bx, by + 6), (bx + 8, 170)], (36, 44, 76), 1)
    # water
    p.grad(172, 304, (30, 46, 92), (14, 26, 66), (6, 12, 38))
    for y in range(176, 304, 4):
        w_ = 6 + (y - 172) * .35
        for j in range(3):
            x = 116 + rr.uniform(-1, 1) * w_; p.r(int(x) - 7, y, int(x) + 7, y + 2, GA if rr.random() < .6 else GB)
        for j in range(7):
            x = rr.randrange(640); p.r(x, y, x + rr.randrange(10, 34), y + 2, rr.choice(((44, 62, 110), (10, 18, 50), GB if j == 0 else (10, 18, 50))))
    p.r(150, 172, 300, 177, (14, 16, 36))                                                 # breakwater
    warship(p, 190, 182, 150, (8, 9, 22), (52, 62, 96), 'ca', 1)
    warship(p, 316, 190, 230, (4, 5, 12), (70, 82, 120), 'bb', -1)
    warship(p, 470, 206, 270, (0, 0, 0), (84, 96, 130), 'bb', -1)
    s.background(p, 9, (255, 250, 200), (50, 72, 120))
    s.sprite('far', [swordfish(k, .42, ((22, 24, 40), (110, 120, 160), (8, 8, 16)), False) for k in (0, 1)])
    s.sprite('sf', [swordfish(k, 1.15, ((76, 66, 84), (110, 120, 160), (0, 0, 0))) for k in (0, 1)])
    s.sprite('sf2', [swordfish(2, 1.15, ((76, 66, 84), (110, 120, 160), (0, 0, 0)), False)])
    t = spic(40, 8); t.l([(2, 4), (36, 4)], (110, 120, 160), 4); t.r(30, 2, 36, 6, (255, 255, 200)); s.sprite('torp', [t])
    wk = []
    for k in (0, 1):
        t = spic(64, 8)
        for j in range(0, 64, 8): t.r(j + 4 * k, 2 + 2 * (j // 8 & 1), j + 4 + 4 * k, 4 + 2 * (j // 8 & 1), (255, 255, 200))
        wk.append(t)
    s.sprite('wake', wk)
    s.sprite('boom', boom_frames(1.25), False)
    s.sprite('spl', boom_frames(.5, ((255, 255, 200), (110, 120, 160)), True)[:4], False)
    s.sprite('fire', fire_frames(40, 36), False)
    s.sprite('trac', [tracer(44)])
    s.sprite('puff', puff_frames((255, 255, 200), (255, 150, 60), (110, 120, 160)), False)
    T = ('TARANTO, 1940. NOVEMBER 11.', 'TARANTO, 11 NOVEMBER 1940')
    s.text(0, T, ['SWORDFISH GÉPEK SZÁLLNAK FEL ÉJJEL', 'AZ ILLUSTRIOUS REPÜLŐGÉP-HORDOZÓRÓL.'],
              ['BY NIGHT, SWORDFISH AIRCRAFT TAKE OFF', 'FROM THE CARRIER ILLUSTRIOUS.'])
    s.swap(0, 7, 11, 8, 3)
    for i, (x, y) in enumerate(((-14, 30), (-28, 38), (-44, 28))):
        s.act(.1, i, 'far', x, y, 24, .6, 12)
    s.snd(.2, FXN['PLANE'])
    # flak
    for i, (t, x, y) in enumerate(((3.0, 88, 60), (3.4, 128, 64), (3.9, 100, 58), (4.6, 136, 62), (5.6, 92, 60), (6.4, 130, 60), (9.4, 60, 58), (10.6, 140, 62), (11.6, 96, 60))):
        s.act(t, 3 + i % 2, 'trac', x, y, -9 if i % 2 else 7, -62); s.kill(t + .85, 3 + i % 2)
        s.act(t + .85, 5 + i % 2, 'puff', x + (-9 if i % 2 else 5), 6 + 5 * (i % 3), 0, 1, 9, 1); s.snd(t, FXN['MG'])
    s.text(4.7, T, ['AZ OLASZ CSATAFLOTTA A KIKÖTŐBEN', 'HORGONYOZ. A TORPEDÓK CÉLBA TARTANAK.'],
                ['THE ITALIAN BATTLE FLEET LIES AT ANCHOR', 'IN THE HARBOUR. TORPEDOES AWAY!'])
    def attack(t, sl, x1, y0, tx, ty, sb, fx, fy):
        """a big Swordfish from the left, the torpedo drops at x1 and runs to tx"""
        dt = (x1 + 30) / 46
        s.act(t, sl, 'sf', -30, y0, 46, 0, 12); s.snd(t, FXN['PLANE'])
        s.act(t + dt, sl, 'sf2', x1, y0, 46, -9); s.act(t + dt, sl + 1, 'torp', x1 + 8, y0 + 18, 42, 24)
        d2 = (ty - y0 - 18) / 24
        s.kill(t + dt + d2, sl + 1); s.act(t + dt + d2, 13, 'spl', x1 + 8 + 42 * d2, ty - 17, 0, 0, 9, 1); s.snd(t + dt + d2, FXN['SPLASH'])
        x2 = x1 + 14 + 42 * d2; d3 = (tx - x2) / 26
        s.act(t + dt + d2 + .1, sl + 1, 'wake', x2 - 8, ty, 26, 0, 8)
        h = t + dt + d2 + .1 + d3
        s.kill(h, sl + 1); s.kill(max(h, t + dt + 3.0), sl)
        s.act(h, 12, 'boom', tx - 6, ty - 46, 0, 0, 7, 1); s.snd(h, FXN['BOOM'])
        s.flash(h, 5, 10, 1, (150, 90, 60), .16)
        s.act(h + .3, sb, 'fire', fx, fy, 0, 0, 8)
    attack(4.9, 8, 34, 66, 96, 92, 14, 104, 66)
    attack(7.4, 10, 56, 74, 128, 98, 15, 138, 70)
    s.text(9.6, T, ['REGGELRE HÁROM CSATAHAJÓ SÉRÜLT MEG.', 'MOST A TENGERALATTJÁRÓKON A SOR.'],
                ['THREE BATTLESHIPS HAVE BEEN HIT.', 'NOW IT IS THE SUBMARINES\' TURN.'])
    s.end(14.4)
    return s

# ---- more drawings -------------------------------------------------------------------------
WHT, STL, ORG, RED, DRD, PUR = (255, 255, 200), (109, 146, 170), (255, 146, 0), (255, 0, 0), (109, 0, 0), (109, 0, 170)
def merchant(p, x, y, L, c, hi, deck, face=1, tanker=False):
    k = L / 200.0
    q = lambda pts: [(x + (a if face > 0 else 200 - a) * k, y - b * k) for a, b in pts]
    P = lambda pts, col=c: p.p(q(pts), col)
    P([(6, 0), (0, 16), (16, 18), (172, 16), (200, 24), (190, 0)])
    P([(0, 16), (16, 18), (172, 16), (200, 24), (199, 21), (172, 13), (16, 15), (1, 13)], hi)
    if tanker:
        P([(10, 17), (12, 40), (46, 40), (48, 17)], deck); P([(22, 40), (22, 62), (36, 62), (36, 40)]); P([(22, 62), (36, 62), (36, 56), (22, 56)], hi)
        P([(104, 17), (106, 40), (128, 40), (130, 17)], deck)
        P([(48, 22), (104, 22), (104, 20), (48, 20)]); P([(130, 22), (174, 22), (174, 20), (130, 20)])
        for a in (76, 156): P([(a, 17), (a, 56), (a + 2.5, 56), (a + 2.5, 17)])
    else:
        P([(72, 17), (74, 44), (118, 44), (120, 17)], deck); P([(88, 44), (88, 70), (104, 70), (104, 44)]); P([(88, 66), (104, 66), (104, 60), (88, 60)], hi)
        P([(110, 44), (110, 52), (120, 52), (120, 44)], deck)
        for a in (40, 146):
            P([(a, 17), (a, 66), (a + 3, 66), (a + 3, 17)]); P([(a, 24), (a - 24, 48), (a - 22, 50), (a + 2, 28)]); P([(a, 24), (a + 24, 48), (a + 22, 50), (a - 1, 28)])
        P([(4, 17), (5, 28), (18, 28), (20, 17)], deck)
def ship_spr(kind, L, c, hi, deck=None, face=1, foam=WHT, top=74):
    """a ship as a sprite: bottom row = its waterline with the bow wave"""
    k = L / 200.0; W, H = (int(L) + 23) // 8 * 8, int(top * k + 8) // 2 * 2
    p = spic(W, H); y = H - 4
    if kind in ('mer', 'tan'): merchant(p, 8, y, L, c, hi, deck or hi, face, kind == 'tan')
    else: warship(p, 8, y, L, c, hi, kind, face)
    if foam:
        rr = _r.Random(L)
        for j in range(0, W, 8):
            if rr.random() < .6: p.r(j, H - 4, j + 8, H - 2, foam)
        bx = W - 28 if face > 0 else 4
        p.r(bx, H - 6, bx + 24, H - 2, foam)
        for j in range(4, W, 16): p.r(j, H - 2, j + 8, H, foam)
    return p
def sea(p, y0, cols, rr, seed_c, glints=2, dy=4):
    p.grad(y0, 304, *cols)
    for y in range(y0 + 4, 304, dy):
        f = (y - y0) / (304 - y0)
        for j in range(8):
            x = rr.randrange(640) // 4 * 4; p.r(x, y, x + 8 + int(rr.randrange(8, 36) * (.4 + f)) // 4 * 4, y + 2, seed_c[j % len(seed_c)])
        for j in range(glints):
            x = rr.randrange(640) // 4 * 4; p.r(x, y, x + 8 + int(20 * f) // 4 * 4, y + 2, GA if (j + y // dy) & 1 else GB)
def cloud(p, x, y, w_, c, hi, rr):
    for j in range(int(w_ / 9)):
        a = rr.random(); r = (6 + 9 * rr.random()) * (1 - abs(a - .5)); p.e(x + a * w_ - r * 1.8, y - r, x + a * w_ + r * 1.8, y + r * .6, c)
    for j in range(int(w_ / 14)):
        a = .15 + .7 * rr.random(); r = 3 + 5 * rr.random(); p.e(x + a * w_ - r * 2, y - 5 - r, x + a * w_ + r * 1.4, y - 5 + r * .4, hi)
def bomber(prop, s=1.0, c=((60, 60, 70), STL, (0, 0, 0)), tri=False, face=1):
    """a twin / three-engined bomber from the side"""
    W, H = int(128 * s) // 8 * 8, int(44 * s) // 2 * 2
    p = spic(W, H); b, hi, dk = c
    q = lambda pts: [((x if face > 0 else 128 - x) * s, y * s) for x, y in pts]
    p.p(q([(6, 20), (40, 16), (84, 11), (104, 13), (118, 20), (116, 27), (90, 31), (40, 28), (8, 24)]), b)
    p.p(q([(6, 3), (18, 3), (28, 19), (8, 22)]), b); p.p(q([(0, 21), (26, 19), (26, 23), (0, 24)]), dk)
    p.p(q([(84, 12), (96, 12), (106, 19), (88, 19)]), hi)
    p.p(q([(44, 23), (86, 21), (90, 25), (46, 28)]), hi)
    p.p(q([(74, 21), (102, 21), (106, 25), (102, 32), (78, 31)]), dk)
    if tri: p.p(q([(110, 15), (120, 17), (120, 26), (110, 28)]), dk)
    for x, y in ((107, 26),) + (((122, 21),) if tri else ()):
        h = 11 if prop == 0 else 4; p.l(q([(x, y - h), (x, y + h)]), hi, max(2, int(3 * s)))
    p.p(q([(52, 17), (62, 16), (62, 23), (52, 24)]), WHT if tri else dk)
    return p
def stuka(s=1.0, c=((60, 60, 70), STL, (0, 0, 0)), rot=52, bomb=True):
    """Ju 87 in a dive to the right"""
    W, H = int(80 * s) // 8 * 8, int(60 * s) // 2 * 2
    p = spic(W, H); a = _m.radians(rot); b, hi, dk = c
    q = lambda pts: [((40 + x * _m.cos(a) - y * _m.sin(a) * .9) * s, (30 + x * _m.sin(a) * .62 + y * _m.cos(a) * .8) * s) for x, y in pts]
    p.p(q([(-40, -3), (10, -7), (28, -6), (34, 0), (28, 6), (-40, 3)]), b); p.p(q([(-40, -4), (-46, -18), (-36, -18), (-28, -4)]), b)
    p.p(q([(-10, 2), (16, 2), (20, 10), (-16, 12)]), dk); p.p(q([(-6, -7), (0, -13), (10, -12), (14, -6)]), hi)
    p.l(q([(8, 6), (10, 20)]), dk, max(3, int(5 * s))); p.e(*(lambda z: (z[0] - 5 * s, z[1] - 4 * s, z[0] + 5 * s, z[1] + 4 * s))(q([(12, 20)])[0]), dk)
    if bomb: p.l(q([(-6, 14), (14, 14)]), hi, max(3, int(5 * s)))
    return p
def smoke_frames(w=48, h=80, c1=(60, 60, 70), c2=None, n=3):
    out = []; rr = _r.Random(3); bl = [(rr.random(), rr.random(), rr.random()) for _ in range(20)]
    for k in range(n):
        p = spic(w, h)
        for j, (a, b, c) in enumerate(bl):
            t = (j / 20 + k / n / 6.7) % 1; r = w * (.10 + .20 * t); x = w * .26 + t * w * .4 + (a - .5) * w * .5 * t; y = h - 4 - t * (h - 10 - r * .5)
            p.e(x - r, y - r * .7, x + r, y + r * .7, c1 if not c2 or b < .6 else c2)
        out.append(p)
    return out
def walkers(n, c, hat, w=64, h=40, flag=False, gun=False, seed=1):
    """n men in file walking to the right, 2 frames"""
    out = []
    for k in range(2):
        p = spic(w, h); rr = _r.Random(seed); st = w / n
        for j in range(n):
            x = int(j * st + 4) // 4 * 4; o = (j + k) & 1; y = 2 * o + 2
            p.r(x + 2, y + 6, x + 10, y + 12, hat); p.r(x, y + 12, x + 12, y + 26, c)
            if o: p.r(x, y + 26, x + 4, h, c); p.r(x + 8, y + 26, x + 12, h - 2, c)
            else: p.r(x + 4, y + 26, x + 8, h, c)
            if gun: p.l([(x - 2, y + 22), (x + 14, y + 8)], c, 3)
            elif rr.random() < .7: p.r(x + (8 if o else 12), y + 4, x + (12 if o else 16), y + 16, hat)
            if flag and j == n - 1:
                p.r(x + 12, 0, x + 14, y + 20, c); p.p([(x + 10, 0), (x - 8, 2 + 2 * k), (x - 8, 12 - 2 * k), (x + 10, 12)], WHT)
        out.append(p)
    return out
def tank(s, c, hi, dk, k=0):
    W, H = int(120 * s) // 8 * 8, int(52 * s) // 2 * 2
    p = spic(W, H); q = lambda pts: [(x * s, y * s) for x, y in pts]
    p.p(q([(6, 34), (14, 24), (88, 24), (102, 32), (98, 48), (12, 48)]), c)
    p.p(q([(34, 24), (38, 10), (70, 8), (76, 24)]), c); p.p(q([(38, 10), (70, 8), (70, 11), (38, 13)]), hi)
    p.p(q([(74, 13), (116, 11), (116, 15), (74, 18)]), c); p.p(q([(14, 24), (88, 24), (88, 27), (14, 27)]), hi)
    p.p(q([(4, 38), (12, 34), (94, 34), (104, 40), (94, 52), (14, 52)]), dk)
    for j in range(5): p.e((14 + j * 17 + 4 * k) * s, 38 * s, (24 + j * 17 + 4 * k) * s, 49 * s, c)
    p.l(q([(44, 10), (40, -10)]), c, 2)
    return p
def gulls():
    out = []
    for k in range(2):
        p = spic(24, 10); y = 2 if k == 0 else 8
        p.l([(2, y), (10, 5), (12, 6), (14, 5), (22, y)], WHT, 3); out.append(p)
    return out
def harbour(p, y, st, dk, hi, win, rr, wallh=44, dome=None):
    """Valletta: houses in steps, church domes, the bastion; y = the foot of the wall"""
    top = y - wallh
    for row, (dh, f) in enumerate(((30, .82), (14, .94))):
        x = -10 + 17 * row
        while x < 640:
            bw = rr.choice((28, 36, 44, 56)); h = rr.choice((14, 20, 26, 32)) + 14; c = tuple(int(v * f * rr.uniform(.9, 1.06)) for v in st)
            c = tuple(min(255, v) for v in c)
            p.r(x, top - h - dh + 14, x + bw - 2, top + 4, c); p.r(x, top - h - dh + 14, x + bw - 2, top - h - dh + 16, hi); p.r(x + bw - 6, top - h - dh + 16, x + bw - 2, top + 4, dk)
            for wx in range(x + 6, x + bw - 12, 12):
                for wy in range(top - h - dh + 20, top - 2, 10): p.r(wx // 4 * 4, wy // 2 * 2, wx // 4 * 4 + 4, wy // 2 * 2 + 4, win if rr.random() < .8 else hi)
            x += bw
    if dome:
        d0 = top - 58
        p.e(330, d0 - 26, 410, d0 + 40, dome); p.r(330, d0 + 8, 410, top + 2, st); p.r(364, d0 - 40, 376, d0 - 24, st); p.r(368, d0 - 48, 372, d0 - 40, hi)
        for x in range(336, 408, 12): p.r(x, d0 + 14, x + 4, d0 + 28, dk)
        for bx in (290, 430): p.r(bx, d0 - 8, bx + 24, top + 2, st); p.r(bx + 8, d0 + 2, bx + 16, d0 + 14, dk); p.p([(bx - 2, d0 - 8), (bx + 12, d0 - 24), (bx + 26, d0 - 8)], dome)
    p.p([(0, top), (640, top), (640, y), (0, y)], st); p.r(0, top, 640, top + 3, hi)
    for yy in range(top + 8, y, 8):
        for x in range((yy * 5) % 40, 640, 40): p.r(x, yy, x + 34, yy + 1, dk)
    for bx in (70, 230, 520): p.p([(bx, top - 4), (bx + 60, top - 4), (bx + 70, y), (bx - 10, y)], tuple(int(v * .93) for v in st)); p.r(bx + 56, top, bx + 62, y, dk); p.r(bx, top - 4, bx + 60, top - 1, hi)

# ============================================================ 2. The Tarigo convoy, 16 April 1941
def scene_tarigo():
    s = Scene(9, [(0, 0, 0), (73, 73, 85), WHT], 0); p = Pic(); rr = _r.Random(12)
    p.grad(0, 150, (4, 4, 46), (8, 14, 70), (28, 40, 100), (60, 72, 126))
    for i in range(50):
        x, y = rr.randrange(640) // 4 * 4, rr.randrange(100) // 2 * 2; p.r(x, y, x + 4, y + 2, rr.choice(((255, 255, 220), (130, 140, 190))))
    moon(p, 560, 40, 18)
    for x, y, w_ in ((60, 40, 120), (260, 66, 150), (470, 56, 130), (0, 92, 110)): p.e(x, y, x + w_, y + 9, (36, 44, 92)); p.e(x + 24, y - 3, x + w_ - 20, y + 4, (66, 78, 126))
    p.p([(0, 150), (0, 145), (90, 143), (200, 147), (260, 150)], (10, 14, 40))                   # the low shoals
    sea(p, 150, ((34, 48, 96), (12, 26, 84), (8, 14, 60)), rr, ((44, 60, 110), (6, 10, 40)), 1)
    for y in range(154, 304, 4):
        w_ = 6 + (y - 150) * .3
        for j in range(3): x = 560 + rr.uniform(-1, 1) * w_; p.r(int(x) - 7, y, int(x) + 7, y + 2, GA if rr.random() < .6 else GB)
    K = ((6, 7, 20), (70, 82, 124), (22, 26, 50))
    merchant(p, 250, 160, 92, *K); merchant(p, 520, 162, 110, *K); warship(p, 390, 156, 90, K[0], K[1], 'dd')
    s.background(p, 9, (255, 250, 200), (44, 62, 116))
    s.sprite('dd', [ship_spr('dd', 200, (0, 0, 0), (73, 73, 85))])
    sk = []
    for k in range(5):                                       # a freighter goes down by the stern
        q = spic(152, 80); merchant(q, 6, 70, 136, (0, 0, 0), (73, 73, 85), (0, 0, 0))
        if k:
            im = q.im.rotate(-(0, 5, 11, 18, 26)[k], resample=_Im.NEAREST, center=(76, 66), fillcolor=KEY); q = spic(152, 80); q.im.paste(im, (0, (0, 6, 16, 30, 46)[k])); q.d = _Dr.Draw(q.im)
            q.r(0, 72, 152, 80, KEY)
        q.r(20, 70, 132, 72, WHT if k & 1 else (73, 73, 85)); sk.append(q)
    s.sprite('sink', sk, False)
    f = spic(24, 14); f.e(2, 1, 20, 12, ORG); f.e(8, 3, 22, 10, WHT); s.sprite('fl', [f], False)
    f = spic(8, 4); f.r(0, 0, 8, 2, WHT); f.r(0, 2, 4, 4, ORG); s.sprite('sh', [f])
    s.sprite('boom', boom_frames(.95), False); s.sprite('fire', fire_frames(40, 36), False)
    s.sprite('spl', boom_frames(.5, (WHT, STL), True)[:4], False)
    T = ('KERKENNAH, 1941. ÁPRILIS 16.', 'KERKENNAH, 16 APRIL 1941')
    s.text(0, T, ['MÁLTÁRÓL NÉGY BRIT ROMBOLÓ FUT KI', 'EGY TENGELYKONVOJ NYOMÁBAN.'], ['FOUR BRITISH DESTROYERS LEAVE MALTA', 'TO HUNT AN AXIS CONVOY.'])
    s.swap(0, 7, 10, 9, 3)
    s.act(.04, 2, 'sink', 104, 60)                            # the freighter in the middle, still whole
    s.act(.1, 6, 'dd', -54, 86, 8.5); s.act(.1, 7, 'dd', -112, 104, 11)
    def shot(t, gx, gy, tx, ty, hit, sl):
        s.act(t, 10 + sl, 'fl', gx, gy); s.kill(t + .16, 10 + sl); s.snd(t, FXN['GUN'])
        d = .55; s.act(t + .08, 12 + sl, 'sh', gx + 5, gy, (tx - gx - 5) / d, (ty - gy) / d); s.kill(t + .08 + d, 12 + sl)
        if hit: s.act(t + .1 + d, 8 + sl, 'boom', tx - 9, ty - 28, 0, 0, 7, 1); s.snd(t + .1 + d, FXN['BOOM']); s.flash(t + .1 + d, 7, 9, 2, (150, 90, 60), .14)
        else: s.act(t + .1 + d, 8 + sl, 'spl', tx - 5, ty - 16, 0, 0, 8, 1); s.snd(t + .1 + d, FXN['SPLASH'])
    xa = lambda t: -54 + 8.5 * t + 44
    xb = lambda t: -112 + 11 * t + 44
    s.text(4.6, T, ['HAJNALI KÉT ÓRAKOR CSAPNAK LE:', 'ÖT SZÁLLÍTÓ, HÁROM ROMBOLÓ A CÉL.'], ['THEY STRIKE AT TWO IN THE MORNING:', 'FIVE TRANSPORTS, THREE DESTROYERS.'])
    shot(4.7, xa(4.7), 97, 86, 84, 0, 0); shot(5.5, xa(5.5), 97, 74, 78, 1, 1); s.act(6.4, 0, 'fire', 70, 58, 0, 0, 8)
    shot(6.6, xa(6.6), 97, 120, 84, 1, 0); s.act(7.5, 3, 'fire', 118, 64, 0, 0, 8); shot(7.5, xa(7.5), 97, 146, 80, 1, 1); s.act(8.4, 1, 'fire', 140, 59, 0, 0, 8)
    s.act(8.6, 2, 'sink', 104, 60, 0, 0, 1.1, 2); s.kill(9.8, 3); s.snd(8.8, FXN['CREAK'])
    shot(8.8, xb(8.8), 115, 122, 84, 1, 0)
    s.text(9.8, T, ['A KONVOJ MEGSEMMISÜL, DE A MOHAWK', 'IS ODAVÉSZ. A VADÁSZAT FOLYTATÓDIK.'], ['THE CONVOY IS WIPED OUT, BUT MOHAWK', 'IS LOST TOO. THE HUNT GOES ON.'])
    s.move(10.8, 7, 0, 0); X = -112 + 11 * 10.8
    s.act(10.8, 14, 'boom', X + 14, 103, 0, 0, 7, 1); s.snd(10.8, FXN['TORP']); s.flash(10.8, 10, 8, 2, (150, 90, 60), .16); s.act(11.2, 15, 'fire', X + 20, 118, 0, 0, 8)
    s.end(14.6); return s

# ============================================================ 3. Force K enters Malta, 21 October 1941
def scene_forcek():
    s = Scene(9, [(36, 36, 85), (146, 146, 170), WHT], 1); p = Pic(); rr = _r.Random(5)
    p.grad(0, 130, (60, 130, 225), (120, 180, 240), (200, 220, 235))
    for x, y, w_ in ((40, 40, 130), (300, 26, 170), (520, 52, 120)): cloud(p, x, y, w_, (205, 220, 240), (255, 255, 255), rr)
    harbour(p, 172, (225, 190, 120), (160, 120, 70), (255, 232, 170), (90, 70, 60), rr, 44, (205, 120, 80))
    sea(p, 172, ((40, 120, 180), (20, 90, 170), (10, 60, 140)), rr, ((70, 150, 200), (14, 66, 140)), 2)
    p.r(0, 272, 640, 304, (170, 140, 90)); p.r(0, 272, 640, 275, (240, 210, 150))                 # the quay in front, with people
    for x in range(0, 640, 44): p.r(x, 280, x + 2, 304, (120, 92, 60))
    for x in range(6, 640, 18):
        c = rr.choice(((40, 40, 110), (240, 240, 230), (170, 40, 40), (90, 60, 40), (40, 40, 110))); x += rr.randrange(-3, 4)
        p.r(x // 4 * 4, 274, x // 4 * 4 + 12, 292, c); p.r(x // 4 * 4 + 4, 264, x // 4 * 4 + 8, 274, rr.choice(((90, 60, 40), (240, 190, 140), (60, 40, 30))))
    s.background(p, 8, (255, 255, 230), (60, 140, 200))
    G = ((73, 73, 85), (146, 146, 170))
    s.sprite('ca', [ship_spr('ca', 248, (36, 36, 85), (146, 146, 170), top=66)]); s.sprite('dd', [ship_spr('dd', 176, (36, 36, 85), (146, 146, 170), top=62)])
    s.sprite('gull', gulls())
    fl = []
    for k in range(2):
        q = spic(48, 20); q.r(0, 0, 4, 20, (36, 36, 85))
        q.p([(4, 2 - k), (24, 2 + k), (46, 2 - k), (46, 14 - k), (24, 14 + k), (4, 14 - k)], WHT); q.r(20, 1, 28, 15, RED); q.r(4, 6, 46, 10, RED); fl.append(q)
    s.sprite('flag', fl, False)
    wv = []
    for k in range(2):
        q = spic(56, 22)
        for j, x in enumerate((0, 20, 40)):
            u = (j + k) & 1; q.r(x + 4, 8, x + 12, 22, (RED, (36, 36, 85), WHT)[j]); q.r(x + 4, 2, x + 8, 8, ORG); q.r(x + 12, 0 if u else 6, x + 16, 10, ORG)
            if u and j == 1: q.r(x + 8, 0, x + 16, 2, WHT)
        wv.append(q)
    s.sprite('wave', wv, False)
    T = ('MÁLTA, 1941. OKTÓBER 21.', 'MALTA, 21 OCTOBER 1941')
    s.text(0, T, ['BEFUT A FORCE K: AZ AURORA, A PENELOPE,', 'A LANCE ÉS A LIVELY.'], ['FORCE K ARRIVES: AURORA, PENELOPE,', 'LANCE AND LIVELY.'])
    s.swap(0, 8, 11, 6, 3)
    s.act(.04, 0, 'flag', 16, 44, 0, 0, 5); s.act(.12, 1, 'flag', 140, 48, 0, 0, 4)
    s.act(.04, 6, 'dd', 22, 88, 14); s.act(.1, 4, 'ca', -70, 80, 14); s.act(5.4, 5, 'ca', -70, 82, 14); s.act(10.6, 7, 'dd', -52, 88, 15)
    for i, (x, y, v) in enumerate(((-10, 24, 13), (-26, 34, 14), (165, 16, -11))): s.act(.2 + i * .1, 9 + i, 'gull', x, y, v, .4, 5 - i)
    for i, x in enumerate((14, 58, 98, 134)): s.act(.1 + i * .06, 12 + i, 'wave', x, 130, 0, 0, 4 + i % 2)
    for t in (1.4, 6.4, 11.4): s.snd(t, FXN['BELL'])
    s.text(4.8, T, ['KÉT CIRKÁLÓ, KÉT ROMBOLÓ. A CÉLJUK A', 'LÍBIAI UTÁNPÓTLÁS ELVÁGÁSA.'], ['TWO CRUISERS, TWO DESTROYERS. THEIR JOB:', 'TO CUT THE SUPPLY LINE TO LIBYA.'])
    s.text(9.8, T, ['A FLOTTILLA TÖBBÉ NINCS EGYEDÜL', 'A TENGEREN.'], ['THE FLOTILLA IS NO LONGER ALONE', 'AT SEA.'])
    s.end(14.6); return s

# ============================================================ 4. The siege of Malta, February 1942
def scene_siege():
    s = Scene(9, [(0, 0, 0), (73, 73, 85), WHT], 2); p = Pic(); rr = _r.Random(21)
    p.grad(0, 150, (70, 80, 120), (130, 120, 130), (210, 150, 110))
    for x, y, w_ in ((20, 34, 200), (330, 24, 220), (180, 60, 160)): cloud(p, x, y, w_, (110, 105, 125), (160, 145, 145), rr)
    for x, w_ in ((150, 70), (470, 90)):                                                   # standing smoke over the town
        for j in range(26): r = 10 + 26 * j / 26; a = x + j * 2.2 + rr.uniform(-6, 6); p.e(a - r * 1.3, 116 - j * 4.4 - r * .5, a + r * 1.3, 116 - j * 4.4 + r * .5, (64 + j, 60 + j, 68 + j))
    harbour(p, 208, (190, 150, 100), (110, 80, 56), (232, 196, 140), (60, 44, 44), rr, 40, (150, 88, 64))
    for x, w_ in ((196, 46), (486, 50)):                                                  # ruins
        p.p([(x, 170), (x, 142), (x + 10, 148), (x + 16, 134), (x + 26, 150), (x + 34, 144), (x + w_, 158), (x + w_, 170)], (90, 66, 52)); p.r(x + 8, 152, x + 16, 160, (30, 22, 26)); p.r(x + 26, 156, x + 32, 164, (30, 22, 26))
    sea(p, 208, ((70, 90, 110), (40, 60, 90), (24, 36, 60)), rr, ((100, 110, 120), (30, 44, 70)), 1)
    p.p([(0, 304), (0, 250), (60, 244), (170, 244), (210, 262), (230, 304)], (70, 56, 44)); p.p([(0, 250), (60, 244), (170, 244), (210, 262), (206, 266), (166, 248), (60, 248), (0, 254)], (130, 104, 76))   # gun pit
    for j in range(16): x = 8 + j * 13; y = 254 + (j > 12) * 8 + rr.randrange(3); p.e(x - 9, y - 5, x + 9, y + 5, (112, 92, 66)); p.r(x - 6, y - 4, x + 4, y - 2, (146, 122, 88))
    K = (20, 20, 28)
    p.p([(96, 250), (102, 230), (134, 230), (142, 250)], K); p.p([(104, 234), (112, 214), (134, 222), (128, 238)], K); p.l([(118, 226), (178, 182)], K, 7)   # 3.7 inch gun
    for x, y in ((70, 226), (84, 230), (150, 228)): p.r(x, y, x + 12, y + 24, K); p.e(x - 1, y - 9, x + 13, y + 1, (60, 60, 50)); 
    s.background(p, 9, (190, 180, 160), (60, 84, 110))
    B = ((0, 0, 0), (73, 73, 85), (0, 0, 0))
    s.sprite('ju', [bomber(k, .5, B) for k in (0, 1)]); s.sprite('st', [stuka(.9, B)]); s.sprite('st2', [stuka(.9, B, -14, False)])
    q = spic(8, 10); q.r(0, 0, 8, 10, (0, 0, 0)); q.r(2, 2, 4, 6, STL); s.sprite('bomb', [q], False)
    s.sprite('boom', boom_frames(1.05), False); s.sprite('fire', fire_frames(40, 36), False)
    s.sprite('puff', puff_frames(WHT, ORG, (73, 73, 85)), False)
    f = spic(40, 24); f.e(4, 2, 34, 22, ORG); f.e(10, 6, 30, 18, WHT); s.sprite('mz', [f], False)
    s.sprite('spl', boom_frames(.62, (WHT, STL), True)[:4], False)
    T = ('MÁLTA, 1942. FEBRUÁR', 'MALTA, FEBRUARY 1942')
    s.text(0, T, ['A LUFTWAFFE SZICÍLIÁBÓL TÁMAD. CSAK', 'JANUÁRBAN 263 LÉGITÁMADÁS ÉRTE MÁLTÁT.'], ['THE LUFTWAFFE STRIKES FROM SICILY:', '263 AIR RAIDS ON MALTA IN JANUARY ALONE.'])
    s.swap(0, 8, 13, 6, 3); s.snd(.2, FXN['KLAXON'])
    s.act(.05, 14, 'fire', 118, 63, 0, 0, 8)
    for i, (x, y) in enumerate(((-16, 10), (-32, 18), (-46, 8))): s.act(.1, i, 'ju', x, y, 19, .3, 12)
    def gun(t, x, y):
        s.act(t, 13, 'mz', 41, 82); s.kill(t + .14, 13); s.snd(t, FXN['GUN'])
        s.act(t + .5, 11 + int(t * 2) % 2, 'puff', x, y, 1, 1, 8, 1)
    for t, x, y in ((1.6, 20, 20), (2.6, 60, 8), (3.6, 44, 26), (5.0, 92, 22), (6.4, 70, 10), (7.8, 110, 30), (9.2, 80, 24), (10.8, 120, 12), (12.4, 100, 24)): gun(t, x, y)
    def bomb(t, x, y0, ty, sl, water=0):
        d = (ty - y0) / 62; s.act(t, sl, 'bomb', x, y0, 9, 62); s.kill(t + d, sl); X = x + 9 * d
        s.act(t + d, sl, 'spl' if water else 'boom', X - (6 if water else 10), ty - (20 if water else 34), 0, 0, 7, 1); s.snd(t + d, FXN['SPLASH' if water else 'BOMB'])
        if not water: s.flash(t + d, 6, 8, 3, (255, 200, 120), .12)
    bomb(3.0, 44, 18, 86, 4); bomb(3.5, 62, 20, 112, 5, 1); bomb(4.2, 84, 18, 84, 6)
    s.act(5.3, 15, 'fire', 88, 66, 0, 0, 8)
    s.text(4.8, T, ['A LÉGVÉDELEM ÉJJEL-NAPPAL TÜZEL,', 'DE A KIKÖTŐ IS ÉG.'], ['THE GUNS FIRE DAY AND NIGHT,', 'BUT THE HARBOUR IS BURNING.'])
    for t, x, sl, ty, w_ in ((5.6, 40, 8, 84, 0), (7.4, 84, 9, 114, 1), (9.0, 14, 8, 80, 0)):
        s.act(t, sl, 'st', x, 0, 26, 32); s.snd(t, FXN['PLANE']); s.act(t + 1.35, sl, 'st2', x + 35, 43, 44, -20); s.kill(t + 3.4, sl)
        bomb(t + 1.35, x + 42, 62, ty, 4 + sl - 8, w_)
    s.act(9.6, 7, 'fire', 40, 64, 0, 0, 8)
    s.text(9.8, T, ['A SZIGET KITART.', 'ÖN ÚJRA KIFUT.'], ['THE ISLAND HOLDS OUT.', 'YOU PUT TO SEA AGAIN.'])
    s.end(14.4); return s

# ============================================================ 5. Harpoon and Vigorous, June 1942
def scene_convoys():
    s = Scene(9, [(36, 36, 85), (146, 146, 170), WHT], 2); p = Pic(); rr = _r.Random(8)
    p.grad(0, 140, (40, 110, 220), (110, 175, 240), (210, 225, 235))
    for x, y, w_ in ((10, 56, 150), (250, 30, 190), (470, 70, 150)): cloud(p, x, y, w_, (200, 215, 235), (255, 255, 255), rr)
    sea(p, 140, ((70, 150, 200), (24, 100, 175), (10, 62, 140)), rr, ((90, 165, 210), (12, 74, 150)), 2)
    for x, L, kn in ((30, 70, 0), (150, 60, 1), (540, 64, 0)): merchant(p, x, 146, L, (80, 100, 130), (130, 150, 170), (120, 140, 160), 1, kn)
    s.background(p, 8, (255, 255, 230), (60, 145, 200))
    G = ((36, 36, 85), (146, 146, 170))
    s.sprite('tan', [ship_spr('tan', 200, *G, top=66)]); s.sprite('mer', [ship_spr('mer', 136, *G)]); s.sprite('dd', [ship_spr('dd', 136, *G, top=62)])
    s.sprite('sm', [bomber(k, .82, (STL, (146, 146, 170), (36, 36, 85)), True, -1) for k in (0, 1)], False)
    s.sprite('far', [bomber(0, .32, ((36, 36, 85), (36, 36, 85), (36, 36, 85)), False, -1)])
    s.sprite('fleet', [ship_spr('bb', 96, (36, 36, 85), (36, 36, 85), foam=None)])
    s.sprite('spl', boom_frames(.65, (WHT, STL), True)[:4], False); s.sprite('boom', boom_frames(.75), False)
    s.sprite('puff', puff_frames(WHT, ORG, (146, 146, 170)), False); s.sprite('fire', fire_frames(32, 28), False)
    q = spic(12, 4); q.r(0, 0, 12, 4, ORG); s.sprite('gf', [q], False)
    T = ('FÖLDKÖZI-TENGER, 1942. JÚNIUS', 'MEDITERRANEAN, JUNE 1942')
    s.text(0, T, ['MÁLTA ÉHEZIK. KÉT KONVOJ INDUL:', 'GIBRALTÁRBÓL ÉS ALEXANDRIÁBÓL.'], ['MALTA IS STARVING. TWO CONVOYS SAIL:', 'FROM GIBRALTAR AND FROM ALEXANDRIA.'])
    s.swap(0, 7, 9, 10, 3)
    s.act(.05, 3, 'mer', 64, 62, 1.6); s.act(.05, 5, 'tan', 8, 80, 2.4); s.act(.05, 7, 'dd', 88, 112, 3.4); s.snd(.4, FXN['BELL'])
    s.text(4.8, T, ['OLASZ ÉS NÉMET GÉPEK TÁMADNAK,', 'AZ OLASZ CSATAFLOTTA IS KIFUT.'], ['ITALIAN AND GERMAN AIRCRAFT ATTACK, AND', 'THE ITALIAN BATTLE FLEET PUTS TO SEA.'])
    for i, (x, y) in enumerate(((162, 14), (176, 22), (190, 12))): s.act(3.4, i, 'far', x, y, -22)
    for t, x, y in ((4.4, 130, 10), (5.0, 108, 24), (5.8, 96, 8), (6.6, 70, 22), (7.6, 50, 12), (9.0, 30, 20)): s.act(t, 9 + int(t * 5) % 2, 'puff', x, y, 1, 1, 8, 1); s.snd(t, FXN['GUN'])
    for t, x, y, sl in ((5.9, 50, 58, 11), (6.3, 66, 98, 12), (6.9, 130, 86, 11), (8.6, 20, 104, 12)): s.act(t, sl, 'spl', x, y, 0, 0, 7, 1); s.snd(t, FXN['SPLASH'])
    s.act(6.2, 13, 'sm', 164, 40, -44, .6, 12); s.snd(6.2, FXN['PLANE']); s.act(8.3, 14, 'sm', 164, 50, -48, -1.4, 12); s.snd(8.3, FXN['PLANE'])
    X = 64 + 1.6 * 7.9; s.act(7.9, 15, 'boom', X + 6, 58, 1.6, 0, 7, 1); s.snd(7.9, FXN['BOOM']); s.flash(7.9, 7, 6, 4, (255, 220, 140), .12); s.act(8.3, 4, 'fire', X + 14, 66, 1.6, 0, 8)
    s.text(9.8, T, ['HA A FLOTTA ELÉRI A KONVOJT, VÉGE.', 'VALAKINEK MEG KELL TALÁLNIA.'], ['IF THE FLEET REACHES THE CONVOY, IT IS', 'OVER. SOMEBODY HAS TO FIND IT.'])
    for i, x in enumerate((160, 186)): s.act(9.6, i, 'fleet', x, 55 - i, -10)
    for t, i in ((11.6, 0), (12.3, 1), (13.0, 0), (13.6, 1)): s.act(t, 2, 'gf', (160, 186)[i] - 10 * (t - 9.6) + 2, 67); s.kill(t + .16, 2); s.snd(t, FXN['FAR'])
    s.act(12.6, 11, 'spl', 118, 90, 0, 0, 7, 1); s.act(13.3, 12, 'spl', 70, 68, 0, 0, 7, 1)
    s.end(14.6); return s

# ============================================================ 6. El Alamein, 23 October 1942
def scene_alamein():
    s = Scene(9, [(0, 0, 0), (73, 73, 42), WHT], 2); p = Pic(); rr = _r.Random(31)
    p.grad(0, 184, (4, 4, 40), (14, 14, 70), (44, 34, 84), (96, 60, 84))
    for i in range(80):
        x, y = rr.randrange(640) // 4 * 4, rr.randrange(140) // 2 * 2; p.r(x, y, x + 4, y + 2, rr.choice(((255, 255, 220), (140, 140, 190), (90, 90, 150))))
    moon(p, 90, 44, 20)
    p.p([(0, 184), (0, 176), (120, 170), (260, 178), (400, 168), (560, 176), (640, 170), (640, 190), (0, 190)], (24, 18, 44))
    p.grad(184, 304, (92, 66, 70), (70, 50, 52), (34, 24, 32))
    for y in range(190, 304, 6):
        for j in range(7): x = rr.randrange(640); w_ = rr.randrange(20, 90); p.e(x, y, x + w_, y + 3, rr.choice(((116, 86, 80), (48, 34, 42))))
    for j in range(24): x, y = rr.randrange(640), rr.randrange(200, 300); p.p([(x, y), (x + 6, y - 7), (x + 8, y), (x + 14, y - 5), (x + 14, y + 1)], (22, 18, 26))
    K = (4, 3, 8); HL = (110, 84, 84)
    guns = ((60, 236, 1.0), (246, 246, 1.15), (440, 260, 1.35))
    for gx, gy, g in guns:                                                                  # 25-pounders with their crews
        q = lambda pts: [(gx + a * g, gy + b * g) for a, b in pts]
        p.e(gx - 12 * g, gy - 16 * g, gx + 20 * g, gy + 8 * g, K); p.e(gx - 5 * g, gy - 10 * g, gx + 13 * g, gy + 3 * g, HL); p.e(gx - 2 * g, gy - 8 * g, gx + 10 * g, gy + 1 * g, K)
        p.p(q([(-60, 6), (0, -8), (4, -2), (-58, 10)]), K); p.p(q([(6, -34), (12, -34), (18, 0), (10, 0)]), K); p.l(q([(-10, -10), (62, -38)]), K, int(7 * g)); p.l(q([(54, -36), (64, -40)]), K, int(10 * g))
        for a, b in ((-34, 0), (-54, 4), (-12, -4)):
            p.p(q([(a, b + 8), (a - 1, b - 16), (a + 10, b - 18), (a + 13, b + 8)]), K); p.e(*(q([(a - 1, b - 27)])[0] + q([(a + 12, b - 16)])[0]), K); p.p(q([(a - 4, b - 20), (a + 15, b - 21), (a + 15, b - 19), (a - 4, b - 18)]), HL)
        for j in range(3): p.r(gx - (80 + 9 * j) * g, gy + 2 * g, gx - (75 + 9 * j) * g, gy + 10 * g, HL)
    s.background(p, 9)
    for i, (gx, gy, g) in enumerate(guns):
        W = int(56 * g) // 8 * 8; H = int(34 * g) // 2 * 2; fr = []
        for k in range(2):
            f = spic(W, H); z = (1, .6)[k]
            f.p([(0, H * .75), (W * .5 * z, H * .1), (W * .62 * z, H * .35), (W * z, H * .2), (W * .75 * z, H * .5), (W * .95 * z, H * .8), (W * .45 * z, H * .8)], (ORG, RED)[k]); f.e(2, H * .35, W * .55 * z, H * .85, (WHT, ORG)[k]); fr.append(f)
        s.sprite('mz%d' % i, fr, False)
    hb = []
    for k in range(3):
        f = spic(32, 16); r = (6, 14, 10)[k]; f.p([(16 - r, 16), (16 - r * .6, 16 - r * .7), (16, 16 - r), (16 + r * .7, 16 - r * .6), (16 + r, 16)], (WHT, ORG, DRD)[k]); hb.append(f)
    s.sprite('hb', hb, False)
    s.sprite('tank', [tank(1.25, (0, 0, 0), (73, 73, 42), (0, 0, 0), k) for k in (0, 1)], False)
    s.sprite('inf', walkers(4, (0, 0, 0), (73, 73, 42), 80, 38, False, True), False)
    T = ('EL ALAMEIN, 1942. OKTÓBER 23.', 'EL ALAMEIN, 23 OCTOBER 1942')
    s.text(0, T, ['21 ÓRA 40. A SIVATAGI ÉJSZAKÁBAN', 'EGYSZERRE SZÓLAL MEG AZ ÖSSZES ÁGYÚ.'], ['9.40 P.M. IN THE DESERT NIGHT', 'ALL THE GUNS OPEN FIRE AT ONCE.'])
    t = 1.6; n = 0; pos = [((gx + 62 * g) / 4 - 1, (gy - 40 * g - 14 * g) / 2) for gx, gy, g in guns]
    while t < 13.2:
        i = (0, 2, 1)[n % 3]
        s.act(t, 12 + i, 'mz%d' % i, pos[i][0], pos[i][1], 0, 0, 9, 1); s.snd(t, FXN['GUN'] if n % 2 else FXN['BOMB'])
        if n % 2 == 0: s.flash(t, 9, 2, 0, (200, 110, 70), .12)
        s.act(t + .3, 0 + n % 4, 'hb', rr.randrange(4, 150), 77, 0, 0, 7, 1)
        if n % 2: s.act(t + .4, 4 + n % 3, 'hb', rr.randrange(4, 150), 78, 0, 0, 6, 1)
        t += (.54, .38, .62)[n % 3]; n += 1
    s.text(4.8, T, ['MONTGOMERY 8. HADSEREGE TÁMAD.', 'ROMMELNEK ÜZEMANYAG KELL ÉS LŐSZER.'], ["MONTGOMERY'S 8TH ARMY ATTACKS.", 'ROMMEL NEEDS FUEL AND AMMUNITION.'])
    s.act(4.9, 8, 'tank', -40, 80, 15, 0, 8); s.act(6.8, 9, 'tank', -40, 84, 15, 0, 8); s.act(8.4, 10, 'inf', -22, 92, 9, 0, 5); s.act(9.8, 11, 'inf', -22, 88, 9, 0, 5)
    s.text(9.8, T, ['AMIT MI ELSÜLLYESZTÜNK, AZ SOHA', 'NEM ÉR EL A FRONTIG.'], ['WHAT WE SINK', 'NEVER REACHES THE FRONT.'])
    s.end(14.4); return s

# ============================================================ 7. The fall of Tunis, May 1943
def scene_tunis():
    s = Scene(9, [(36, 36, 42), (109, 109, 85), WHT], 1); p = Pic(); rr = _r.Random(17)
    p.grad(0, 120, (60, 130, 225), (130, 185, 235), (225, 220, 200))
    for x, y, w_ in ((420, 24, 170), (30, 50, 120)): cloud(p, x, y, w_, (205, 215, 230), (255, 255, 255), rr)
    p.p([(0, 122), (0, 108), (90, 92), (150, 74), (200, 96), (270, 84), (330, 104), (420, 112), (420, 122)], (130, 130, 160)); p.p([(150, 74), (200, 96), (180, 108), (140, 100)], (100, 100, 140))   # Bou Kornine
    p.grad(118, 150, (60, 150, 200), (30, 110, 180))
    for y in range(122, 150, 4):
        for j in range(4): x = rr.randrange(300) // 4 * 4; p.r(x, y, x + 16, y + 2, GA if j & 1 else GB)
    W_, SH, DK = (245, 240, 225), (180, 175, 180), (70, 70, 90)
    x = 250
    while x < 640:                                                                          # the white town
        bw = rr.choice((32, 40, 52)); h = rr.choice((26, 34, 44, 52)); p.r(x, 156 - h, x + bw, 164, W_); p.r(x + bw - 8, 156 - h, x + bw, 164, SH); p.r(x, 156 - h, x + bw, 158 - h, (255, 255, 255))
        for wx in range(x + 6, x + bw - 14, 12):
            for wy in range(164 - h, 150, 12): p.r(wx // 4 * 4, wy // 2 * 2, wx // 4 * 4 + 4, wy // 2 * 2 + 6, rr.choice((DK, (40, 90, 160))))
        x += bw + rr.choice((-4, 0, 4))
    for mx, h in ((340, 96), (520, 106)):                                                  # minarets
        p.r(mx, 160 - h, mx + 22, 160, (235, 215, 170)); p.r(mx + 16, 160 - h, mx + 22, 160, (180, 150, 120)); p.r(mx - 4, 160 - h, mx + 26, 163 - h, W_); p.r(mx + 6, 146 - h, mx + 16, 160 - h, W_); p.p([(mx + 4, 146 - h), (mx + 11, 136 - h), (mx + 18, 146 - h)], (60, 130, 90))
        for wy in (170 - h, 184 - h): p.r(mx + 8, wy, mx + 12, wy + 8, DK)
    p.e(410, 92, 462, 130, (230, 230, 225)); p.r(410, 112, 462, 160, W_); p.r(434, 84, 438, 94, (200, 160, 60))
    p.grad(150, 304, (215, 180, 125), (200, 160, 105), (160, 122, 80))
    p.p([(0, 304), (0, 226), (640, 206), (640, 256), (0, 290)], (180, 145, 100))                            # the road
    for y in range(160, 304, 6):
        for j in range(6): x = rr.randrange(640); w_ = rr.randrange(16, 60); p.e(x, y, x + w_, y + 3, rr.choice(((235, 200, 145), (150, 116, 76))))
    for px_, py, h in ((36, 214, 104), (92, 196, 74), (606, 214, 96)):                                    # palms
        p.p([(px_ - 4, py), (px_ + 2, py - h), (px_ + 7, py - h), (px_ + 5, py)], (110, 80, 56))
        for a in range(0, 360, 36):
            ca, sa = _m.cos(_m.radians(a)), _m.sin(_m.radians(a)); p.p([(px_ + 4, py - h - 3), (px_ + 4 + ca * 22, py - h - 8 + sa * 7), (px_ + 4 + ca * 42, py - h + 8 + sa * 9), (px_ + 4 + ca * 20, py - h - 2 + sa * 7)], (40, 110, 60) if a % 72 else (30, 80, 50))
    s.background(p, 8, (250, 255, 240), (60, 150, 205))
    s.sprite('tank', [tank(1.1, (109, 109, 85), WHT, (36, 36, 42), k) for k in (0, 1)], False)
    s.sprite('pow', walkers(5, (109, 109, 85), (36, 36, 42), 104, 40, False)); s.sprite('powf', walkers(4, (109, 109, 85), (36, 36, 42), 88, 40, True, seed=5))
    s.sprite('tommy', walkers(1, (109, 109, 85), WHT, 24, 40, False, True), True)
    s.sprite('smoke', smoke_frames(56, 88, (36, 36, 42), (109, 109, 85)), False); s.sprite('fire', fire_frames(32, 24), False)
    s.sprite('boat', [ship_spr('mer', 56, (36, 36, 42), (109, 109, 85), foam=WHT)])
    fl = []
    for k in range(2):
        q = spic(40, 34); q.r(0, 0, 4, 34, (36, 36, 42)); q.p([(4, 2), (20, 2 + 2 * k), (38, 2), (38, 16), (20, 16 + 2 * k), (4, 16)], (36, 36, 170))
        q.l([(4, 3), (38, 15)], WHT, 4); q.l([(4, 15), (38, 3)], WHT, 4); q.r(4, 7, 38, 11, RED); q.r(18, 2, 24, 17, RED); fl.append(q)
    s.sprite('flag', fl, False); s.sprite('hur', [bomber(0, .42, ((36, 36, 42), WHT, (36, 36, 42)))])
    T = ('TUNISZ, 1943. MÁJUS', 'TUNIS, MAY 1943')
    s.text(0, T, ['MÁJUS 7-ÉN ELESIK TUNISZ. AFRIKÁBAN', 'VÉGE FELÉ JÁR A HÁBORÚ.'], ['TUNIS FALLS ON 7 MAY. THE WAR', 'IN AFRICA IS NEARING ITS END.'])
    s.swap(0, 8, 14, 5, 3)
    s.act(.04, 0, 'smoke', 68, 20, 0, 0, 4); s.act(.04, 1, 'fire', 70, 57, 0, 0, 8); s.act(.04, 2, 'flag', 114, 36, 0, 0, 5)
    s.act(.1, 6, 'tank', -36, 88, 15, -.35, 8); s.act(2.6, 7, 'tank', -36, 92, 15, -.35, 8); s.snd(.4, FXN['FAR']); s.snd(3.4, FXN['FAR'])
    s.text(4.8, T, ['A TENGELY CSAPATAI A TENGERHEZ', 'SZORULVA TESZIK LE A FEGYVERT.'], ['WITH THEIR BACKS TO THE SEA, THE AXIS', 'TROOPS LAY DOWN THEIR ARMS.'])
    s.act(5.0, 9, 'powf', -26, 104, 8.5, -.2, 5); s.act(5.0, 10, 'pow', -56, 106, 8.5, -.2, 5); s.act(5.0, 11, 'pow', -86, 107, 8.5, -.2, 4); s.act(5.4, 12, 'tommy', -10, 116, 8.5, -.2, 5)
    for i, (x, y) in enumerate(((-14, 12), (-28, 20), (-44, 10))): s.act(6.2, 3 + i, 'hur', x, y, 30)
    s.snd(6.2, FXN['PLANE'])
    s.text(9.8, T, ['AKI TUD, HAJÓN MENEKÜL SZICÍLIÁBA.', 'ŐKET KELL MEGÁLLÍTANI.'], ['WHOEVER CAN FLEES BY SHIP TO SICILY.', 'THEY MUST BE STOPPED.'])
    s.act(9.4, 14, 'boat', 44, 52, -4.5); s.act(9.4, 15, 'boat', 22, 56, -4.5); s.snd(10.2, FXN['BELL'])
    s.end(14.4); return s

# ============================================================ 8. Homecoming: the picture of finale.py comes alive
def scene_home():
    s = Scene(9, [(0, 0, 0), (146, 146, 170), WHT], 0xFF)
    src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'finale.py'), encoding='utf-8').read()
    a, b, c = src.index('burst(120'), src.index('# Valletta'), src.index('# the submarine, moored'); e_ = src.index('# White Ensign')
    g = {}; exec(src[:a] + src[b:c], g)
    p = Pic(); p.im = g['im'].convert('RGB'); p.d = _Dr.Draw(p.im); rr = _r.Random(6)
    for y in range(228, 304, 4):
        for j in range(4): x = rr.randrange(640) // 4 * 4; p.r(x, y, x + 12 + rr.randrange(4) * 4, y + 2, GA if rr.random() < .5 else GB)
    s.background(p, 6, (255, 170, 60), (20, 60, 150))
    g2 = {'__file__': __file__} if '__file__' in globals() else {}
    k2 = src[:src.index('# sky: evening')] + src[c:e_]                                           # the boat alone, in its own colours
    k2 = k2.replace("_idx['sky0'])\nim.putpalette", "255)\nim.putpalette", 1); exec(k2, g2)
    m = g2['im'].convert('RGB'); ix = g2['im'].load(); mp = m.load()
    CM = {'hull': (0, 0, 0), 'hullh': (146, 146, 170), 'black': (0, 0, 0), 'white': WHT, 'navy': (0, 0, 0), 'skin': (255, 146, 170), 'red': RED, 'gold': ORG}
    nm = g2['_names']
    for y in range(304):
        for x in range(640): i = ix[x, y]; mp[x, y] = KEY if i == 255 else CM.get(nm[i], (0, 0, 0))
    m = m.crop((56, 98, 612, 272)).resize((344, 120), _Im.NEAREST); q = spic(344, 126); q.im.paste(m, (0, 0)); q.d = _Dr.Draw(q.im)
    for x in range(8, 336, 12): q.r(x, 118 + (x // 12 & 1) * 2, x + 8, 120 + (x // 12 & 1) * 2, WHT)
    q.r(312, 114, 340, 118, WHT)
    s.sprite('sub', [q])
    def bur(c, seed):
        out = []
        for k, r in enumerate((.25, .6, .9, 1.0)):
            f = spic(120, 60)
            for j in range(12):
                a = 6.283 * j / 12
                for t in ((1,), (1, .6), (1, .7, .45), (1, .75))[k]:
                    x = 60 + 56 * r * t * _m.cos(a); y = 28 + 26 * r * t * _m.sin(a) + (k == 3) * 3; f.r(int(x) // 4 * 4, int(y) // 2 * 2, int(x) // 4 * 4 + (8 if k in (1, 2) else 4), int(y) // 2 * 2 + (4 if k in (1, 2) else 2), c if t == 1 or k < 2 else WHT)
            if k == 0: f.r(56, 26, 64, 32, WHT)
            out.append(f)
        return out
    s.sprite('b1', bur(ORG, 1), False); s.sprite('b2', bur(RED, 2), False); s.sprite('b3', bur(WHT, 3), False)
    f = spic(4, 12); f.r(0, 0, 4, 6, WHT); f.r(0, 6, 4, 12, ORG); s.sprite('rk', [f], True)
    wv = []
    for k in range(2):
        q = spic(56, 24)
        for j, x in enumerate((0, 20, 40)):
            u = (j + k) & 1; q.r(x + 4, 10, x + 12, 24, (RED, (0, 0, 0), WHT)[j]); q.r(x + 4, 4, x + 8, 10, (255, 146, 170)); q.r(x + 12, 0 if u else 8, x + 16, 12, (255, 146, 170))
            if u and j != 1: q.r(x + 8, 0, x + 16, 2, WHT)
        wv.append(q)
    s.sprite('wave', wv, False)
    T = ('MÁLTA, 1944', 'MALTA, 1944')
    s.text(0, T, ['A HMS UNDERTOW UTOLJÁRA FUT BE', 'A GRAND HARBOURBA.'], ['HMS UNDERTOW ENTERS GRAND HARBOUR', 'FOR THE LAST TIME.'])
    s.swap(0, 7, 14, 5, 3)
    for i, x in enumerate((6, 38, 72, 106, 138)): s.act(.05 + i * .06, i, 'wave', x, 93, 0, 0, 3 + i % 3)
    s.act(.1, 10, 'sub', -88, 88, 17); s.move(7.4, 10, 9, 0); s.move(8.6, 10, 4, 0); s.move(9.6, 10, 0, 0)
    s.snd(.6, FXN['BELL']); s.snd(1.4, FXN['BELL'])
    for i, (t, x, y, n) in enumerate(((1.6, 30, 6, 1), (2.8, 104, 2, 2), (4.0, 64, 10, 3), (5.2, 14, 3, 2), (6.0, 118, 8, 1), (7.2, 50, 3, 3), (8.2, 88, 8, 2), (9.0, 20, 6, 1), (9.8, 120, 3, 3), (10.4, 66, 4, 1), (11.0, 96, 10, 2), (11.6, 26, 8, 3), (12.2, 110, 4, 1), (12.8, 56, 5, 2), (13.4, 14, 3, 1))):
        z = 5 + i % 4; s.act(t - .55, z, 'rk', x + 15, 66, 0, -(66 - y - 14) / .5); s.kill(t - .04, z); s.act(t, z, 'b%d' % n, x, y, 0, 2.5, 5, 1); s.snd(t, FXN['FAR'] if i % 2 else FXN['BOMB'])
    s.text(4.8, T, ['A 10. FLOTTILLA TÖBB MINT 400 EZER', 'TONNA HAJÓTERET KÜLDÖTT A MÉLYBE.'], ['THE 10TH FLOTILLA HAS SENT OVER 400,000', 'TONS OF SHIPPING TO THE BOTTOM.'])
    s.text(10.0, T, ['A BÁSTYÁKON AZ EGÉSZ VÁROS ÜNNEPEL.', 'ISTEN HOZTA ITTHON, KAPITÁNY!'], ['THE WHOLE CITY CHEERS FROM THE BASTIONS.', 'WELCOME HOME, CAPTAIN!'])
    s.end(15.4); return s

# ============================================================ the intro (Balázs 2026-12-29), melyseg/atvezetok/intro.md
def blend(p, pts, c, a, blur=0):
    """a soft, half transparent polygon"""
    from PIL import ImageFilter as _If
    m = _Im.new('L', p.im.size, 0); _Dr.Draw(m).polygon(pts, fill=int(255 * a))
    if blur: m = m.filter(_If.GaussianBlur(blur))
    p.im.paste(_Im.new('RGB', p.im.size, c), (0, 0), m); p.d = _Dr.Draw(p.im)
# ---- the intro (Balázs 2026-12-29 20:10: under water, only the sea and the light from above; silence; a sonar, louder and
# louder; the submarine comes out of the dark at 45 degrees and fires a torpedo).  The boat is a small 3D model (metres;
# x from the bow, y up, z to port), drawn in true perspective at every distance; the water between hides it.
def boat3d():
    """-> faces [(points, colour kind)] and lines [(a, b, width, kind)]"""
    F, L = [], []; N = 58.0
    def f(x): return (max(.004, min(1, x / 19)) ** .5) * (max(0, min(1, (N - x) / 24)) ** .75)
    def ring(x):                                             # the round pressure hull with the flat casing on it
        r = 2.5 * f(x); o = []; up = 1.7 * max(0, 1 - x / 15) ** 1.4; d = 2.9 + .5 * max(0, 1 - x / 16) - .5 * max(0, 1 - x / 2) if x < 48 else 3.1 - (x - 48) * .17; w_ = 1.25 * min(1, .06 + x / 13) * (1 if x < 40 else max(.15, (N - x) / 18))
        for a in range(-200, 21, 20): o.append((_m.cos(_m.radians(a)) * r, _m.sin(_m.radians(a)) * r + up))      # port side up, round below, starboard side up
        return [(x + .42 * max(0, 2.6 - y) ** 1.25 * max(0, 1 - x / 11), y, z) for z, y in [(-w_, d)] + o + [(w_, d)]]      # the stem runs back below
    xs = [.0, .5, 1.2, 2.2, 3.5, 5, 7, 9, 12, 15, 18, 21, 24, 27, 30, 33, 36, 39, 42, 45, 48, 51, 54, 56, 57.5]
    R = [ring(x) for x in xs]
    for a, b in zip(R, R[1:]):
        for k in range(len(a) - 1): F.append(([a[k], a[k + 1], b[k + 1], b[k]], 0))
        F.append(([a[-1], a[0], b[0], b[-1]], 1))             # the deck
    F.append((R[0], 0))
    def prism(pts, y0, y1, s=1.0, kind=3):                             # upright box with any outline
        cx = sum(p[0] for p in pts) / len(pts); top = [(cx + (x - cx) * s, y1, z * s) for x, z in pts]; low = [(x, y0, z) for x, z in pts]
        for k in range(len(pts)): m = (k + 1) % len(pts); F.append(([low[k], low[m], top[m], top[k]], kind))
        F.append((top, 1))
    prism([(21.5, 0), (21.9, .7), (22.8, 1.15), (24.2, 1.35), (28, 1.3), (30.4, .8), (31.5, 0), (30.4, -.8), (28, -1.3), (24.2, -1.35), (22.8, -1.15), (21.9, -.7)], 3, 6.9, .9)
    prism([(25.5, .45), (28.5, .45), (28.5, -.45), (25.5, -.45)], 6.9, 8.4, .9)
    L.append(((22.3, 7.0, .8), (30, 7.0, 1.0), .16, 4)); L.append(((25.7, 8.5, .4), (28.3, 8.5, .4), .16, 4))      # the light on the upper edges
    for x, h in ((26, 11.2), (27.6, 9.9)): L.append(((x, 8.6, 0), (x, h, 0), .28, 2))
    prism([(16.3, .5), (17.7, .5), (17.7, -.5), (16.3, -.5)], 3.1, 4.1, .8, 0); L.append(((17, 4.2, 0), (13, 4.6, 0), .24, 0))      # the gun
    for y in (.95, .1): F.append(([(4.6 + .3 * _m.cos(k), y + .3 * _m.sin(k), 1.52) for k in (0, .8, 1.6, 2.4, 3.1, 3.9, 4.7, 5.5)], 2))              # two of the bow tubes
    for sd in (1, -1):
        F.append(([(6.2, 1.5, sd * 1.7), (8.4, 1.5, sd * 1.8), (8.2, 1.6, sd * 4.0), (6.6, 1.6, sd * 4.0)], 1))                    # bow planes
        F.append(([(51, 0, sd * .8), (54, 0, sd * .5), (54, 0, sd * 2.8), (52, 0, sd * 2.8)], 1))
    return F, L
def view3d(px, pz, cy=6.5, f=680, ang=33):
    """model -> screen (640 x 304) for a boat whose middle is at px, pz metres; it stands right of the middle, so 33 degrees to the
    picture's axis is 45 degrees to the line of sight"""
    c, s_ = _m.cos(_m.radians(ang)), _m.sin(_m.radians(ang))
    def q(p):                                                # its bow points to us and to the left
        u, y, v = p[0] - 29, p[1], p[2]; X = px + u * s_ + v * c; Z = pz + u * c - v * s_
        return 320 + f * X / Z, 96 - f * (y - cy) / Z, Z
    return q
def draw3d(q, F, L, clear, S=1):
    """the boat as (picture 640 x 304, KEY where nothing or lost in the dark)"""
    RAMP = [(0, 0, 0), (0, 0, 0), (0, 36, 85), (36, 73, 170), (73, 146, 170), (146, 182, 255), (146, 182, 255)]; W = (0, 36, 85)
    def shade(v, z):
        v = max(0, min(5.99, v)); i = int(v); t = v - i; c = [RAMP[i][k] + (RAMP[i + 1][k] - RAMP[i][k]) * t for k in range(3)]; g = max(0, min(1, clear))
        return tuple(int(W[k] + (c[k] - W[k]) * g) for k in range(3))
    im = Pic(640, 304, KEY); T = []
    for pts, kind in F:
        a, b, c = pts[0], pts[1], pts[2]; P = [q(p) for p in pts]
        n = [(b[1] - a[1]) * (c[2] - a[2]) - (b[2] - a[2]) * (c[1] - a[1]), (b[2] - a[2]) * (c[0] - a[0]) - (b[0] - a[0]) * (c[2] - a[2]), (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])]
        l = _m.sqrt(sum(k * k for k in n)) or 1; n = [k / l for k in n]
        area = sum(P[k][0] * P[(k + 1) % len(P)][1] - P[(k + 1) % len(P)][0] * P[k][1] for k in range(len(P)))
        m = [sum(p[k] for p in pts) / len(pts) for k in range(3)]; out = n[1] * (m[1] - .2) + n[2] * m[2]
        if out < 0: n = [-k for k in n]
        z = sum(p[2] for p in P) / len(P)
        # the light comes from above and behind: the side of the tower we see is in the shade, a dark shape before the bright water (20:51)
        v = 4.9 if kind == 1 else 1.95 - .55 * n[0] if kind == 3 else 2.15 + 2.5 * n[1] - .9 * n[0] + .45 * n[2]                    # lit from above, a little from the front
        T.append((z - 2 * (kind == 2), 0, [p[:2] for p in P], (0, 0, 0) if kind == 2 and clear > .5 else shade(v, z)))
    if S:
        for sd in (1, -1): L = L + [((5, 1.6, sd * 1.3), (14, 1.0, sd * 2.2), .12, 1), ((14, 1.0, sd * 2.2), (40, .9, sd * 2.3), .12, 1)]      # where the casing meets the hull
    for a, b, w_, kind in L:
        A, B = q(a), q(b); z = (A[2] + B[2]) / 2; T.append((z - 1, max(1, int(round(w_ * 680 / z))), [A[:2], B[:2]], shade((3.2, 1, 1.9, 0, 4)[kind], z)))
    for z, w_, P, c in sorted(T, key=lambda t: -t[0]):
        if w_: im.l(P, c, w_)
        else: im.p(P, c)
    px = im.im.load(); cov = clear / .22                     # far away the haze still covers it: a dark shape that thickens
    if cov < 1:
        for y in range(304):
            for x in range(640):
                if BAY[y // 2 & 3][x // 4 & 3] / 16 >= cov: px[x, y] = KEY
    # shades by whole lines (equal bytes pack well)
    for y in range(304):
        k = 9 if y >> 1 & 1 else -9
        for x in range(640):
            c = px[x, y]
            if c != KEY: px[x, y] = tuple(max(0, min(255, v + k)) for v in c)
    return im
def crop3d(im):
    """-> sprite on whole bytes and its place in the picture (pixels)"""
    px = im.im.load(); xs = [x for x in range(0, im.w, 2) for y in range(0, im.h, 2) if px[x, y] != KEY]; ys = [y for y in range(0, im.h, 2) for x in range(0, im.w, 4) if px[x, y] != KEY]
    x0, x1 = min(xs) // 8 * 8, max(xs) // 8 * 8 + 8; y0, y1 = min(ys) // 2 * 2, max(ys) // 2 * 2 + 2
    q = Pic(x1 - x0, y1 - y0, KEY); q.im.paste(im.im.crop((x0, y0, x1, y1)), (0, 0)); q.d = _Dr.Draw(q.im); return q, x0 // 4, y0 // 2
def scene_intro():
    s = Scene(20, [(0, 0, 0), (36, 73, 170), (73, 146, 170)], 3); p = Pic(); rr = _r.Random(77)
    p.grad(0, 132, (50, 150, 245), (6, 100, 225), (0, 70, 180), (0, 58, 150), (0, 36, 95)); p.grad(132, 304, (0, 36, 95), (0, 34, 90), (0, 22, 85), (0, 8, 85), (0, 0, 85), (0, 0, 85))
    # the light: a fan of soft rays from the sun above the surface, they spread and die away with the depth (no edges, no ends)
    px = p.im.load(); SX, SY = 430, -170
    for y in range(0, 230, 2):
        for x in range(0, 640, 4):
            an = _m.atan2(x + 2 - SX, y - SY)
            v = .5 + .30 * _m.sin(an * 17 + 1.1) + .24 * _m.sin(an * 29 + 4.0) + .16 * _m.sin(an * 47 + .6)
            k = max(0, min(1, v)) ** 2.2 * _m.exp(-(y / 105) ** 1.6) * _m.exp(-(an / .95) ** 2) * 1.15 + .35 * _m.exp(-(y / 26) ** 2 - ((x - SX) / 170) ** 2)
            c = px[x, y]; c = tuple(int(c[j] + ((84, 182, 255)[j] - c[j]) * min(.95, k * .8)) for j in range(3))
            for i in range(4): px[x + i, y] = px[x + i, y + 1] = c
    for y in range(0, 20, 2):                                                                              # the surface from below
        for j in range(12 - y // 2): x = rr.randrange(640) // 4 * 4; p.r(x, y, x + 16 + rr.randrange(10) * 4, y + 2, GA if (j + y // 2) & 1 else GB)
    s.background(p, 9, (219, 255, 255), (73, 182, 255))
    s.text(0, ('', ''), [], [])                               # no words, only a quiet note from second 4 on (2026-12-30: "legyen egy diszkrét üzenet")
    s.text(4.0, ('', ''), ('', '', 'SPACE: ÁTUGRÁS'), ('', '', 'SPACE: SKIP'))
    # it comes on steadily, takes the way off little by little (from TB on) and stands still at T1; only then does it fire (20:40)
    F, L = boat3d(); T0, TB, T1, Z0, Z1 = 2.4, 5.6, 9.0, 250.0, 76.0
    speed = lambda t: 1 if t < TB else .5 + .5 * _m.cos(_m.pi * min(1, (t - TB) / (T1 - TB)))
    def gone(t):                                              # way made: 0..1
        u = min(1, max(0, (t - TB) / (T1 - TB))); return (min(t, TB) - T0 + (T1 - TB) * (u / 2 + _m.sin(_m.pi * u) / 2 / _m.pi)) / (TB - T0 + (T1 - TB) / 2)
    pos = lambda z: 9 + (z - Z1) * .16; DT = .16; N = round((T1 - T0) / DT); fr = []
    for i in range(N + 1):
        g_ = gone(T0 + DT * i) if i < N else 1; z = Z0 + (Z1 - Z0) * g_; fr.append(crop3d(draw3d(view3d(pos(z), z), F, L, min(1, 1.45 * g_ + .02))))
    for i in range(0, N + 1, 4):                              # four pictures in one actor, all with the same corner
        G4 = fr[i:i + 4]; x = min(o[1] for o in G4); y = min(o[2] for o in G4); w_ = max(o[1] * 4 + o[0].w for o in G4) - x * 4; h = max(o[2] * 2 + o[0].h for o in G4) - y * 2; L4 = []
        for im, x1, y1 in G4: o = spic(w_, h); o.im.paste(im.im, ((x1 - x) * 4, (y1 - y) * 2)); L4.append(o)
        s.sprite('b%d' % i, L4, False); s.act(T0 + DT * i, 0, 'b%d' % i, x, y, 0, 0, 1 / DT, 2)
    o = spic(4, 2); o.r(0, 0, 4, 2, (73, 146, 170)); s.sprite('mote', [o])
    for i, (x, y, v) in enumerate(((150, 52, -3), (40, 70, -4), (96, 104, -3), (20, 118, -5))): s.act(0, 12 + i, 'mote', x, y, v, .8)
    # the shot: out of the tube towards us and to the left, faster and faster
    q = view3d(pos(Z1), Z1); G, K = (146, 182, 85), (0, 0, 0)
    def torp(d, y=.9, v=1.7):                              # its nose d metres before the tube (6 m behind the stem)
        im = Pic(1120, 304, KEY)                                  # (480 more on the left)
        def seg(a, b, r0, r1, c, dy=0):
            A, B = q((a, y + dy, v)), q((b, y + dy, v)); ra, rb = r0 * 680 / A[2], r1 * 680 / B[2]; im.p([(A[0] + 480, A[1] - ra), (B[0] + 480, B[1] - rb), (B[0] + 480, B[1] + rb), (A[0] + 480, A[1] + ra)], c)
        a = 3.6 - d; e = min(a + 7, 3.8)
        if e > a:
            seg(a, min(e, a + .5), .16, .4, WHT)
            if e > a + .5: seg(a + .5, e, .4, .4 if e < a + 6 else .22, G); seg(a + .5, e, .16, .16, WHT, .24); seg(a + .5, e, .14, .12, (0, 36, 85), -.28)
            if e > a + 6.6: seg(a + 6.5, a + 7, .6, .6, (0, 36, 85))
        o, x, y = crop3d(im); return o, x - 120, y
    def bubbles(seed, w_, h, n, sz):
        o = spic(w_, h); r2 = _r.Random(seed)
        for j in range(n):
            a, b = r2.gauss(.5, .2), r2.gauss(.5, .2); x, y = int(max(0, min(.92, a)) * w_) // 4 * 4, int(max(0, min(.9, b)) * h) // 2 * 2; z = r2.choice(sz); o.r(x, y, x + max(4, z), y + max(2, z // 2), (WHT, (73, 146, 170), WHT)[j % 3])
        return o
    FIRE = 9.6; HUM = 1500; tx, ty = q((3.8, .9, 1.7))[:2]; tx, ty = tx / 4, ty / 2
    s.sprite('bur', [bubbles(1, 24, 20, 12, (4, 8)), bubbles(2, 40, 32, 24, (4, 8)), bubbles(3, 56, 44, 24, (4, 8)), bubbles(4, 64, 52, 14, (4, 4))], False)
    s.sprite('trl', [bubbles(6 + k, 56, 12, 16, (4, 4, 8)) for k in (0, 1)], False)
    for i, v in enumerate((6, 13, 22, 32, 42)): d = ping(v, i == 4); s.at((1.2, 2.8, 4.4, 6.0, 7.8)[i], 9, 0, 0, len(d), *d)    # louder and louder, but it never shouts
    # the motors, louder as the boat comes nearer (20:19), then dying down while it stops (20:40): the water swishing round the
    # screws (noise clock above 1.5 kHz: slower noise crackles, 20:30) in soft swells, and a low steady hum on tone voice 1
    f_ = lambda t: (.12 + .88 * gone(t)) ** 1.6 * speed(t) ** 1.2
    t = 2.7
    while t < T1 - .3:
        k = 1 + .8 * (1 - speed(t)) ; v = 34 * f_(t + .25); d = []      # the screws turn slower and slower
        for n, a in ((5, .45), (4, .72), (6, 1), (5, .8), (5, .6)): d += [round(n * k), 74, 0, round(v * a), 0, 0]
        s.at(t, 9, 2, 0, len(d) + 1, *d, 0); t += .04 * round(sum(d[::6]) / 2)
    for i in range(2):
        d = []
        for u in range(10): d += [17, HUM & 255, HUM >> 8, round(1 + 26 * f_(2.7 + .34 * (10 * i + u + .5))), 0, 0]
        s.at(2.7 + 3.4 * i, 9, 1, 0, 61, *d, 0)
    # the shot: a deep thump (the water ram), and the compressed air: a quick burst that rushes out, sinks and dies away
    # with the torpedo.  No tone in it (20:30: "valami hulye modulalt szinusz")
    for v, d in ((1, [12, 12, 3, 62, 4, 120, 4, 200, 0]),
                 (2, [1, 50, 0, 30, 0, 0, 2, 40, 0, 56, 0, 0, 10, 42, 0, 60, 2, 1, 18, 54, 0, 40, 1, 1, 16, 72, 0, 26, 0, 0, 18, 76, 0, 23, 0, 0, 18, 80, 0, 20, 0, 0, 17, 84, 0, 17, 0, 0, 0])): s.at(FIRE, 9, v, 0, len(d), *d)
    d = []                                                    # the picture stands for 2.5 s more, the torpedo goes on into the distance (21:32)
    for n, k, v in ((18, 88, 15), (18, 91, 13), (18, 94, 11), (18, 97, 9), (18, 100, 7), (18, 103, 5), (16, 106, 4), (14, 108, 3), (14, 110, 2), (14, 110, 1)): d += [n, k, 0, v, 0, 0]
    s.at(FIRE + 2.0, 9, 2, 0, 61, *d, 0)
    dist = lambda t: 2.0 * t + 9.0 * t * t                    # metres after t seconds
    ts = [.12, .32, .52, .72, .92, 1.12, 1.32, 1.52, 1.72, 1.92, 2.12]
    for i, t in enumerate(ts):
        im, x, y = torp(dist(t))
        if x * 4 + im.w <= 8 or x < -110: break
        s.sprite('t%d' % i, [im], i < 3); _, x1, y1 = torp(dist(t + .2)); dt = .2
        s.act(FIRE + t, 2, 't%d' % i, x, y, (x1 - x) / dt, min(y1 - y, 152 - y - im.h // 2) / dt); tend = FIRE + t + dt
    s.kill(tend, 2)
    s.act(FIRE, 5, 'bur', round(tx - 6), round(ty - 5), -3, -3, 5, 1)
    for i, t in enumerate((.72, .92, 1.12, 1.32)):
        P = q((min(3.4, 3.8 - dist(t) + 8.5), .9, 1.7)); s.act(FIRE + t, 6 + i, 'trl', round(P[0] / 4 - 4), round(P[1] / 2 - 3), -2, -5, 7); s.kill(FIRE + t + .9, 6 + i)
    s.end(tend + 2.6); return s

SCENES = [scene_taranto(), scene_tarigo(), scene_forcek(), scene_siege(), scene_convoys(), scene_alamein(), scene_tunis(), scene_home(), scene_intro()]
