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
I = '/tmp/man/img/'
annot(I + 'd2.png', I + 'a_kabin.png', [
    (1, 12, 11), (2, 40, 40), (3, 150, 58), (4, 400, 58), (5, 610, 58), (6, 380, 190),
    (7, 35, 298), (8, 147, 298), (9, 259, 298), (10, 371, 298), (11, 247, 413),
    (12, 12, 475), (13, 676, 300), (14, 676, 483), (15, 12, 503)])
annot(I + 'f1.png', I + 'a_hidrofon.png', [
    (1, 240, 58), (2, 590, 58), (3, 305, 185), (4, 380, 150), (5, 375, 240), (6, 130, 258)])
for f in ['t1', 'l1', 'l2', 'e2', 'e3', 'p1', 'o1', 'f3']:
    annot(I + f + '.png', I + 'x_' + f + '.png', [])
annot(I + 'en_d2.png', I + 'a_kabin_en.png', [
    (1, 12, 11), (2, 40, 40), (3, 185, 58), (4, 400, 58), (5, 610, 58), (6, 380, 190),
    (7, 35, 298), (8, 147, 298), (9, 259, 298), (10, 371, 298), (11, 247, 413),
    (12, 12, 475), (13, 676, 300), (14, 676, 483), (15, 12, 503)])
annot(I + 'en_f1.png', I + 'a_hidrofon_en.png', [
    (1, 260, 58), (2, 590, 58), (3, 305, 185), (4, 380, 150), (5, 375, 240), (6, 130, 258)])
for f in ['en_e2', 'en_p1', 'en_o1']:
    annot(I + f + '.png', I + 'x_' + f + '.png', [])
