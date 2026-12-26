import sys; from film import *; from spl import *
part = sys.argv[1]; ST = 14 * 34
def stop(e, d, x, y, b=None, sp=0):
    pos(e, x, y); e.poke('sub_spd', 0, sp); e.poke('telegraph', 1 if not sp else 3); e.poke('sub_depth', 0, d); e.poke('sub_vz', 0, 0); e.poke('ballast', 0 if d < 6 else 128); clean(e); e.poke('peri_up', 1)
    if b is not None: h = int(b / 360 * 65536) & 65535; e.poke('sub_head', h & 255, h >> 8); e.poke('peri_rel', 0, 0)
xy = lambda e, k: (e.w16('ships+%d' % (34 * k + 3)), e.w16('ships+%d' % (34 * k + 6)))
if part == 'list':
    e = game(1024, 'hu', 9, 'vls', stop='menu'); setlog(e, (0, 2)); F = Film(e); e.goto(0); e.w(60)
    F.start('list', 'Különleges bevetések: hat egyedi feladat, élő karrierrel'); F.r(15); F.key('SPACE', 35); F.key('DOWN', 25); F.key('SPACE', 50); F.key('DOWN', 40); F.key('DOWN', 40); F.end()
if part == 'photo':
    e = sp(2, 1024, 'hu', (0,), name='vph'); F = Film(e); e.poke('zoom', 1); x, y = xy(e, 0)
    for _ in range(4): stop(e, 11, x, y + 2400, 0); e.w(40)
    quiet(e); stop(e, 11, x, y + 2400, 0); F.start('photo', 'ENTER: fénykép a horgonyzó hajókról, a periszkópon át'); F.sec(3); n = e.b('ships+%d' % (ST + 1)); F.key('ENTER', 90); print(n, e.b('ships+%d' % (ST + 1))); F.end()
if part == 'mines':
    e = sp(1, 1024, 'hu', (), name='vmi'); F = Film(e); lx, ly, lh = 40000, 2400, 180; ux, uy = math.sin(math.radians(lh)), -math.cos(math.radians(lh)); cx, cy = lx + ux * 9000, ly + uy * 9000
    for i in range(7):
        o = (i - 3.5) * 110; e.poke('ships+%d' % (ST + 2), 0); stop(e, 12, int(cx - uy * o), int(cy + ux * o), lh + 90)
        if i < 6: e.w(20); e.key('ENTER', 40)
    e.key('V', 40); quiet(e); e.poke('ships+%d' % (ST + 2), 0); F.start('mines', 'Aknamezőt telepítünk a konvoj útjára. ENTER: egy akna'); F.sec(2); F.key('ENTER', 70); print(e.b('ships+%d' % (ST + 53))); F.key('V', 5); F.key('TAB', 50); 
    for _ in range(3): F.key('N', 40)
    F.sec(1); F.end()
if part == 'char':
    e = sp(3, 1024, 'hu', (), name='vch'); F = Film(e); P = lambda: stop(e, 4, 9900, 12200, 0); P(); e.w(60); P(); quiet(e); 
    F.start('char', 'Emberi torpedók: a kikötő előtt vízre szállnak a búvárok'); F.sec(3); F.key('ENTER', 120); print(e.b('ships+%d' % (ST + 56))); F.end()
    def wait(n, d, y, m):
        for i in range(m):
            stop(e, d, 9900, y); 
            if e.b('ships+%d' % (ST + 56)) >= n: return True
            e.poke('time_scale', 4); e.w(25)
    print(wait(2, 4, 12200, 300)); f = lambda: stop(e, 11, 10400, 9900, 350); T = lambda: e.peek('ships+%d' % (ST + 56), 3)
    for i in range(900):                                      # until just before the charges go off
        t = T(); stop(e, 30, 9900, 14500)
        if t[0] != 2: break
        if t[1] <= 1: break
        e.poke('time_scale', 4 if t[1] > 4 else 2); e.w(12)
        if i % 40 == 0: print(i, t)
    e.poke('time_scale', 0); print(T()); f(); e.w(40); f(); quiet(e); f(); F.start('char2', 'Később: a robbanótöltetek a horgonyzó hajók alatt'); kp = lambda i: i % 5 == 0 and (e.poke('sub_depth', 0, 11), e.poke('sub_vz', 0, 0), e.poke('ballast', 128), clean(e))
    print(F.until(lambda: T()[0] == 3, 700, kp), F.f, T()); F.sec(7, kp); F.end()
if part == 'raid':
    e = sp(5, 1024, 'hu', (3,), name='vhr'); F = Film(e); e.w(60); stop(e, 11, 9900, 9100, 0, 4); e.poke('zoom', 0); quiet(e); stop(e, 11, 9900, int(os.environ.get('GY', '9060')), 0, 4)
    kp = lambda i: i % 5 == 0 and (e.poke('sub_depth', 0, 11), e.poke('sub_vz', 0, 0), e.poke('ballast', 128), clean(e))
    F.start('raid', 'Bent az ellenséges kikötőben: át a háló kapuján'); print(F.until(lambda: e.b('ships+%d' % (ST + 54)) == 1, 400, kp), F.f); F.sec(4, kp); print(e.b('ships+%d' % (ST + 54)), e.w16('sub_y')); F.end()
    x, y = xy(e, 0); stop(e, 11, x, y + 650, 0); e.poke('reserve', 4); quiet(e); e.poke('ships+32', 1); stop(e, 11, x, y + 650, 0); F.start('raid2', 'Torpedó a horgonyzó hajóra'); F.sec(1.5, kp); F.key('SPACE', 5); e.poke('torps+11', 0)
    print(F.until(lambda: e.b('ships+1') == 2 or e.b('ships') == 0, 700, kp), e.b('ships+1')); F.sec(8, kp); F.end()
print('done', flush=True); e.p.kill()
