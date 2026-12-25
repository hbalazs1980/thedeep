# manual pictures of BUILD 306: python3 test/doc/gen106.py hu|en
#   v106_<lang>_list.png     special operations, two done (not selectable)
#   v106_<lang>_above.png    a destroyer over our boat in the outside view
#   v106_<lang>_ships.png    every ship type over us, 3 x 4 (types 1 2 3 / 4 9 10 / 8 6 Dido / 7 5 sinking freighter)
import sys, shutil
sys.path.insert(0, '/tmp/dt'); from nlib import *; from spl import setlog
from PIL import Image
lang = sys.argv[1]; I = '/tmp/sub/docs/img/v106_%s_' % lang
e = game(1024, lang, 9, 'g106', stop='menu'); W = e.W; setlog(e, (0, 2)); e.goto(0); e.key('SPACE', W + 200); e.key('DOWN', 30); e.key('SPACE', W + 500)
e.shot('l'); shutil.copy(e.d + '/l.png', I + 'list.png'); e.p.kill()
e = game(1024, lang, 9, 'g106b'); e.w(200)
def up(t, dep, off, head=0, sink=0, mn=3):
    x = 32000
    for a, v in (('sub_x', x), ('sub_y', x), ('sub_head', 0), ('sub_spd', 0), ('sub_vz', 0), ('conv_wait', 0x7FF0)): e.poke(a, v & 255, v >> 8)
    for a, v in (('clk_hour', 10), ('sea_state', 0), ('fog', 0), ('telegraph', 3), ('damage', 0), ('air_st', 0), ('mis_no', mn), ('time_scale', 0), ('ballast', 128)): e.poke(a, v)
    e.poke('sub_depth', 0, dep)
    for i in range(16): e.poke('ships+%d' % (34 * i), 0)
    y = x - off; e.poke('ships+1', 0); e.poke('ships+3', x & 255, x >> 8); e.poke('ships+6', y & 255, y >> 8); e.poke('ships+8', head); e.poke('ships+10', 0, 0); e.poke('ships+12', sink); e.poke('ships+27', 200); e.poke('ships+28', 0); e.poke('ships', t)
    e.w(40); e.poke('sub_depth', 0, dep); e.poke('sub_x', x & 255, x >> 8); e.poke('sub_y', x & 255, x >> 8); e.poke('sub_head', 0, 0); e.poke('need_pal', 1); e.w(40)
    e.shot('s'); return Image.open(e.d + '/s.png').convert('RGB')
up(1, 20, 0); e.key('V', 100); up(1, 20, 0); e.w(100)
im = up(3, 20, 0); im.save(I + 'above.png')
S = [up(t, 21, o, 0, k, m) for t, o, k, m in ((1, 0, 0, 3), (2, 0, 0, 3), (3, 0, 0, 3), (4, 0, 0, 3), (9, 0, 0, 3), (10, 0, 0, 3), (8, 0, 0, 3), (6, 0, 0, 3), (6, 0, 0, 30), (7, 0, 0, 3), (5, 0, 0, 3), (1, 0, 130, 3))]
o = Image.new('RGB', (3 * 330 - 10, 4 * 138 - 10), (255, 255, 255))
for i, x in enumerate(S): o.paste(x.crop((64, 66, 704, 322)).resize((320, 128), Image.NEAREST), (i % 3 * 330, i // 3 * 138))
o.save(I + 'ships.png'); e.p.kill()
