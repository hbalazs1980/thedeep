#!/usr/bin/env python3
"""Opening picture master (640 x 304 RGB, one EP picture pixel = 4 x 2) -> tools/art/splash.png.

The night battle off Sicily is the PC port's painting (painter.py, same scene), squeezed into
the upper 224 lines; the lower 80 lines hold the brass THE DEEP logo (Inter Display Black,
tools/promo/fonts, SIL OFL).  tools/splashpic.py (run by the build) reduces this master to
160 x 152 with 8 Nick colours per 8-line band.  Run it again only when the picture changes:
    python3 tools/art/mksplash.py        (needs numpy + Pillow)
"""
import os, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import painter

SCENE_H, LOGO_H = 224, 80

def logo(w, h):
    """brass THE DEEP on black: light top, dark band at 40 %, light bottom, dark outline"""
    font = ImageFont.truetype(os.path.join(HERE, '..', 'promo', 'fonts', 'InterDisplay-Black.woff2'), 84)
    txt = 'THE DEEP'
    bb = ImageDraw.Draw(Image.new('L', (8, 8))).textbbox((0, 0), txt, font=font, anchor='ls')
    tw, th = bb[2] - bb[0], bb[3] - bb[1]
    m = Image.new('L', (w, h), 0)
    x0, base = (w - tw) // 2 - bb[0], (h + th) // 2 - 2
    ImageDraw.Draw(m).text((x0, base), txt, font=font, fill=255, anchor='ls')
    out = m.filter(ImageFilter.MaxFilter(7))
    a = np.asarray(m) / 255.0
    o = np.asarray(out) / 255.0
    top, bot = base - th, base
    ys = np.clip((np.arange(h)[:, None] - top) / max(1, bot - top), 0, 1)
    k = np.clip(1 - np.abs(ys - 0.42) * 2.4, 0, 1)          # 1 = dark band, 0 = light rims
    light = np.array([255, 232, 150]); mid = np.array([214, 160, 58]); dark = np.array([96, 56, 18])
    t = 1 - k
    col = np.where(t[..., None] > 0.5, mid + (light - mid) * ((t[..., None] - 0.5) * 2),
                   dark + (mid - dark) * (t[..., None] * 2))
    col = col * np.ones((h, w, 1))
    # a thin highlight along the top edges of the letters
    up = np.clip(a - np.roll(a, 3, axis=0), 0, 1)[..., None]
    col = col * (1 - up * 0.6) + np.array([255, 250, 220]) * up * 0.6
    outline = np.array([40, 26, 12])
    bg = np.zeros((h, w, 3))
    img = bg * (1 - o[..., None]) + outline * o[..., None]
    img = img * (1 - a[..., None]) + col * a[..., None]
    return Image.fromarray(np.clip(img, 0, 255).astype(np.uint8))



# ---------------------------------------------------------------- reduction to the EP picture
NPAL = np.array([(r, g, b) for r in range(8) for g in range(8) for b in range(4)])
NRGB = NPAL * np.array([255 / 7, 255 / 7, 255 / 3])
WGT = np.array([2.0, 4.0, 3.0])

def band_palette(pix, n=8, must=()):
    """greedy: add the Nick colour that lowers the band's error most, n times"""
    d = (((pix[:, None, :] - NRGB[None, :, :]) ** 2) * WGT).sum(-1)      # pixels x 256
    chosen = list(must)
    best = d[:, chosen].min(1) if chosen else np.full(len(pix), 1e12)
    while len(chosen) < n:
        gain = np.maximum(best[:, None] - d, 0).sum(0)
        gain[chosen] = -1
        k = int(gain.argmax())
        if gain[k] <= 0: break
        chosen.append(k)
        best = np.minimum(best, d[:, k])
    return chosen

def reduce_ep(im, dither_bands, strength=0.5, must0=()):
    a = np.asarray(im).astype(float)
    a = a.reshape(152, 2, 160, 4, 3).mean((1, 3))                       # 4 x 2 blocks
    out = np.zeros((152, 160), int)
    for b in range(19):
        blk = a[b * 8:b * 8 + 8].copy()
        pal = band_palette(blk.reshape(-1, 3), 8, must0 if b == 0 else ())
        prgb = NRGB[pal]
        f = strength if b in dither_bands else 0.0
        for y in range(8):
            for x in range(160):
                c = blk[y, x]
                k = int((((prgb - c) ** 2) * WGT).sum(1).argmin())
                out[b * 8 + y, x] = pal[k]
                if f:
                    e = (c - prgb[k]) * f
                    if x + 1 < 160: blk[y, x + 1] += e * 7 / 16
                    if y + 1 < 8:
                        if x: blk[y + 1, x - 1] += e * 3 / 16
                        blk[y + 1, x] += e * 5 / 16
                        if x + 1 < 160: blk[y + 1, x + 1] += e / 16
    return out


def main():
    from PIL import ImageEnhance
    painter.SUB_TOP, painter.SUB_BOT = (185, 198, 205), (34, 44, 54)                # a lighter hull reads better at 160 pixels
    scene = painter.splashpic().resize((640, 304), Image.LANCZOS)
    mask = painter.MASK.resize((640, 304), Image.BOX)
    def fit(x):
        return x.crop((0, 20, 640, 280)).resize((640, SCENE_H), Image.LANCZOS)
    scene, mask = fit(scene), fit(mask)
    scene = ImageEnhance.Contrast(scene).enhance(1.4)
    scene = ImageEnhance.Brightness(scene).enhance(1.3)
    scene = ImageEnhance.Color(scene).enhance(1.2)
    im = Image.new('RGB', (640, SCENE_H + LOGO_H))
    im.paste(scene, (0, 0))
    im.paste(logo(640, LOGO_H), (0, SCENE_H))
    im.save(os.path.join(HERE, 'splash.png'))
    out = reduce_ep(im, set(range(SCENE_H // 16)), 0.5, must0=(int(np.where((NPAL == (7, 7, 3)).all(1))[0][0]),))
    # ship silhouettes crisp: the band's darkest colour where the ships cover half a pixel
    mm = np.zeros((304, 640)); mm[:SCENE_H] = np.asarray(mask)
    m = mm.reshape(152, 2, 160, 4).mean((1, 3))
    lum = (np.asarray(im).astype(float) @ np.array([0.3, 0.55, 0.15])).reshape(152, 2, 160, 4).mean((1, 3))
    for y in range(152):
        b = y // 8
        pal = sorted(set(out[b * 8:b * 8 + 8].ravel()), key=lambda k: NRGB[k].sum())
        for x in range(160):
            if m[y, x] >= 110 and lum[y, x] < 125:
                out[y, x] = pal[0]
    Image.fromarray(NRGB[out].astype(np.uint8)).save(os.path.join(HERE, 'splash_ep.png'))
    print('splash.png, splash_ep.png')

if __name__ == '__main__':
    main()
