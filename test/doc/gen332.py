# manual picture of BUILD 332: v5_<lang>_lost.png, the lost boat with soft sunbeams: python3 test/doc/gen332.py hu|en   (needs tesztrobot in /tmp/dt, film.py in /tmp/nv)
import sys, shutil
sys.path.insert(0, '/tmp/nv'); from film import *
lang = sys.argv[1]; e = game(int(sys.argv[2]) if len(sys.argv) > 2 else 1024, lang, 9, 'g332'); noconv(e); clr(e); calm(e); hour(e, 11); X = 32000
boat(e, X, X, 0, 34); e.w(60)
for i in range(40):
    e.poke('sub_depth', 0, 200); e.poke('sub_vz', 0, 0); e.w(60)
    if e.b('game_over'): break
print(i, e.b('game_over')); e.w(1500); e.key('SPACE', 900); e.shot('t'); shutil.copy(e.d + '/t.png', sys.argv[3] if len(sys.argv) > 3 else '/tmp/sub/docs/img/v5_%s_lost.png' % lang); e.p.kill()
