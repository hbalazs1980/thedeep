# manual pictures of BUILD 282: the lighthouses on the full chart (v82_*_lmap: X1, X4 at Malta, X2 at Sicily),
# their mark (v82_m_light) and two near lights at night (v82_*_near).  Run: python3 test/doc/gen82.py hu|en
import sys, math
lang = sys.argv[1]
sys.path.insert(0, '/tmp/sub/test/doc'); sys.path.insert(0, '/tmp/bot'); sys.argv = ['x', lang, 'none']
import emu
from PIL import Image
_i = emu.Emu.__init__
emu.Emu.__init__ = lambda s, out, l='hu', r=None: _i(s, out, lang, 1024)
def boot(s):
    s.c('wait 700', 'type              load "file:thedeep.com"|', 'wait 1500'); s.key('SPACE', 150); s.w(300)
emu.Emu.boot = boot
import gen62 as g
e, d = g.start('G82' + lang, 5, 2, 1, 0x0190, 9, [])
for _ in range(4): e.key('UP', 30)
if lang == 'en':                                # SETTINGS, LANGUAGE
    for _ in range(4): e.key('DOWN', 30)
    e.key('SPACE', 250); e.key('DOWN', 30); e.key('SPACE', 300); e.key('ESC', 300)
    for _ in range(4): e.key('UP', 30)
e.key('SPACE', 700); e.key('SPACE', 700); e.key('SPACE', 400); e.key('SPACE', 1200); e.w(400)
def P(x, y, h, hr=2):
    h = int(h / 360 * 65536)
    e.poke('sub_x', x & 255, x >> 8); e.poke('sub_y', y & 255, y >> 8); e.poke('sub_head', h & 255, h >> 8)
    e.poke('clk_hour', hr); e.poke('clk_min', 5); e.poke('conv_wait', 0, 0); e.poke('sub_spd', 0, 0)
    e.poke('sea_state', 0); e.poke('fog', 0); e.w(60)
def shot(n, box=None):
    e.shot(n); i = Image.open(d + '/' + n + '.png').convert('RGB')
    return i.crop(box) if box else i
def tab(n, p, z):
    P(*p); e.poke('peri_rel', 0, 0); e.w(40); e.key('TAB', 150)
    for _ in range(z): e.key('N', 80)
    e.w(100); i = shot(n, (64, 130, 704, 536))
    for _ in range((4 - z) % 4): e.key('N', 80)
    e.key('TAB', 150); return i
a = tab('a', (32000, 22000, 40), 0)
b = tab('b', (11000, 57000, 40), 2).crop((0, 0, 394, 406))
c = tab('c', (12000, 13000, 0), 1).crop((0, 0, 394, 406))
if lang == 'hu':                                # Linosa (3 px a km at X1, 2 px a dot, map from y = 8)
    x, y = 2 * (54912 * 3 // 1024 + 2), 8 + 2 * (49536 * 3 // 1024 + 2)
    a.crop((x - 26, y - 22, x + 26, y + 22)).resize((104, 88), Image.NEAREST).save('/tmp/sub/docs/img/v82_m_light.png')
a.save('/tmp/sub/docs/img/v82_%s_lmap.png' % lang)
from PIL import ImageDraw, ImageFont            # the names are only in the manual
ft = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 14)
for i, L in ((b, (('St Elmo', 132, 250), ('Ricasoli', 126, 340), ('Delimara', 126, 370))),
             (c, (('Capo Rossello', 10, 122), ('San Giacomo', 106, 96), ('Scoglitti', 154, 70), ('Capo Scaramia', 190, 50)))):
    for t, x, y in L: ImageDraw.Draw(i).text((x, y), t, fill=(255, 230, 120), font=ft)
o = Image.new('RGB', (800, 406), 'white'); o.paste(b, (0, 0)); o.paste(c, (406, 0))
o.save('/tmp/sub/docs/img/v82_%s_lmap2.png' % lang)
# near lights: the harbour mouth from 4 km, Capo Rossello under the hills from 3.5 km, in the instant of a flash
A = []
for lx, ly, per, x, y in ((7040, 59008, 2, 9900, 57300), (3712, 8832, 10, 5600, 11700)):
    P(x, y, math.degrees(math.atan2(lx - x, y - ly)) % 360 + 6)
    sec = next(v for v in range(20, 60) if (v + lx // 256) % per == 0); b = None; m = -1
    for t in range(12):
        e.poke('clk_sec', sec); e.w(9); i = shot('n', (64, 40, 704, 310))
        k = sum(i.getpixel((u, v))[0] > 240 for u in range(240, 316, 2) for v in range(118, 136, 2))
        if k > m: b, m = i, k
    A.append(b)
o = Image.new('RGB', (1290, 270), 'white'); o.paste(A[0], (0, 0)); o.paste(A[1], (650, 0))
o.save('/tmp/sub/docs/img/v82_%s_near.png' % lang)
e.p.kill()
