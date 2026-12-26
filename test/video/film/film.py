# film.py : records the running game (25 pictures/s + sound) in named segments with captions; e = nlib game
import sys, subprocess, json, math, os
sys.path.insert(0, '/tmp/dt'); sys.path.insert(0, '/tmp/nv'); sys.path.insert(0, '/tmp/bot')
from nlib import *
from emu import K
OUT = '/tmp/nv/seg/'
class Film:
    def __init__(s, e): s.e = e; s.p = None
    def start(s, name, cap=''):
        s.n = name; s.f = 0; s.caps = []; s.cap(cap)
        s.p = subprocess.Popen(['ffmpeg', '-nostdin', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', '768x600', '-r', '25', '-i', '/dev/fd/0', '-c:v', 'libx264rgb', '-qp', '0', '-preset', 'ultrafast', OUT + name + '.mkv'], stdin=subprocess.PIPE)
        s.e.c('clearaudio')
    def cap(s, t): s.caps.append((s.f, t))
    def r(s, n, each=None):
        for i in range(n):
            if each: each(i)
            s.e.c('wait 2', 'shot f.ppm'); b = open(s.e.d + '/f.ppm', 'rb').read(); assert len(b) >= 768 * 600 * 3, len(b)
            s.p.stdin.write(b[-768 * 600 * 3:]); s.f += 1
    def sec(s, t, each=None): s.r(int(t * 25), each)
    def key(s, k, n=10, h=5): s.e.c('down ' + K.get(k, k)); s.r(h); s.e.c('up ' + K.get(k, k)); s.r(n)
    def hold(s, k, n, each=None): s.e.c('down ' + K.get(k, k)); s.r(n, each); s.e.c('up ' + K.get(k, k))
    def until(s, f, n, each=None):
        for i in range(n):
            s.r(1, each)
            if i % 3 == 0 and f(): return True
        return False
    def end(s):
        s.p.stdin.close(); s.p.wait(); s.e.c('wav ' + OUT + s.n + '.wav'); json.dump(dict(n=s.f, caps=s.caps), open(OUT + s.n + '.json', 'w'), ensure_ascii=False)
        print('SEG', s.n, '%.1f s' % (s.f / 25), flush=True); s.p = None
# scene helpers
def clr(e):
    for i in range(16): e.poke('ships+%d' % (34 * i), *[0] * 34)
def noconv(e): e.poke('conv_wait', 0xF0, 0x7F)
def calm(e): e.poke('sea_state', 0); e.poke('fog', 0); e.poke('wx_t', 240)
def boat(e, x, y, hd=0, dep=4, spd=0, tel=1, rel=0):
    pos(e, x, y); e.poke('sub_head', 0, hd & 255); e.poke('sub_spd', 0, spd); e.poke('telegraph', tel); e.poke('sub_depth', 0, dep); e.poke('sub_vz', 0, 0); e.poke('ballast', 0 if dep < 6 else 128); e.poke('peri_rel', 0, rel & 255); clean(e)
def ship(e, k, t, x, y, hd=64, spd=0, st=0, **kw):
    b = 34 * k; e.poke('ships+%d' % b, *[0] * 34)
    for o, v in ((3, (x & 255, x >> 8)), (6, (y & 255, y >> 8)), (8, (hd, hd)), (10, (0, spd)), (20, (0, 8)), (27, (200,)), (30, (40,)), (32, (2,)), (1, (st,))): e.poke('ships+%d' % (b + o), *v)
    for o, v in kw.items(): e.poke('ships+%d' % (b + int(o[1:])), v)
    e.poke('ships+%d' % b, t)
def hour(e, h, m=0, day=None):      # the palette follows the clock with the next minute
    if day is not None: e.poke('clk_day', day)
    e.poke('clk_hour', h); e.poke('clk_min', m - 1 if m else 0); e.poke('clk_sec', 58); e.w(200); e.poke('clk_hour', h); e.poke('clk_min', m); e.poke('clk_sec', 2); e.poke('pal_idx', 255); e.w(100)
def quiet(e): e.w(60); e.poke('msg_timer', 1, 0); e.w(8)
def log(e): return e.b('rl_n'), bytes(e.peek('rl_buf', 36)[2:]).split(b'\0')[0]
def deg(dx, dy): return math.degrees(math.atan2(dx, -dy)) % 360
