# manual picture of BUILD 317: a torpedo hits a freighter: the flash, then the water column (v31_*_flash, v31_*_nflash, v28_*_flash_torp)
# python3 test/doc/gen317.py hu|en      (needs tesztrobot in /tmp/dt, film.py in /tmp/nv)
import sys, shutil
sys.path.insert(0, '/tmp/nv'); from film import *
lang = sys.argv[1]; X = 32000; e = game(1024, lang, 9, 'g317'); noconv(e); clr(e); calm(e); e.poke('faults', 0) if 'faults' in e.SYM else 0
def pic(n): e.shot('t'); shutil.copy(e.d + '/t.png', '/tmp/sub/docs/img/%s.png' % (n % lang))
for h in (23, 10):
    clr(e); hour(e, h); boat(e, X, X, 0, 11); e.poke('peri_up', 1)
    ship(e, 0, 1, X + 10, X - 700, 64); ship(e, 1, 2, X + 700, X - 2600, 64); ship(e, 2, 1, X - 900, X - 3000, 64); e.w(60); boat(e, X, X, 0, 11); e.poke('peri_up', 1); e.poke('tubes', 255, 255, 255, 255); e.w(60)
    e.key('SPACE', 20)
    for i in range(1500):
        e.w(1); f = e.b('ships+33')
        if 0 < f < 28: break
    print(h, i, f); e.w(5); pic('v31_%s_flash' if h == 10 else 'v31_%s_nflash')
    if h == 10: e.w(20); pic('v28_%s_flash_torp')
e.p.kill()
