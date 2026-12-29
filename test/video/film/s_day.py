# weather + convoy attack
import sys; from film import *
part = sys.argv[1]
if part == 'wx':
    e = game(1024, 'hu', 4, 'vwx'); F = Film(e); noconv(e); clr(e); boat(e, 32000, 32000, 0xC0); hour(e, 14)
    for nm, sea, fog, cap in (('wx_calm', 1, 0, 'Változó időjárás: derült idő,'), ('wx_gale', 3, 3, 'vihar esővel,'), ('wx_fog', 0, 1, 'reggelre pedig köd')):
        for _ in range(2): boat(e, 32000, 32000, 0xC0, 4, 5, 2); e.poke('sea_state', sea); e.poke('fog', fog); e.poke('wx_t', 240); hour(e, 14 if sea else 7)
        quiet(e); e.poke('force_full', 2); e.w(20); F.start(nm, cap); F.sec(5); F.end()
if part == 'att':
    e = game(1024, 'hu', 12, 'vat'); F = Film(e); noconv(e); clr(e); calm(e); e.poke('tf_on', 0) if 'tf_on' in e.SYM else 0; hour(e, 11)
    X = 32000; e.poke('peri_up', 1); boat(e, X, X, 0, 12); D = 750
    def conv():
        ship(e, 0, 1, X - 290, X - D, 64, 8, o32=1); ship(e, 1, 2, X - 1100, X - 1300, 64, 8); ship(e, 2, 1, X - 1900, X - 1200, 64, 8); ship(e, 3, 3, X + 900, X - 2300, 64, 8)
    CB={}
    def keep(i):
        v=e.b('cld_bb'); CB[v]=CB.get(v,0)+1
        if i % 5: return
        e.poke('sub_depth', 0, 12); e.poke('sub_vz', 0, 0); e.poke('ballast', 128)
        for k in range(4):
            if e.b('ships+%d' % (34 * k + 1)) == 0: e.poke('ships+%d' % (34 * k + 8), 64, 64); e.poke('ships+%d' % (34 * k + 11), 8); e.poke('ships+%d' % (34 * k + 28), 190)
    sx = lambda k: e.w16('ships+%d' % (34 * k + 3)) - X
    conv(); e.w(60); boat(e, X, X, 0, 12); e.poke('peri_rel', 0, 222); conv(); quiet(e)
    F.start('att', 'Megvan a konvoj! Z / X: forgatjuk a periszkópot'); F.sec(2.5, keep); F.hold('X', 30, keep); F.sec(1, keep); F.key('R', 25)
    print('sx', sx(0), F.f); F.cap('A ▼ jel mutatja, hová kell célozni. Ha a vonalra ér: SPACE')
    F.until(lambda: sx(0) >= -140, 600, keep); print('fire', sx(0), F.f); F.key('SPACE', 10); e.poke('torps+11', 0); F.cap('Torpedó a vízben: a hajó belefut')
    hit = lambda: e.b('ships+1') == 2 or not e.b('torps')
    ok = F.until(hit, 1200, keep); print('hit', ok, e.b('ships+1'), F.f, sx(0)); F.cap('Találat! A teherhajó ég és süllyed'); F.sec(5, keep)
    F.sec(6, keep); print('sink', e.b('ships+12'), e.b('ships')); F.end()
    for i in range(400):
        keep(i * 5); e.w(10)
        if e.b('ships+12') > int(os.environ.get('SK', '70')) or not e.b('ships'): break
    a = deg(sx(0), e.w16('ships+6') - X); e.poke('peri_rel', 0, int(a * 256 / 360) & 255); e.poke('zoom', 1); quiet(e); e.w(10); print('sink', e.b('ships+12'), a)
    print('CB',CB); F.start('sink', 'Kicsivel később: a teherhajó a hullámok alá merül')
    def trk(i):
        keep(i)
        if i % 5 == 0: e.poke('peri_rel', 0, round(deg(sx(0), e.w16('ships+6') - X) * 256 / 360) & 255)
    F.until(lambda: not e.b('ships') or e.b('ships') == 0, 500, trk); F.sec(2, keep); print('end', e.b('ships+12'), F.f, e.w16('score_t')); F.end()
if part == 'dir':                                            # torpedo director 8 9 0
    e = game(1024, 'hu', 12, 'vdi'); F = Film(e); noconv(e); clr(e); calm(e); hour(e, 11); e.poke('peri_up', 1)
    def st(): boat(e, 32000, 32000, 0, 12); e.poke('peri_up', 1); ship(e, 0, 1, 32000, 30000, 85, 0)
    st(); e.w(60); e.key('N', 40); st(); quiet(e); print(e.b('td_f'))
    k2 = lambda i: st() if i % 25 == 0 else None
    F.start('dir', '8, 9, 0: torpedóirányító, a cél adataiból előtartást számol')
    for j in range(5): F.key('28', 45); print('td_f', e.b('td_f'))
    F.sec(2); F.end()
if part == 'nhit':                                           # torpedo hit by night: flash, water column, fire (BUILD 317-319)
    e = game(1024, 'hu', 9, 'vnh'); F = Film(e); noconv(e); clr(e); calm(e); e.poke('tf_on', 0); e.poke('moon0', 16); hour(e, 23)
    X = 32000; st = lambda: (boat(e, X, X, 0, 11), e.poke('peri_up', 1), ship(e, 0, 1, X + 10, X - 1000, 64))
    st(); e.w(60); e.key('N', 40); st(); quiet(e); e.poke('tubes', 255, 255, 255, 255)
    F.start('nhit', 'Éjszakai támadás felszín alól: torpedó indul'); F.sec(1.5); F.key('SPACE', 5); hit = lambda: e.b('ships+33') > 0
    print('hit', F.until(hit, 1500), F.f); F.cap('Találat: a robbanás felvillan, aztán felcsap a vízoszlop'); F.sec(4); F.cap('A hajó kigyullad'); F.sec(6); F.end()
print('done', flush=True); e.p.kill()
