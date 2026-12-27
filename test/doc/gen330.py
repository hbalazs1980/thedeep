# manual pictures of BUILD 330: v330_<lang>_far.png = a torpedo hit from 3500 m (periscope, X1): flash, column, fire;
# v330_<lang>_blate.png = the bonus task lost by the time limit (H page).  python3 test/doc/gen330.py hu|en   (needs tesztrobot, /tmp/nv/film.py)
import sys, os; sys.path.insert(0, '/tmp/nv')
from film import *
from PIL import Image
lang = sys.argv[1]; I = '/tmp/sub/docs/img/v330_%s_' % lang; X = 32000; P = []
e = game(1024, lang, 3, 'g330'); noconv(e); clr(e); calm(e); hour(e, 12)
def cut(box): e.shot('q'); return Image.open(e.d + '/q.png').convert('RGB').crop(box)
boat(e, X, X, 0, 12); e.poke('peri_up', 1); ship(e, 0, 1, X + 350, X - 3500, 64); e.w(100)
e.poke('ships+32', 1); e.poke('ships+29', 128); e.poke('ships+33', 30)
for a in (6, 40, 220): e.w(a); P.append(cut((254, 84, 554, 224)))
W = Image.new('RGB', (1860, 280), 'white')
for i, p in enumerate(P): W.paste(p.resize((600, 280), Image.NEAREST), (i * 630, 0))
W.save(I + 'far.png')
clr(e); boat(e, X, X, 0, 0); e.poke('mis_state', 1); e.poke('bn_st', 0x51); e.key('H', 40); cut((0, 0, 768, 600)).save(I + 'blate.png'); e.p.kill()
