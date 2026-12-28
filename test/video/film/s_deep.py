import sys; from film import *
part = sys.argv[1]; X = 32000
if part == 'dive':
    e = game(1024, 'hu', 4, 'vdv'); F = Film(e); noconv(e); clr(e); calm(e); hour(e, 10); boat(e, X, X, 0, 4, 9, 4); e.poke('ballast', 0); e.w(40); e.key('E', 20); print('engine', e.b('engine')); quiet(e)
    F.start('dive', 'Merülés: elárasztjuk a tartályokat. V: külső nézet'); F.key('V', 40); e.c('down ' + K['DOWN']); F.hold('W', 200); F.sec(12); print('depth', e.b('sub_depth+1')); F.key('V', 5); e.c('up ' + K['DOWN'])
    ship(e, 0, 1, X - 2500, X - 3000, 64, 8); ship(e, 1, 3, X + 1500, X - 4200, 64, 12); ship(e, 2, 2, X + 300, X - 5200, 64, 8)
    F.cap('15 m alatt: hidrofon. Hallgatjuk a hajók csavarzaját'); F.sec(6); F.hold('X', 60); F.sec(2)
    F.end(); e.key('SEMI', 20); e.poke('ships', 0); e.poke('ships+34', 0); e.poke('ships+68', 0)
    for i in range(70): e.poke('sub_depth', 0, 31 + i // 3); e.poke('sub_vz', 0, 0); e.poke('ballast', 128); e.poke('time_scale', 2); e.w(30)
    e.poke('time_scale', 0); e.w(60); quiet(e); F.start('echo', 'L: a mélységmérő kirajzolja a tengerfeneket és a hajónkat'); F.r(10); F.key('L', 150); F.end()
if part == 'bot':
    e = game(1024, 'hu', 4, 'vbo'); F = Film(e); noconv(e); clr(e); calm(e); hour(e, 12); e.w(100); boat(e, 15900, 6700, 192, 36); e.poke('ballast', 190); e.poke('engine', 0); e.key('V', 60); quiet(e)
    F.start('bot', 'Lefekszünk a fenékre: csendben, álló motorral várunk'); print(F.until(lambda: e.b('bt_on'), 500), e.b('sub_depth+1')); F.sec(5); F.end()
if part == 'dc':
    e = game(1024, 'hu', 9, 'vdc'); F = Film(e); noconv(e); clr(e); calm(e); hour(e, 12); e.poke('difficulty', 1)
    boat(e, X, X, 0, 34); e.key('V', 60); boat(e, X, X, 0, 34)
    def esc(k, dx, dy, hd): ship(e, k, 3, X + dx, X + dy, hd, 14, 1, o13=X & 255, o14=X >> 8, o15=X & 255, o16=X >> 8, o28=0, o27=0)
    esc(0, 0, -260, 128); quiet(e)
    def keep(i):
        if i % 5 == 0:
            e.poke('sub_depth', 0, 34); e.poke('sub_vz', 0, 0); e.poke('ballast', 128); e.poke('oxygen', 0xFF, 0xFF)
            if hunt and e.b('ships+1') == 1: e.poke('ships+28', 0); e.poke('ships+13', X & 255, X >> 8, X & 255, X >> 8)
        c = e.peek('sec_cond', 6)                                 # damage = sum(100-c)/2: she must not sink in the film
        if min(c) < 65: e.poke('sec_cond', *[max(v, 65) for v in c])
    hunt = True; F.start('dc', 'Halljuk a csavarzajt: egy romboló halad el felettünk'); L = []
    def tr():
        L.append((F.f, e.b('ships+1'), e.w16('ships+3') - X, e.w16('ships+6') - X, e.b('damage'), e.peek('sec_cond', 6))); return False
    F.until(lambda: tr() or e.b('damage') > 8, 700, keep); F.cap('Mélységi bombák! Ahol robbannak, ott sérül meg a hajó'); 
    def drop(k, al, ab, st): x, y = X + ab, X - al; e.poke('dcs+%d' % (8 * k), 1, 6, st, x & 255, x >> 8, 0, y & 255, y >> 8)
    F.sec(1, keep)                                                # the rest of her pattern, as she runs along above us
    for k, (al, ab, st) in enumerate(((4, 5, 28), (-10, -4, 37), (-22, 4, 32), (-34, -4, 40))): drop(4 + k, al, ab, st); F.r(22, keep)
    for q in range(4): F.sec(4, keep); tr()
    print(*L[::12], sep='\n'); print(L[-1])
    F.cap('5: olajat lökünk ki, hogy azt higgyék, elsüllyedtünk'); hunt = False; n = e.b('rl_n'); F.key('5' if 0 else 'K5', 20); F.sec(12, keep); tr(); print(L[-1]); F.cap('D: a hajó állapota részenként, 100% az ép'); F.key('D', 125); F.end()
print('done', flush=True); e.p.kill()
