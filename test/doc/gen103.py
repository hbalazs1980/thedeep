# manual pictures of BUILD 303 (special operations): v103_<lang>_<name>.png : python3 test/doc/gen103.py hu|en menu|full   (needs /tmp/dt/nlib.py, spl.py, tesztrobot)
# the pictures of the operations themselves come from tesztrobot/sp1pic.py op hu|en (sp1.py with every picture kept)
import sys, shutil
sys.path.insert(0, '/tmp/dt'); from spl import *
lang, part = sys.argv[1], sys.argv[2]
def save(n): e.shot(n); shutil.copy(e.d + '/%s.png' % n, '/tmp/sub/docs/img/v103_%s_%s.png' % (lang, n)); print(n, flush=True)
if part == 'menu':                                                # mode menu, list with two of them done, orders
    e = game(1024, lang, 9, 'g103m', stop='menu'); setlog(e, (0, 3)); e.goto(1); e.key('SPACE', 400)
    for _ in range(3): e.key('DOWN', 30)
    save('mode'); e.key('SPACE', 700); e.key('DOWN', 40); save('list')
    for i in range(2): e.key('SPACE', 1300); save('ord%d' % i)
elif part == 'net':                                               # the harbour from the south by day: buoys of the net, anchored ships, town
    e = sp(2, 1024, lang, (0,), name='g103n')
    def at(y, b=0): pos(e, 9900, y); clean(e); e.poke('sub_spd', 0, 0); e.poke('telegraph', 1); e.poke('sub_depth', 0, 11); e.poke('sub_vz', 0, 0); e.poke('ballast', 0); e.poke('peri_up', 1); e.poke('sub_head', 0, b); e.poke('peri_rel', 0, 0)
    for y in (9900, 10600, 11800):
        for _ in range(4): at(y); e.w(20)
        e.poke('msg_timer', 1, 0); e.w(20); at(y); e.w(8); save('net%d' % (y // 100))
else:                                                            # a finished career with every award: the whole uniform, and the Jolly Roger
    e = game(1024, lang, 9, 'g103f', stop='menu')
    car = lambda p, mn, rank, med, tons, ships: open(p, "wb").write(bytes([mn] + [0] * 16 + [rank, med, tons & 255, tons >> 8, ships, 0]))
    car(e.d + '/thedeep.car', 35, 5, 0xFF, 0x0E1A, 87); b = bytearray(b'BALAZS    \x11\x22') + bytes(140)
    for i in range(35):
        t = 60 + i * 37; o = 12 + 4 * i; b[o:o + 4] = bytes([t & 255, t >> 8 | (16 if i >= 29 else 0), 2 + i % 3, 1 | (0x80 if i in (4, 6, 8, 11, 16, 19, 22, 26, 29, 32) else 0)])
    open(e.d + '/thedeep.log', 'wb').write(b)
    e.goto(2); e.key('SPACE', 400); e.key('ESC', 400); 
    e.goto(3); e.key('SPACE', 500); e.goto(1); e.key('SPACE', 900); save('full'); e.key('SPACE', 500); e.goto(3); e.key('SPACE', 500); e.goto(2); e.key('SPACE', 900); save('flag')
e.p.kill()
