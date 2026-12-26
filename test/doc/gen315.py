# manual picture of BUILD 315: a torpedo hits a freighter, the water column at her side (v28_*_flash_torp)
# python3 test/doc/gen315.py hu|en      (needs tesztrobot in /tmp/dt, film.py in /tmp/nv)
import sys, shutil
sys.path.insert(0, '/tmp/nv'); from film import *
lang = sys.argv[1]; X = 32000; e = game(1024, lang, 9, 'g315'); noconv(e); clr(e); calm(e); hour(e, 10); e.poke('faults', 0) if 'faults' in e.SYM else 0
boat(e, X, X, 0, 11); e.poke('peri_up', 1); ship(e, 0, 1, X + 10, X - 700, 64); ship(e, 1, 2, X + 700, X - 2600, 64); ship(e, 2, 1, X - 900, X - 3000, 64); e.w(60); boat(e, X, X, 0, 11); e.poke('peri_up', 1); e.w(60)
e.key('SPACE', 20)
for i in range(400):
    e.w(2); f = e.b('ships+33')
    if f: break
print(i, f, list(e.peek('ships', 34))); e.w(12); e.shot('t'); shutil.copy(e.d + '/t.png', '/tmp/sub/docs/img/v28_%s_flash_torp.png' % lang); e.p.kill()
