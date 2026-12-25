# manual pictures of BUILD 295: v95_<lang>_{prog,flag,rep1,rep2,fail,code,ordc,bdone,cleft,hlog}.png
# parts (independent, run them side by side): python3 test/doc/gen95.py hu|en flag|rep|code|msg    needs /tmp/dt/nlib.py (tesztrobot)
import sys, math, random, shutil
sys.path.insert(0, '/tmp/dt'); from nlib import *
lang, part = sys.argv[1], sys.argv[2]
IMG = '/tmp/sub/docs/img/v95_%s_' % lang
def save(e, n): e.shot(n); shutil.copy(e.d + '/%s.png' % n, IMG + n + '.png')
if part == 'flag':                                       # PROGRESS menu, MY JOLLY ROGER after 18 missions
    e = game(1024, lang, 18, 'g95f', stop='menu'); r = random.Random(7)
    b = bytearray(b'BALAZS    ' + b'\x11\x22'); mi = open('/tmp/sub/build/dat/missions.bin', 'rb').read()
    for i in range(35):
        if i >= 18: b += bytes(4); continue
        a, w, p = r.randint(0, 3), r.choice((0, 0, 1, 1, 2)), r.choice((0, 0, 0, 1)); t = a * 48 + w * 15; v = t | w << 13
        b += bytes([v & 255, v >> 8, (a + w) | p << 5, 1 | (128 if i in (4, 6, 11, 16) else 0)])
    for o, v in ((0, 74), (11, 31)):                     # torpedoes, hits of the career (BUILD 297)
        for i in range(11): b[12 + 4 * (o + i) + 1] |= (v >> i & 1) << 4
    open(e.d + '/thedeep.log', 'wb').write(b)
    e.goto(3); e.key('SPACE', 300); e.goto(2); save(e, 'prog'); e.key('SPACE', 1300); save(e, 'flag')
elif part == 'rep':                                      # replay after a won mission, fail page
    e = game(1024, lang, 4, 'g95r'); n = 90; pts = []; r = random.Random(5)
    W = [(16, 238), (30, 238), (40, 230), (52, 213), (66, 205), (84, 208), (91, 220), (82, 231), (62, 235), (40, 240), (22, 239)]
    L = [0]
    for p, q in zip(W, W[1:]): L.append(L[-1] + math.hypot(q[0] - p[0], q[1] - p[1]))
    for i in range(n):                                   # an even speed along the way points, corners rounded
        q = [0, 0]
        for d in (-5, -2.5, 0, 2.5, 5):
            s = min(max(L[-1] * i / (n - 1) + d, 0), L[-1]); k = max(j for j in range(len(W) - 1) if L[j] <= s)
            f = (s - L[k]) / (L[k + 1] - L[k]); q = [q[j] + (W[k][j] + f * (W[k + 1][j] - W[k][j])) / 5 for j in (0, 1)]
        pts += [round(q[0]), round(q[1])]
    ev = []
    for i, t in [(28, 0), (29, 1), (30, 0), (31, 2), (36, 4), (44, 0), (46, 1), (47, 5), (58, 4), (60, 3), (70, 0), (71, 2), (72, 6)]:
        ev += [i + 1, t, min(255, pts[2 * i] + (4 if t in (1, 2) else 0)), pts[2 * i + 1]]
    def route():
        e.poke('rt_p', *pts); e.poke('rt_ev', *ev); e.poke('rt_n', n, 13, 1, 0, 4, 4); e.poke('mis_elapsed', 0x68, 1); pos(e, pts[-2] * 256 + 128, pts[-1] * 256 + 128)
    route(); e.poke('mis_result', 1); e.w(900); e.key('SPACE', 60)
    e.w(2500); save(e, 'rep2'); e.key('R', 330); save(e, 'rep1'); e.key('SPACE', 300); e.p.kill()
    e = game(1024, lang, 4, 'g95l'); route(); e.poke('damage', 100); e.w(1100); save(e, 'fail')
elif part == 'code':                                     # mission code page, orders with the code
    e = game(1024, lang, None, 'g95c', stop='menu'); e.goto(0); e.key('SPACE', 400); e.goto(2); e.key('SPACE', 400)
    for c in 'CETW': e.key(c, 30)
    save(e, 'code'); e.key('SPACE', 700)
    for i in range(3):
        e.shot('q'); from PIL import Image
        q = Image.open(e.d + '/q.png').convert('RGB').getpixel((300, 180))
        if q[0] < 40 and q[1] < 40 and q[2] > 60: break
        e.key('SPACE', 500)
    save(e, 'ordc')
else:                                                    # the two radio messages, H page
    e = game(1024, lang, 4, 'g95m'); path = lambda t: (int(30000 + 14000 * math.sin(t / 60)), int(36000 - 90 * t))
    e.poke('conv_wait', 0xF0, 0x7F); e.w(700)
    def ship(i, ty, x, y):
        b = 'ships+%d'; o = i * 34
        for k, v in ((0, (ty, 0)), (3, (x & 255, x >> 8)), (6, (y & 255, y >> 8)), (8, (0,)), (30, (40,)), (32, (1,)), (12, (0,)), (13, (0, 0))): e.poke(b % (o + k), *v)
    def surf():
        warp(e, 2, path); clean(e); e.poke('sub_depth', 0, 0); e.poke('ballast', 0); e.w(60)
    def until(w, n=160):                                 # the message is on the line now: rl_n grew
        c = e.b('rl_n')
        for _ in range(n):
            if e.b('rl_n') != c: return
            e.w(15)
        print('no message', w)
    e.poke('rc_t', 30, 0x85); e.poke('ships+0', 0); ship(0, 1, 65450, 30000); until('cleft'); e.w(40); save(e, 'cleft'); e.w(700)
    warp(e, 7, path); e.poke('mis_state', 1); warp(e, 3, path); e.w(900)
    e.poke('kills+3', 1); e.poke('score_n', 2); until('bdone'); e.w(40); save(e, 'bdone'); e.w(500)
    e.key('H', 600); save(e, 'hlog')
print(lang, part, 'ok'); e.p.kill()
