from PIL import Image, ImageDraw, ImageFont
F = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 15)
def annot(src, dst, marks, scale=2):
    im = Image.open(src).convert('RGB')
    im = im.resize((im.width * scale, im.height * scale), Image.NEAREST)
    d = ImageDraw.Draw(im)
    for n, x, y in marks:
        x, y, r = x * scale, y * scale, 15
        d.ellipse((x - r - 2, y - r - 2, x + r + 2, y + r + 2), fill='white')
        d.ellipse((x - r, y - r, x + r, y + r), fill='#d32f2f')
        t = str(n)
        w = d.textlength(t, font=F)
        d.text((x - w / 2, y - 9), t, fill='white', font=F)
    im.save(dst)
import sys
I = sys.argv[1] if len(sys.argv) > 1 else '/tmp/man/img/'   # v26: cab crops = fig_*.src c_cab.ppm cropped (52,36,716,600)
annot(I + 'v26_hu_cab_crop.png', I + 'a_kabin.png', [
    (1, 12, 17), (2, 40, 74), (3, 148, 62), (4, 378, 62), (5, 608, 62), (6, 332, 214),
    (7, 68, 299), (8, 180, 299), (9, 293, 299), (10, 405, 299), (11, 238, 446),
    (12, 12, 486), (13, 638, 324), (14, 638, 507), (15, 12, 544), (16, 458, 526)])
annot(I + 'f1.png', I + 'a_hidrofon.png', [
    (1, 240, 58), (2, 590, 58), (3, 305, 185), (4, 380, 150), (5, 375, 240), (6, 130, 258)])
for f in ['t1', 'l1', 'l2', 'e2', 'e3', 'p1', 'o1', 'f3']:
    annot(I + f + '.png', I + 'x_' + f + '.png', [])
annot(I + 'v26_en_cab_crop.png', I + 'a_kabin_en.png', [
    (1, 12, 17), (2, 40, 74), (3, 148, 62), (4, 378, 62), (5, 608, 62), (6, 332, 214),
    (7, 68, 299), (8, 180, 299), (9, 293, 299), (10, 405, 299), (11, 238, 446),
    (12, 12, 486), (13, 638, 324), (14, 638, 507), (15, 12, 544), (16, 458, 526)])
annot(I + 'en_f1.png', I + 'a_hidrofon_en.png', [
    (1, 260, 58), (2, 590, 58), (3, 305, 185), (4, 380, 150), (5, 375, 240), (6, 130, 258)])
for f in ['en_e2', 'en_p1', 'en_o1']:
    annot(I + f + '.png', I + 'x_' + f + '.png', [])
