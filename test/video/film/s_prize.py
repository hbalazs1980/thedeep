import sys; from film import *; import random
part = sys.argv[1]
if part == 'news':
    e = game(1024, 'hu', 5, 'vnw'); F = Film(e); e.w(300)
    for i in range(5): e.poke('car_log+%d' % (4 * i), 30, 0, 1, 1)
    pts = []; W = [(16, 238), (30, 238), (40, 230), (52, 213), (66, 205), (84, 208), (91, 220), (82, 231), (62, 235), (40, 240), (22, 239)]
    L = [0]
    for p, q in zip(W, W[1:]): L.append(L[-1] + math.hypot(q[0] - p[0], q[1] - p[1]))
    n = 90
    for i in range(n):
        s = L[-1] * i / (n - 1); k = max(j for j in range(len(W) - 1) if L[j] <= s); f = (s - L[k]) / (L[k + 1] - L[k]); pts += [round(W[k][j] + f * (W[k + 1][j] - W[k][j])) for j in (0, 1)]
    ev = []
    for i, t in [(28, 0), (29, 1), (30, 0), (31, 2), (36, 4), (44, 0), (46, 1), (47, 5), (58, 4), (60, 3), (70, 0), (71, 2), (72, 6)]: ev += [i + 1, t, min(255, pts[2 * i] + (4 if t in (1, 2) else 0)), pts[2 * i + 1]]
    e.poke('rt_p', *pts); e.poke('rt_ev', *ev); e.poke('rt_n', n, 13, 1, 0, 4, 4); e.poke('mis_elapsed', 0x68, 1)
    e.poke('score_n', 3); e.poke('score_t', 212, 0); e.poke('kills+1', 2, 1, 0); e.poke('air_k', 1); e.poke('mis_result', 1)
    for _ in range(200):
        e.w(20)
        if e.b('pic_on'): break
    e.w(1000); F.start('deb', 'Küldetés végén: értékelés'); F.sec(4); F.end(); e.key('SPACE', 60); e.w(2500); F.start('route0', 'R: az őrjárat visszajátszása a térképen'); F.sec(2); F.end(); e.key('R', 5); F.start('route', 'Az őrjárat visszajátszása a térképen'); F.sec(12); F.end(); e.shot('r'); e.key('SPACE', 60)
    for i in range(9):
        e.w(260)
        if e.pk3('nw_ty', 4) == [6, 7, 3, 4]: break
        e.key('SPACE', 60)
    e.w(100); F.start('news', 'A korabeli stílusú újság a mi eredményünkről ír'); F.sec(6); F.end()
if part == 'uni':
    e = game(1024, 'hu', 9, 'vun', stop='menu'); F = Film(e)
    open(e.d + '/thedeep.car', 'wb').write(bytes([35] + [0] * 16 + [5, 0xFF, 0x1A, 0x0E, 87, 0])); b = bytearray(b'BALAZS    \x11\x22') + bytes(140)
    for i in range(35): r = random.Random(i); a, w, p = r.randint(1, 3), r.choice((0, 0, 1, 1, 2)), r.choice((0, 0, 0, 1)); t = a * 48 + w * 15; t |= w << 13; o = 12 + 4 * i; b[o:o + 4] = bytes([t & 255, t >> 8 & 0xEF | (16 if i >= 29 else 0), (a + w) | p << 5, 1 | (0x80 if i in (4, 6, 8, 11, 16, 19, 22, 26, 29, 32) else 0)])
    for o_, v in ((0, 210), (11, 88)):
        for i in range(11): b[12 + 4 * (o_ + i) + 1] |= (v >> i & 1) << 4
    open(e.d + '/thedeep.log', 'wb').write(b); e.goto(2); e.key('SPACE', 400); e.key('ESC', 400); e.goto(3); e.key('SPACE', 500); e.goto(1); e.key('SPACE', 900)
    F.start('uni', 'A teljes karrier jutalma: előléptetések, valódi kitüntetések, különleges jelvények'); F.sec(7); F.end(); e.key('SPACE', 500); e.goto(3); e.key('SPACE', 500); e.goto(2); e.key('SPACE', 900)
    F.start('flag', 'Saját Jolly Roger: minden győzelem egy új jel a lobogón'); F.sec(6); F.end()
print('done', flush=True); e.p.kill()
