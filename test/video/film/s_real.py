# realism scenes (BUILD 323-331): distant torpedo hit, oil trail, dead reckoning
import sys; from film import *
part = sys.argv[1]; X = 32000
if part == 'far':
    e = game(1024, 'hu', 9, 'vfa'); F = Film(e); noconv(e); clr(e); calm(e); e.poke('tf_on', 0); hour(e, 11); D = 3300
    def st():
        boat(e, X, X, 0, 12); e.poke('peri_up', 1)
        for k, (t, dx, dy) in enumerate(((1, 60, -D), (2, -700, -D - 300), (1, 800, -D - 500))): ship(e, k, t, X + dx, X + dy, 64, 0)
    st(); e.w(60); st(); quiet(e)
    F.start('far', 'Torpedótalálat 3 km-ről nézve: felvillanás, vízoszlop'); F.sec(2); e.poke('ships+32', 1); e.poke('ships+29', 128); e.poke('ships+33', 30); F.sec(4); F.cap('Messziről is látszik a tűz és a füst'); F.sec(1.5); F.key('N', 100); F.sec(2); F.end()
if part == 'oil':
    e = game(1024, 'hu', 9, 'voi'); F = Film(e); noconv(e); clr(e); calm(e); hour(e, 11)
    def st(): boat(e, X, X, 64, 34, 3, 2); ship(e, 0, 3, X - 170, X - 5, 64, 13); e.poke('ships+28', 190)
    e.poke('oil_sw', 8); st(); e.poke('sec_cond+3', 40); e.key('V', 60); e.w(100); st(); e.poke('sec_cond+3', 40); e.poke('damage', 30); quiet(e)
    kp = lambda i: i % 5 == 0 and (e.poke('sub_depth', 0, 34), e.poke('sub_vz', 0, 0), e.poke('ballast', 128), e.poke('sec_cond+3', 40), e.poke('damage', 30))
    F.start('oil', 'A sérült hajóból olaj szivárog, és a felszínen elárul minket'); F.sec(8, kp); F.end()
if part == 'dr':
    e = game(1024, 'hu', 9, 'vdr'); F = Film(e); noconv(e); clr(e); calm(e); hour(e, 23); e.poke('dr_sw', 16); x, y = 24000, 30000
    boat(e, x, y, 48, 30, 3, 1); e.poke('dr_x', 0x30, 0x11); e.poke('dr_y', 0x40, 0x0B); e.poke('dr_n', 0); e.w(60); quiet(e)
    F.start('dr1', 'Mélyben a térkép csak a becsült helyünket mutatja'); F.sec(1.5); F.key('TAB', 100); F.key('TAB', 10); F.end()
    boat(e, x, y, 48, 3, 0, 1); e.poke('ballast', 0); e.w(60); calm(e); e.poke('dr_n', 2); e.poke('clk_sec', 40); quiet(e); print('dr_n', e.b('dr_n'))
    F.start('dr2', 'Felszínen a csillagokból új helyzetpontot mérünk'); n0 = e.b('dr_n')
    print(F.until(lambda: e.b('dr_n') >= 3, 500), F.f, n0); F.sec(2.5); F.cap('A térképen a javított helyzet'); F.key('TAB', 100); F.end()
print('done', flush=True); e.p.kill()
