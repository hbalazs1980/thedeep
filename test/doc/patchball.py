# 2026-12-19 (Balázs): the TANK / TANKS tube became BALLASZT / BALLAST; all six
# tubes are 40 px wide now (were 56), the right column starts at col 13.
# Patches manual screenshots: the band of panel rows 8..10 comes from a new
# panel shot (ball_tpl_hu/en.png), each tube's fill is measured in the old
# picture and redrawn at 5/7 of its length.  Usage: patchball.py img_dir
import sys, glob, os
from PIL import Image, ImageDraw
D = os.path.dirname(os.path.abspath(__file__))
T = {L: Image.open('%s/ball_tpl_%s.png' % (D, L)).convert('RGB') for L in ('hu', 'en')}
BLACK, RED = (0, 0, 0), None
X0S, BY0, BY1, KEEP = 64, 450, 512, 64 + 2 * 222
OLD = [(52, 0), (52, 1), (52, 2), (164, 0), (164, 1), (164, 2)]
NEW = [52, 52, 52, 172, 172, 172]
def lab(im, ox=0, oy=0):     # left labels rows 8..10 (cols 0..5)
    return im.crop((ox + 64, oy + 452, ox + 64 + 96, oy + 508)).tobytes()
TL = {L: lab(T[L]) for L in T}
def which(im, ox=0, oy=0):
    b = lab(im, ox, oy)
    for L in T:
        if b == TL[L]: return L
def patch(im, L, ox=0, oy=0):
    px = im.load()
    fills = []
    for (x0, k) in OLD:
        y = oy + 461 + 20 * k
        n = 0; col = None
        while n < 56:
            p = px[ox + 64 + 2 * (x0 + n), y]
            if p == BLACK: break
            if col is None: col = p
            n += 1
        if x0 == 164 and k == 1 and col is not None and col[0] > 200 and col[1] < 100:
            col = (255, 219, 170)      # ballast: the red mark sits at the fill start? (never: mark at 28)
        fills.append((n, col))
    band = T[L].crop((64, BY0, KEEP, BY1))
    im.paste(band, (ox + 64, oy + BY0))
    d = ImageDraw.Draw(im)
    cream = (255, 219, 170)
    for i, ((n, col), x0) in enumerate(zip(fills, NEW)):
        k = i % 3
        y0 = oy + 458 + 20 * k
        sx = ox + 64 + 2 * x0
        d.rectangle((sx, y0, sx + 79, y0 + 7), fill=BLACK)
        m = (n * 5 + 3) // 7
        if m and col: d.rectangle((sx, y0, sx + 2 * m - 1, y0 + 7), fill=col)
        if i == 4:      # ballast red mark (neutral trim)
            red = T[L].getpixel((64 + 2 * (172 + 20), 461 + 20))
            d.rectangle((sx + 40, y0, sx + 43, y0 + 7), fill=red)
    return im
if __name__ == '__main__':
    I = sys.argv[1]; n = 0
    for f in sorted(glob.glob(I + '/*.png')):
        im = Image.open(f).convert('RGB')
        if im.size != (768, 600): continue
        L = which(im)
        if L: patch(im, L).save(f); n += 1
    print('patched', n)

# 2x scaled crops with numbered marks (docs/annot.py): a_kabin*, a_hidrofon*, x_*p1
def patch2x(f, marks=()):
    big = Image.open(f).convert('RGB')
    sm = big.resize((big.width // 2, big.height // 2), Image.NEAREST)
    for offx in range(0, 120):
        for offy in range(0, 120):
            L = which(sm, -offx, -offy)
            if L: break
        if L: break
    if not L: return False
    patch(sm, L, -offx, -offy)
    y0, y1 = BY0 - offy, BY1 - offy
    up = sm.resize((sm.width * 2, sm.height * 2), Image.NEAREST)
    big.paste(up.crop((0, 2 * y0, big.width, 2 * y1)), (0, 2 * y0))
    if marks:
        import importlib.util
        from PIL import ImageFont
        F = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 15)
        d = ImageDraw.Draw(big)
        for n, x, y in marks:
            x, y, r = x * 2, y * 2, 15
            if y + r + 2 < 2 * y0 or y - r - 2 > 2 * y1: continue
            d.ellipse((x - r - 2, y - r - 2, x + r + 2, y + r + 2), fill='white')
            d.ellipse((x - r, y - r, x + r, y + r), fill='#d32f2f')
            t = str(n); w = d.textlength(t, font=F)
            d.text((x - w / 2, y - 9), t, fill='white', font=F)
    big.save(f)
    return (offx, offy, L)
