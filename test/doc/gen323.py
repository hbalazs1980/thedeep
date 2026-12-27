# manual pictures of BUILD 323 (realism): v323_<lang>_set1..3 (the three SETTINGS pages), _oil (leaking boat outside), _bow (broaching after a salvo),
# _dr1 / _dr2 (chart with the reckoned place, then after the fix), _fix (the message on the bridge): python3 test/doc/gen323.py hu|en   (needs tesztrobot in /tmp/dt, film.py in /tmp/nv)
import sys, shutil
sys.path.insert(0, '/tmp/nv'); from film import *
lang = sys.argv[1]
def pic(e, n): e.shot('t'); shutil.copy(e.d + '/t.png', '/tmp/sub/docs/img/v323_%s_%s.png' % (lang, n)); print(n, flush=True)
e = game(1024, lang, None, 'g323', stop='menu'); e.goto(2); e.key('SPACE', 300)
e.goto(0); e.key('SPACE', 200); pic(e, 'set1'); e.goto(6); e.key('SPACE', 200); pic(e, 'set2'); e.goto(6); e.key('SPACE', 200); pic(e, 'set3'); e.p.kill()
e = game(1024, lang, 9, 'g323b'); noconv(e); clr(e); calm(e); hour(e, 11); X = 32000
# the leak
e.poke('oil_sw', 8); boat(e, X, X, 64, 34, 3, 1); e.poke('sec_cond+3', 40); e.key('V', 60); e.w(100); e.poke('sub_depth', 0, 34); e.poke('sub_vz', 0, 0); ship(e, 0, 3, X - 60, X, 64, 12); e.poke('msg_timer', 200, 0); e.w(30); pic(e, 'oil'); e.key('V', 30)
# after a salvo of four
clr(e); e.poke('oil_sw', 0); e.poke('bow_sw', 32); boat(e, X, X, 0, 12, 2, 1); e.poke('tubes', 255, 255, 255, 255); e.poke('peri_up', 1); ship(e, 0, 1, X + 100, X - 1900, 64, 6); ship(e, 1, 1, X - 400, X - 2100, 64, 6); e.w(60)
for i in range(4): e.key('SPACE', 60)
e.poke('trim_m', 0)
for i in range(60):
    e.w(10)
    if e.b('trim_m'): break
e.w(40); pic(e, 'bow')
# dead reckoning: a night, 5 km off
clr(e); e.poke('bow_sw', 0); e.poke('torps', *[0] * (e.SYM['TP_SIZE'] * 4)); hour(e, 23); e.poke('dr_sw', 16); X = 24000; Y = 30000; boat(e, X, Y, 48, 30, 3, 1); e.poke('dr_x', 0x30, 0x11); e.poke('dr_y', 0x40, 0x0B); e.poke('dr_n', 0); e.w(60)
e.key('TAB', 150); pic(e, 'dr1'); e.key('TAB', 60)
boat(e, X, Y, 48, 3, 0, 1); e.poke('ballast', 0); e.w(60)
for i in range(600):
    if e.b('dr_n') >= 3: break
    calm(e); e.w(20)
e.w(20); pic(e, 'fix'); e.key('TAB', 150); pic(e, 'dr2'); e.p.kill()
