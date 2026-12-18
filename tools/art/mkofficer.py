#!/usr/bin/env python3
"""Briefing officer for the EP128 (160 x 96, 12 bands of 8 Nick colours) from the PC port's
painted officer (officer_painter.py): the upper part of the picture (cap to tunic) is cut
out, reduced like the opening picture (mksplash.reduce_ep) and written as
tools/art/officer_ep.png (mouth closed) and officer_ep_open.png (mouth open, same band
palettes).  tools/pics.py (build) reads both.  Run again only when the picture changes:
    python3 tools/art/mkofficer.py        (needs numpy + Pillow, ~30 s)
"""
import os, sys
import numpy as np
from PIL import Image, ImageEnhance
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import officer_painter as OP
import mksplash as M

Y0, Y1 = 16, 236                       # lines of the 640 x 304 painting -> 192 lines (96 rows)
OH, NB = 96, 12                        # rows, bands of 8 (cap to tunic: Balázs 2026-12-18)

def prep(f):
    f = f.crop((0, Y0, 640, Y1)).resize((640, 2 * OH), Image.LANCZOS)
    f = ImageEnhance.Contrast(f).enhance(1.15)
    return ImageEnhance.Color(f).enhance(1.15)

def reduce_with(im, pals, strength):
    a = np.asarray(im).astype(float).reshape(OH, 2, 160, 4, 3).mean((1, 3))
    out = np.zeros((OH, 160), int)
    for b in range(NB):
        blk = a[b * 8:b * 8 + 8].copy()
        pal = pals[b]; prgb = M.NRGB[pal]
        for y in range(8):
            for x in range(160):
                c = blk[y, x]
                k = int((((prgb - c) ** 2) * M.WGT).sum(1).argmin())
                out[b * 8 + y, x] = pal[k]
                e = (c - prgb[k]) * strength
                if x + 1 < 160: blk[y, x + 1] += e * 7 / 16
                if y + 1 < 8:
                    if x: blk[y + 1, x - 1] += e * 3 / 16
                    blk[y + 1, x] += e * 5 / 16
                    if x + 1 < 160: blk[y + 1, x + 1] += e / 16
    return out

def main():
    shut, open_ = prep(OP.scene(0.0)), prep(OP.scene(0.45))
    a = np.asarray(shut).astype(float).reshape(OH, 2, 160, 4, 3).mean((1, 3))
    pals = [M.band_palette(a[b * 8:b * 8 + 8].reshape(-1, 3), 8) for b in range(NB)]
    e0 = reduce_with(shut, pals, 0.45)
    e1 = reduce_with(open_, pals, 0.45)
    # the open frame differs from the closed one only round the mouth
    d = np.asarray(open_).astype(int) - np.asarray(shut).astype(int)
    d = (np.abs(d).sum(2) > 30).reshape(OH, 2, 160, 4).any((1, 3))
    ys, xs = np.nonzero(d)
    print('mouth box rows %d..%d cols %d..%d' % (ys.min(), ys.max(), xs.min(), xs.max()))
    keep = np.zeros_like(d)
    keep[ys.min():ys.max() + 1, xs.min():xs.max() + 1] = True
    e1 = np.where(keep, e1, e0)
    Image.fromarray(M.NRGB[e0].astype(np.uint8)).save(os.path.join(HERE, 'officer_ep.png'))
    Image.fromarray(M.NRGB[e1].astype(np.uint8)).save(os.path.join(HERE, 'officer_ep_open.png'))
    shut.save('/tmp/officer_master.png')

if __name__ == '__main__':
    main()
