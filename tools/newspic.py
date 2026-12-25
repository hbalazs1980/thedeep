# exec'd from gen.py: the five pictures of the newspaper (src/news.asm, BUILD 299), 160 x 72,
# four tones of the page: drawn in greys at 640 x 288, reduced, then grained like an old news photo.
from PIL import Image as _NI, ImageDraw as _ND, ImageFilter as _NF
import random as _nr

def _np_sky(top, bot, hz):
    im = _NI.new('L', (640, 288), 0); d = _ND.Draw(im)
    for y in range(hz):
        d.line([(0, y), (640, y)], fill=int(top + (bot - top) * y / hz))
    return im, d
def _np_sea(d, hz, near, far, seed):
    R = _nr.Random(seed)
    for y in range(hz, 288):
        t = (y - hz) / (288 - hz); d.line([(0, y), (640, y)], fill=int(far + (near - far) * t))
    for _ in range(170):
        y = R.randrange(hz + 4, 286); w = int(12 + 60 * (y - hz) / (288 - hz)); x = R.randrange(-20, 640)
        d.rectangle([x, y, x + w, y + 3], fill=R.choice((40, 60, 200, 225)))
def _np_smoke(im, pts, seed, dark=25, lite=130):
    R = _nr.Random(seed); m = _NI.new('L', im.size, 0); md = _ND.Draw(m); s = _NI.new('L', im.size, dark); sd = _ND.Draw(s)
    for x, y, r in pts:
        for _ in range(9):
            a, b, q = x + R.uniform(-r, r) * .7, y + R.uniform(-r, r) * .6, r * R.uniform(.5, .85)
            md.ellipse([a - q, b - q, a + q, b + q], fill=255)
            sd.ellipse([a - q * .8, b - q * .9, a + q * .5, b + q * .3], fill=int(R.uniform(dark, lite)))
    im.paste(s.filter(_NF.GaussianBlur(5)), (0, 0), m.filter(_NF.GaussianBlur(3)))
def _np_sub(d, x, y, s=1.0, k=0, jolly=False):
    P = lambda *q: [(x + a * s, y + b * s) for a, b in q]
    d.polygon(P((-230, -4), (-215, -20), (-60, -26), (150, -26), (215, -34), (240, -30), (222, 6), (-215, 6)), fill=k)
    d.polygon(P((-42, -26), (-34, -78), (34, -78), (46, -26)), fill=k)
    d.rectangle([x - 22 * s, y - 92 * s, x + 14 * s, y - 76 * s], fill=k)
    d.line(P((-6, -90), (-6, -150)), fill=k, width=int(6 * s)); d.line(P((8, -90), (8, -132)), fill=k, width=int(5 * s))
    d.rectangle([x + 84 * s, y - 40 * s, x + 104 * s, y - 24 * s], fill=k); d.line(P((94, -38), (150, -46)), fill=k, width=int(6 * s))
    d.line(P((-34, -78), (-205, -22)), fill=k, width=2); d.line(P((34, -78), (225, -32)), fill=k, width=2)
    for i in range(-190, 210, 26):
        if not -50 < i < 50: d.line(P((i, -26), (i, -36)), fill=k, width=2)
    if jolly:
        d.rectangle([x - 58 * s, y - 148 * s, x - 6 * s, y - 116 * s], fill=0); d.ellipse([x - 40 * s, y - 143 * s, x - 24 * s, y - 129 * s], fill=255)
        d.line(P((-46, -121), (-18, -131)), fill=255, width=3); d.line(P((-18, -121), (-46, -131)), fill=255, width=3)
    d.line(P((-250, 8), (250, 8)), fill=245, width=int(7 * s)); d.polygon(P((222, 8), (262, 10), (236, -10)), fill=245)
def _np_men(d, x, y, n, step, k=15, h=20, seed=1):
    R = _nr.Random(seed)
    for i in range(n):
        a = x + i * step + R.randrange(-2, 3); g = h + R.randrange(-3, 4)
        d.rectangle([a - 4, y - g, a + 4, y], fill=k); d.ellipse([a - 5, y - g - 10, a + 5, y - g], fill=k)
        if R.random() < .45: d.line([(a + 3, y - g + 3), (a + 11, y - g - 14)], fill=k, width=4)

def _np0():     # a merchant going down by the stern
    im, d = _np_sky(150, 235, 176); _np_smoke(im, [(330, 110, 34), (370, 80, 42), (425, 52, 50), (500, 34, 56), (590, 24, 62)], 4); d = _ND.Draw(im)
    lay = _NI.new('L', (640, 420), 0); m = _NI.new('L', (640, 420), 0)
    for q, dr in ((lay, _ND.Draw(lay)), (m, _ND.Draw(m))):
        F = (lambda v: v) if q is lay else (lambda v: 255)
        dr.polygon([(110, 190), (130, 252), (520, 252), (536, 200), (486, 206), (480, 214), (164, 214), (158, 192)], fill=F(22))
        dr.rectangle([164, 236, 512, 252], fill=F(75))
        dr.rectangle([290, 160, 372, 214], fill=F(228)); dr.rectangle([300, 142, 350, 162], fill=F(205)); dr.rectangle([316, 104, 344, 144], fill=F(40)); dr.rectangle([316, 112, 344, 120], fill=F(220))
        for a in range(298, 368, 14): dr.rectangle([a, 176, a + 6, 184], fill=F(30))
        for a in (212, 436): dr.rectangle([a, 100, a + 6, 214], fill=F(25)); dr.line([(a, 112), (a - 44, 206)], fill=F(25), width=4); dr.line([(a, 112), (a + 50, 206)], fill=F(25), width=4)
    lay = lay.rotate(-17, center=(320, 240), resample=_NI.BICUBIC); m = m.rotate(-17, center=(320, 240), resample=_NI.BICUBIC)
    im.paste(lay.crop((0, 50, 640, 338)), (0, 0), m.crop((0, 50, 640, 338)))
    sea = _NI.new('L', (640, 288)); _np_sea(_ND.Draw(sea), 0, 95, 165, 7); im.paste(sea.crop((0, 0, 640, 100)), (0, 188)); d = _ND.Draw(im)
    R = _nr.Random(9)
    for _ in range(60): a = R.randrange(120, 520); b = R.randrange(2, 13); d.ellipse([a - b * 2, 188 - b, a + b * 2, 190 + b // 2], fill=250)
    d.polygon([(70, 236), (82, 252), (138, 252), (152, 236)], fill=15); _np_men(d, 88, 238, 5, 12, h=9)
    return im
def _np1():     # the boat at sea, the crew on the tower
    im, d = _np_sky(120, 240, 180)
    for x, y, r in ((120, 60, 40), (170, 54, 52), (230, 66, 38), (470, 40, 36), (520, 46, 48)): d.ellipse([x - r * 1.6, y - r * .5, x + r * 1.6, y + r * .5], fill=235)
    _np_sea(d, 180, 80, 170, 3); _np_sub(d, 310, 216, 1.15); _np_men(d, 292, 118, 3, 16, h=8, seed=5)
    return im
def _np2():     # an explosion on the coast, seen from the sea
    im, d = _np_sky(35, 105, 190)
    d.polygon([(0, 150), (70, 120), (150, 134), (240, 86), (330, 112), (420, 74), (520, 118), (640, 96), (640, 200), (0, 200)], fill=55)
    d.polygon([(0, 176), (120, 166), (300, 172), (460, 160), (640, 170), (640, 206), (0, 206)], fill=85)
    for a in range(60, 260, 40): d.rectangle([a, 146, a + 8, 176], fill=150)
    d.rectangle([40, 138, 270, 148], fill=160)
    _np_smoke(im, [(400, 96, 40), (440, 60, 52), (500, 34, 56), (570, 18, 60)], 8, 90, 190); d = _ND.Draw(im); R = _nr.Random(2)
    import math
    for i in range(26):
        a = -math.pi * (i + .5) / 26; r = R.uniform(60, 135); d.polygon([(372, 172), (380 + r * math.cos(a), 170 + r * math.sin(a) * .95), (388, 172)], fill=255)
    d.ellipse([330, 122, 430, 182], fill=255)
    _np_sea(d, 200, 25, 70, 12)
    for y in range(204, 284, 7): w = R.randrange(20, 70); d.rectangle([380 - w, y, 380 + w, y + 3], fill=240)
    _np_sub(d, 170, 262, .55, 0)
    return im
def _np3():     # home in Grand Harbour, the quay full of people
    im, d = _np_sky(170, 245, 170); R = _nr.Random(6)
    x = 0
    while x < 640:
        w, h = R.choice((44, 56, 66)), R.choice((26, 40, 54)); d.rectangle([x, 112 - h, x + w, 130], fill=R.choice((150, 175, 200)))
        for a in range(x + 8, x + w - 6, 14):
            for b in range(120 - h, 108, 15): d.rectangle([a, b, a + 5, b + 7], fill=50)
        x += w
    d.ellipse([410, 24, 500, 104], fill=120); d.rectangle([410, 66, 500, 124], fill=140); d.rectangle([450, 6, 460, 28], fill=70)
    d.rectangle([0, 112, 640, 170], fill=120)
    for a in range(30, 640, 86): d.pieslice([a, 128, a + 44, 190], 180, 360, fill=45)
    _np_sea(d, 168, 110, 180, 5); _np_sub(d, 300, 214, 1.1, 0, True); _np_men(d, 110, 186, 6, 17, h=13, seed=3); _np_men(d, 400, 184, 5, 17, h=13, seed=4)
    d.rectangle([0, 262, 640, 288], fill=20); _np_men(d, 8, 266, 34, 19, h=22, seed=8)
    return im
def _np4():     # lost: an empty sea, a cap and a ring on the water
    im, d = _np_sky(70, 200, 130); d.ellipse([280, 84, 360, 164], fill=250)
    _np_sea(d, 130, 30, 120, 21); R = _nr.Random(4)
    for y in range(134, 284, 8): w = int(16 + (y - 130) * .5 + R.randrange(16)); d.rectangle([320 - w, y, 320 + w, y + 3], fill=235)
    d.ellipse([400, 200, 524, 252], fill=245); d.ellipse([432, 212, 492, 238], fill=35)
    for a, b in ((400, 218), (504, 218)): d.rectangle([a, b, a + 20, b + 14], fill=30)
    d.rectangle([452, 199, 472, 213], fill=30); d.rectangle([452, 238, 472, 252], fill=30)
    return im
_NT = ((255, 0), (0, 1), (92, 2), (176, 3))                             # the page's tones: paper, black, dark, light grey
def _np_px(im):                                                       # 4 tones, error diffusion (serpentine)
    im = im.resize((160, 72), _NI.LANCZOS).filter(_NF.UnsharpMask(1, 120, 0)); g = [[float(im.getpixel((x, y))) for x in range(160)] for y in range(72)]
    out = [[0] * 160 for _ in range(72)]
    for y in range(72):
        s = 1 if y % 2 == 0 else -1
        for x in (range(160) if s == 1 else range(159, -1, -1)):
            v = g[y][x]; t, c = min(_NT, key=lambda q: abs(q[0] - v)); out[y][x] = c; e = (v - t) * .8
            for dx, dy, w in ((s, 0, 7), (-s, 1, 3), (0, 1, 5), (s, 1, 1)):
                if 0 <= x + dx < 160 and y + dy < 72: g[y + dy][x + dx] += e * w / 16
    return out
for _i, _f in enumerate((_np0, _np1, _np2, _np3, _np4)):
    _b = _np_px(_f())
    wbin('newsp%d.bin' % _i, [sum(((_b[y][x + k] & 1) << (7 - k)) | ((_b[y][x + k] >> 1) << (3 - k)) for k in range(4)) for y in range(72) for x in range(0, 160, 4)])
