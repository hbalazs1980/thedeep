# manual pictures of BUILD 296 (the weather changes): v96_<lang>_{ovc,rain,gale,fog}.png : python3 test/doc/gen96.py hu|en   (needs /tmp/dt/nlib.py, tesztrobot)
import sys, shutil
sys.path.insert(0, '/tmp/dt'); from nlib import *
lang = sys.argv[1]; e = game(1024, lang, 4, 'g96')
def scene():
    clean(e); pos(e, 32000, 32000); e.poke('sub_head', 0, 0xC0)
    e.poke('sub_depth', 0, 4); e.poke('ballast', 0); e.poke('sub_spd', 0, 0); e.poke('telegraph', 1); e.poke('sub_vz', 0, 0)
    e.poke('clk_hour', 14); e.poke('conv_wait', 0xF0, 0x7F)
    for i in range(16): e.poke('ships+%d' % (34 * i), 0)
for name, a, b in (('ovc', (1, 0), (1, 2)), ('rain', (1, 2), (1, 3)), ('gale', (2, 2), (3, 2)), ('fog', (0, 0), (0, 1))):
    for t in range(80):                                  # the real change, until it is the wanted one
        scene(); e.poke('sea_state', a[0]); e.poke('fog', a[1]); e.poke('msg_timer', 1, 0); e.poke('wx_t', 1); e.poke('time_scale', 3)
        for _ in range(200):
            e.w(6)
            if e.b('wx_t') > 1: break
        e.poke('time_scale', 0)
        if (e.b('sea_state'), e.b('fog')) == b: break
    else: raise RuntimeError(name)
    scene(); e.poke('force_full', 2); e.w(50); e.shot(name); shutil.copy(e.d + '/%s.png' % name, '/tmp/sub/docs/img/v96_%s_%s.png' % (lang, name)); print(name, t)
e.p.kill()
