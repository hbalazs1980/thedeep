# lighthouse marks (BUILD 282) drawn into the older manual pictures of the TAB chart: finds zoom and
# chart origin by matching the land, then paints the marks where map_redraw puts them.
# python3 test/doc/patchlh.py picture.png ... ("-n": only report)
import re, sys
import numpy as np
from PIL import Image
R = '/tmp/sub/'
src = open(R + 'tools/land.py').read()
ns = {}
exec(src.split('# horizon features')[0], ns)
exec(re.search(r'LIGHTS = \[.*?\n\]\n', src, re.S)[0], ns)
G = np.array(ns['grid']) > 0
LT = [(l[0] * 256 + 128, l[1] * 256 + 128) for l in ns['LIGHTS']]
SAND = (181, 145, 85); WHITE = (255, 255, 255); RED = (255, 36, 0)


def px(m, o, z):                        # metres -> chart pixel (view2.asm map_xy)
    v = (m >> 1) - o
    return None if not 0 <= v < 32768 >> z else ((v << z >> 8) * 3 >> 1) + 2


def run(f, dry):
    im = Image.open(f); mode = im.mode; im = im.convert('RGB'); a = np.array(im).astype(int)
    if im.size == (768, 600): X, Y = 64, 138
    elif im.width in (640, 656): X, Y = 0, None
    else: return print(f, im.size, 'skipped')
    sand = (abs(a - np.array(SAND)).sum(2) < 60)
    if Y is None: Y = int(np.argmax(sand[:, 100:380].mean(1) > .9))
    ys, xs = np.mgrid[6:188:3, 4:192:3]
    S = sand[Y + ys * 2, X + xs * 2]
    best = (9e9,)
    for z in range(4):
        span = 32768 >> z
        vx = ((xs - 2) * 2 / 3 * 256 / 2 ** z).astype(int); vy = ((ys - 2) * 2 / 3 * 256 / 2 ** z).astype(int)
        for oy in range(0, 32768 - span + 1, max(1, 128 >> z)):
            cx = np.minimum(vx * 2 // 1024, 63); cy = np.minimum((vy + oy) * 2 // 1024, 63)
            e = (G[cy, cx] != S).mean()
            if e < best[0]: best = (e, z, oy)
    e, z, oy = best                     # then every pixel, in fine steps
    ys, xs = np.mgrid[4:186, 4:192]; S = sand[Y + ys * 2, X + xs * 2]
    cx = np.minimum((((xs - 2) * 2 / 3 + .34) * 256 / 2 ** z).astype(int) * 2 // 1024, 63)
    T = []
    for o in range(max(0, oy - 600), min(32768 - (32768 >> z), oy + 600) + 1, 8):
        cy = np.minimum(((((ys - 2) * 2 / 3 + .34) * 256 / 2 ** z).astype(int) + o) * 2 // 1024, 63)
        T.append(((G[cy, cx] != S).mean(), o))
    e = min(T)[0]; q = [o for v, o in T if v <= e + 1e-9]; oy = q[len(q) // 2]
    n = 0
    if S.mean() > .01 and e < .06:
        for x, y in LT:
            p, q = px(x, 0, z), px(y, oy, z)
            if p is None or q is None or q > 190: continue
            n += 1
            for dx, dy, c in [(d, 0, WHITE) for d in (-2, -1, 1, 2)] + [(0, d, WHITE) for d in (-2, -1, 1, 2)] + [(0, 0, RED)]:
                bx, by = X + (p + dx) * 2, Y + (q + dy) * 2
                if by < im.height and p + dx >= 0: im.paste(c, (bx, by, bx + 2, by + 2))
    print(f.split('/')[-1], 'err %.3f zoom X%d oy %d marks %d' % (e, 1 << z, oy, n))
    if n and not dry: im.save(f)


A = sys.argv[1:]; dry = '-n' in A
for f in A:
    if f != '-n': run(f, dry)
