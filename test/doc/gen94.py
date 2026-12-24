# manual pictures of BUILD 294 (black sea, dark blue sky at night): v18_*_sky_night, ingame/hospital_night_*,
# v8_*_nmalta, v8_*_nconv.  Run: python3 test/doc/gen94.py hu|en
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
e, d = g.start('G94' + lang, 5, 2, 1, 0x0190, 9, [])
for _ in range(4): e.key('UP', 30)
if lang == 'en':                                # SETTINGS, LANGUAGE
    for _ in range(4): e.key('DOWN', 30)
    e.key('SPACE', 250); e.key('DOWN', 30); e.key('SPACE', 300); e.key('ESC', 300)
    for _ in range(4): e.key('UP', 30)
e.key('SPACE', 700); e.key('SPACE', 700); e.key('SPACE', 400); e.key('SPACE', 1200); e.w(400)
def P(x, y, h, depth=4, zoom=0, ships=()):
    h = int(h / 360 * 65536)
    e.poke('sub_x', x & 255, x >> 8); e.poke('sub_y', y & 255, y >> 8); e.poke('sub_head', h & 255, h >> 8)
    e.poke('clk_hour', 23); e.poke('clk_min', 5); e.poke('conv_wait', 0, 0); e.poke('sub_spd', 0, 0); e.poke('zoom', zoom)
    e.poke('sea_state', 0); e.poke('fog', 0); e.poke('damage', 0); e.poke('telegraph', 1)
    for i in range(16): e.poke('ships+%d' % (i * 34), 0)
    for i, (t, dx, dy, fire) in enumerate(ships):
        xx, yy, b = x + dx, y + dy, 'ships+%d'
        for o, v in ((1, 0), (12, 0), (3, xx & 255), (4, xx >> 8), (6, yy & 255), (7, yy >> 8), (8, 64), (10, 0), (11, 0), (27, 200), (SHF, fire), (0, t)):
            e.poke(b % (i * 34 + o), v)
    e.w(150)
def shot(n, box=None):
    e.shot(n); i = Image.open(d + '/' + n + '.png').convert('RGB')
    return i.crop(box) if box else i
SHF = 31
IMG = '/tmp/sub/docs/img/'
m9, m10, mn = e.b('mis_rec+9'), e.b('mis_rec+10'), e.b('mis_no')
e.poke('mis_rec+10', (m10 - (m9 + m10 + mn)) & 3 | m10 & 0xFC)      # a clear sky (cld_count = 0)
e.poke('force_full', 2)
V = (64, 66, 704, 214)
fit = lambda i, h: i.resize((600, h), Image.NEAREST)
P(32000, 32000, 160)
fit(shot('s', V), 138).save(IMG + 'v18_%s_sky_night.png' % lang)
P(32000, 32000, 0, ships=((8, 0, -1100, 0),)); e.w(200)
fit(shot('h', (64, 110, 704, 236)), 118).save(IMG + 'ingame/hospital_night_%s.png' % lang)
P(9900, 57300, 235); e.w(200)
shot('m').save(IMG + 'v8_%s_nmalta.png' % lang)
P(32000, 32000, 0, ships=((1, 500, -1300, 1), (2, -300, -1900, 0), (1, -700, -1700, 0), (1, -500, -1500, 0), (3, 100, -1500, 0)))
shot('c').save(IMG + 'v8_%s_nconv.png' % lang)
e.p.kill()
