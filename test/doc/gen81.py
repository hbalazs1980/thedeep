# manual pictures of BUILD 281: lighthouses at night (v81_*_light: off Grand Harbour, bridge) and the
# view direction on the full chart (v81_m_t_view).  Run: python3 test/doc/gen81.py hu|en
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
e, d = g.start('G81' + lang, 5, 2, 1, 0x0190, 9, [])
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
A = []
for n, p, s in (('a', (9600, 58600, 235), 57), ('b', (12600, 14800, 330), 58)):
    P(*p); b = None; m = -1
    for t in range(50):
        e.w(25); i = shot(n, (64, 40, 704, 310))
        k = sum(i.getpixel((x, y))[0] > 240 for x in range(0, 640, 2) for y in range(124, 134, 2))
        if k > m: b, m = i, k
    A.append(b)
o = Image.new('RGB', (1290, 270), 'white'); o.paste(A[0], (0, 0)); o.paste(A[1], (650, 0))
o.save('/tmp/sub/docs/img/v81_%s_light.png' % lang)
if lang == 'hu':
    P(20000, 40000, 45); e.poke('peri_rel', 0, 0xC0); e.w(60); e.key('TAB', 150); e.w(30)
    m = shot('m').crop((141, 333, 229, 421))
    m.resize((176, 176), Image.NEAREST).save('/tmp/sub/docs/img/v81_m_t_view.png')
e.p.kill()
