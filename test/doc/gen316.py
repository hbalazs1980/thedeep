# manual pictures of BUILD 316: burning freighter at X4 (v30_*_fire), on the horizon of the periscope
# python3 test/doc/gen316.py hu|en      (needs tesztrobot in /tmp/dt, film.py in /tmp/nv)
import sys, shutil
sys.path.insert(0, '/tmp/nv'); from film import *
lang = sys.argv[1]; X = 32000; e = game(1024, lang, 9, 'g316'); noconv(e); clr(e); calm(e); hour(e, 10)
def pos_(): boat(e, X, X, 0, 11); e.poke('peri_up', 1)
pos_(); e.w(40); e.key('N', 40); print('zoom', e.b('zoom')); ship(e, 0, 1, X + 40, X - 1400, 64); e.poke('ships+31', 2); e.poke('ships+18', 60); e.poke('ships+29', 158)
pos_(); e.w(40); e.poke('msg_timer', 1, 0); e.w(20); e.shot('f'); shutil.copy(e.d + '/f.png', '/tmp/sub/docs/img/v30_%s_fire.png' % lang); e.p.kill()
# fig 58 right: the same seen from the bridge by day (v8_*_dfire)
e = game(1024, lang, 9, 'g316'); noconv(e); clr(e); calm(e); hour(e, 11); boat(e, X, X, 0, 4); ship(e, 0, 1, X + 90, X - 620, 64); ship(e, 1, 3, X + 900, X - 1500, 64); e.poke('ships+31', 2); e.poke('ships+18', 60); e.poke('ships+29', 158); boat(e, X, X, 0, 4); e.w(40)
e.poke('msg_timer', 1, 0); e.w(20); e.shot('d'); shutil.copy(e.d + '/d.png', '/tmp/sub/docs/img/v8_%s_dfire.png' % lang); e.p.kill()
