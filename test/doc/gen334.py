# manual pictures of BUILD 334: python3 test/doc/gen334.py hu|en   (needs tesztrobot in /tmp/dt, film.py in /tmp/nv)
#  v334_<lang>_hydock.png : the dock's distance and bearing in the hydrophone view
#  v334_<lang>_floor1.png, floor2.png : the bottom in the outside view, running close over it and lying on it
#  v334_<lang>_echo1.png, echo2.png : the echo sounder page with the distance axis, whole scale and zoomed in
import sys, shutil
sys.path.insert(0, '/tmp/nv'); from film import *
lang = sys.argv[1]; e = game(1024, lang, 9, 'g334'); noconv(e); clr(e); calm(e); hour(e, 10)
def out(n): e.shot('t'); shutil.copy(e.d + '/t.png', '/tmp/sub/docs/img/v334_%s_%s.png' % (lang, n))
boat(e, 20000, 48000, 0, 35, 2, 2)
for i, (t, dx, dy) in enumerate(((1, -900, -2500), (3, 300, -1500), (2, 200, -3000))): ship(e, i, t, 20000 + dx, 48000 + dy, 64, 8)
e.w(150); quiet(e); e.w(80); out('hydock'); clr(e)
e.key('V', 40)
def bottom(d, f, spd, tel):
    boat(e, 20000, 48000, 0, d, spd, tel); e.w(20); quiet(e); boat(e, 20000, 48000, 0, d, spd, tel); e.poke('floor_d', f); e.poke('ext_ys_old', 0xFE); e.w(25)
bottom(38, 46, 3, 2); out('floor1'); bottom(45, 45, 0, 1); out('floor2'); e.key('V', 40)
b = []; dm = []; od = 0                 # a run of 17 minutes: slow, faster, slow over a bank
for i in range(128):
    if i % 16 == 0: dm += [od & 255, od >> 8]
    od += 33 * (3 if i < 40 else 6 if i < 95 else 2)
    f = 92 - 44 * math.exp(-((i - 78) / 22) ** 2) - (26 / (1 + math.exp((60 - i) / 3)) if i > 40 else 0) * 0.4 + (i * 7 % 3)
    b += [int(f), int(18 + 14 / (1 + math.exp((45 - i) / 4)))]
boat(e, 20000, 48000, 0, b[-1], 2, 2); e.w(30)
for k in range(0, 256, 64): e.poke('echo_buf+%d' % k, *b[k:k + 64])
e.poke('echo_dm', *dm); e.poke('echo_od', od & 255, od >> 8); e.poke('echo_n', 128); e.poke('echo_pos', 0); e.poke('floor_d', b[-2]); e.poke('sub_depth', 0, b[-1]); e.poke('echo_on', 1); e.poke('ech_z', 0)
e.key('L', 80); out('echo1'); e.key('T', 40); e.key('T', 40); out('echo2'); e.p.kill()
