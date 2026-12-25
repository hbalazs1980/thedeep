# manual pictures of BUILD 304: v104_<lang>_set1 (SETTINGS page 1 with TORPEDO FAULTS), _stray (message), _straymap (chart X8 with an erratic runner): python3 test/doc/gen104.py hu|en
import sys, shutil
sys.path.insert(0, '/tmp/dt'); from nlib import *
lang = sys.argv[1]
def save(n): e.shot(n); shutil.copy(e.d + '/%s.png' % n, '/tmp/sub/docs/img/v104_%s_%s.png' % (lang, n)); print(n, flush=True)
e = game(1024, lang, None, 'g104', stop='menu'); e.goto(2); e.key('SPACE', 300); e.goto(5); save('set1'); e.p.kill()
e = game(1024, lang, 5, 'g104b'); TS = e.SYM['TP_SIZE']; e.poke('conv_wait', 0xF0, 0x7F)
for i in range(16): e.poke('ships+%d' % (34 * i), 0)
def hold(): e.poke('clk_hour', 10); e.poke('fog', 0); e.poke('sea_state', 0); e.poke('wx_t', 200); e.poke('sub_spd', 0, 0); e.poke('telegraph', 1); e.poke('sub_depth', 0, 11); e.poke('sub_vz', 0, 0); e.poke('ballast', 0); e.poke('peri_up', 1); clean(e)
pos(e, 32000, 30000); hold(); e.w(300); hold(); e.poke('sub_head', 0, 20)
for i, (ty, x, y) in enumerate(((1, 33300, 27200), (1, 33700, 27500))):
    o = 34 * i; e.poke('ships+%d' % o, *[0] * 34)
    for q, v in ((3, (x & 255, x >> 8)), (6, (y & 255, y >> 8)), (8, (70, 0)), (30, (40,)), (32, (1,)), (0, (ty,))): e.poke('ships+%d' % (o + q), *v)
e.poke('torps', *[0] * (TS * 4)); e.poke('tubes', 255, 255, 255, 255); e.w(700); hold(); e.w(20); e.key('SPACE', 60); e.key('SPACE', 6); e.poke('torps+11', 0); e.poke('torps+%d' % (TS + 11), 2)
for i in range(400):
    e.w(5)
    if e.peek('torps+%d' % TS, 12)[11] & 8: break
e.poke('torps+%d' % (TS + 8), 34); e.w(12); save('stray'); e.w(260); e.key('TAB', 300); [e.key('N', 80) for _ in range(3)]; save('straymap')
e.p.kill()
