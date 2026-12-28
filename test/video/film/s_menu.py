import sys, shutil; from film import *; import emu
part = sys.argv[1]; sys.path.insert(0, '/tmp/sub/test/doc'); sys.argv = ['x', 'hu', 'none']; import gen62 as g0
if part == 'menu':                                           # opening screen, menus, settings, orders of career mission 5
    d = '/tmp/dt/nl_vmn'; e = emu.Emu(d, 'hu', 1024); e.W = 120; e.SYM = emu.SYM; e.d = d; e.sel = lambda: e.pk3('mn_sel')[0]; F = Film(e)
    e.c('wait 700', 'type              load "file:thedeep.com"|', 'wait 1500'); g0.car(d + '/thedeep.car', 4, 1, 1, 0x0190, 9); g0.mk_log(d + '/thedeep.log', 4, [], None)
    F.start('splash', ''); F.sec(5); F.key('SPACE', 5); F.until(lambda: e.pk3('mn_sel')[0] == 0 and e.b('title_mode'), 5); F.end(); e.w(300)
    def go(i):
        for _ in range(9):
            c = e.sel()
            if c == i: break
            F.key('DOWN' if c < i else 'UP', 9)
    F.start('menu', 'Főmenü'); F.sec(2); go(1); F.r(10); F.key('SPACE', 30); F.cap('Új játék: kiképzés, szabad őrjárat, véletlen küldetés, karrier'); F.sec(1.5)
    for _ in range(3): F.key('DOWN', 18)
    F.sec(1); F.key('ESC', 15); go(4) if 0 else None
    for _ in range(4):
        if e.sel() == 4: break
        F.key('DOWN', 9)
    F.cap('Beállítások: minden segítség külön kapcsolható'); F.key('SPACE', 30)
    for _ in range(2):
        go(6); F.r(8); F.key('SPACE', 30)
    F.cap('3. oldal: a valósághű nehézségek is ki-be kapcsolhatók')
    for _ in range(3): F.key('DOWN', 22)
    F.sec(2); F.end(); e.key('ESC', 200); print(e.sel())
if part == 'brief':
    e = game(1024, 'hu', 4, 'vbr', stop='menu'); F = Film(e); e.goto(0); e.key('SPACE', 300); e.key('SPACE', 1500)
    F.start('brief', 'Eligazítás a karrierküldetés előtt, saját zenével'); F.sec(6); F.key('SPACE', 40); F.cap('A parancs: feladat, időkeret, bónuszfeladat'); F.sec(4); F.end()
if part == 'cine':
    s = open('/tmp/dt/cin.py').read(); a = s.index('fr=[]'); sys.argv = ['cin.py', '0', '1024', 'hu']; s = s[:a].replace("'C%d'%sc", "'V%d'%sc"); s = s.replace("e.key('SPACE',2)\n", "e.key('SPACE',300); e.c('clearaudio'); e.key('SPACE',2)\n", 1) if "e.key('SPACE',2)\n" in s else 1/0; exec(s); e.d = d; F = Film(e)
    F.start('cine', 'Karrier 1940-től 1944-ig: animált történelmi jelenetekkel')
    for i in range(480):
        F.r(1)
        if i > 100 and i % 10 == 0 and e.b('scr_n16') != 19: break
    F.end()
print('done', flush=True); e.p.kill()
