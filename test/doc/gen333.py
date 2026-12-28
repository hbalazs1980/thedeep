# manual picture of BUILD 333: v333_<lang>_mapmsg.png, a radio message below the key row of the TAB chart: python3 test/doc/gen333.py hu|en   (needs tesztrobot in /tmp/dt, film.py in /tmp/nv)
import sys, shutil
sys.path.insert(0, '/tmp/nv'); from film import *
lang = sys.argv[1]; e = game(1024, lang, 9, 'g333'); clr(e); calm(e); boat(e, 20000, 40000, 0, 4); hour(e, 12); e.poke('conv_wait', 0, 0); e.w(700); boat(e, 20000, 40000, 0, 4)
e.poke('msg_timer', 1, 0); e.w(60); e.key('TAB', 150); P3(e, 'ul_c', e.b('conv_num')); P3(e, 'ul_w', 1); e.poke('clk_sec', 50)
for i in range(400):
    e.w(5)
    if e.b('ul_h'): break
e.w(40); e.shot('t'); shutil.copy(e.d + '/t.png', '/tmp/sub/docs/img/v333_%s_mapmsg.png' % lang); e.p.kill()
