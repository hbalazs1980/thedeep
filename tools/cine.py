# exec'd from gen.py (after music.py): the animated history scenes (src/cine.asm), 2026-12-23.
# A scene = a clean background (160 x 152, 19 bands: 5 own colours a band, 3 colours shared by
# the whole scene, 8 fixed ones from the Nick BIAS), moving sprites (only shared + bias colours)
# and a list of timed events.  Everything is drawn here in RGB at 640 x 304 (one picture pixel =
# 4 x 2) and reduced.  Output: zcNb / zcNs / zcNt.bin (see cine.asm), gen/cinetxt.inc, ztunes.inc.
# Scene scripts: tools/cinescn.py.
from PIL import Image as _Im, ImageDraw as _Dr
import math as _m, random as _r

CI_TPS = 25                             # steps a second (ci_loop)
CI_SPA, CI_SPB = 0x4000 - 12160, 0x3A00 - 12160 - 152   # sprite room in SEG_VB / SEG_VA
CI_BASE, CI_TMAX = 0x978F, 1933         # zcNt lies after the code of cine.asm (ci_data; both checked in main.asm)
KEY = (255, 0, 254)                     # transparent in sprites
GA, GB = (1, 255, 2), (2, 255, 1)       # glints on the water: slots 3 / 4 of the band, exchanged by swap()

def nrgb(v):                            # Nick colour byte -> RGB
    r = (v & 1) << 2 | (v >> 3 & 1) << 1 | v >> 6 & 1
    g = (v >> 1 & 1) << 2 | (v >> 4 & 1) << 1 | v >> 7 & 1
    b = (v >> 2 & 1) << 1 | v >> 5 & 1
    return (r * 255 // 7, g * 255 // 7, b * 255 // 3)
NRGB = [nrgb(v) for v in range(256)]
def cdist(a, b):                        # rough eye weights
    return 3 * (a[0] - b[0]) ** 2 + 5 * (a[1] - b[1]) ** 2 + 2 * (a[2] - b[2]) ** 2
_ncache = {}
def nearest(c, pal):                    # index in pal (a tuple of Nick bytes)
    k = (c, pal)
    if k not in _ncache:
        _ncache[k] = min(range(len(pal)), key=lambda i: cdist(c, NRGB[pal[i]]))
    return _ncache[k]
ALLN = tuple(range(256))
BAY = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]

class Pic:                              # a drawing at 640 x 304 (or a sprite of any size)
    def __init__(s, w=640, h=304, bg=(0, 0, 0)):
        s.w, s.h = w, h
        s.im = _Im.new('RGB', (w, h), bg); s.d = _Dr.Draw(s.im)
    def grad(s, y0, y1, *cols):         # vertical gradient through the colours
        for y in range(y0, y1):
            t = (y - y0) / max(1, y1 - y0 - 1) * (len(cols) - 1)
            i = min(int(t), len(cols) - 2); f = t - i if len(cols) > 1 else 0
            c = tuple(int(cols[i][k] + (cols[i + 1][k] - cols[i][k]) * f) for k in range(3))
            s.d.line([(0, y), (s.w, y)], fill=c)
    def r(s, x0, y0, x1, y1, c): s.d.rectangle([x0, y0, x1 - 1, y1 - 1], fill=c)
    def p(s, pts, c): s.d.polygon(pts, fill=c)
    def e(s, x0, y0, x1, y1, c): s.d.ellipse([x0, y0, x1, y1], fill=c)
    def l(s, pts, c, w=2): s.d.line(pts, fill=c, width=w)

class Scene:
    def __init__(s, bias, own, tune):   # own: 3 RGB colours; bias: Nick bias 0..31
        s.bias, s.tune = bias, tune
        s.own = [nearest(c, ALLN) for c in own]
        s.shared = tuple(s.own + [bias * 8 + i for i in range(8)])
        s.frames, s.spr, s.ev, s.txt = [], {}, [], []
        s.t = 0
    # ---- background
    def background(s, pic, dither=9, ga=None, gb=None):
        im = pic.im.resize((PW, PH), _Im.BOX); px = im.load()
        raw = pic.im.load(); gl = {}
        for y in range(PH):
            for x in range(PW):
                q = [raw[4 * x + i, 2 * y + j] for i in range(4) for j in range(2)]
                if q.count(GA) >= 3: gl[x, y] = 3
                elif q.count(GB) >= 3: gl[x, y] = 4
                elif GA in q or GB in q:
                    k = [c for c in q if c != GA and c != GB]; px[x, y] = tuple(sum(v[i] for v in k) // len(k) for i in range(3))
        out, pals, s.view = [], [], _Im.new('RGB', (PW, PH))
        vp = s.view.load()
        for b in range(NB):
            rows = range(b * 8, b * 8 + 8)
            cnt = {}
            for y in rows:
                for x in range(PW):
                    if (x, y) in gl: continue
                    c = px[x, y]; c = (c[0] & 0xF8, c[1] & 0xF8, c[2] & 0xF0)
                    cnt[c] = cnt.get(c, 0) + 1
            err = {c: min(cdist(c, NRGB[v]) for v in s.shared) for c in cnt}
            cand = {nearest(c, ALLN) for c in cnt}
            cand |= {nearest(tuple(max(0, min(255, k + d)) for k in c), ALLN) for c in cnt for d in (-24, 24)}
            pal = []
            has = any((x, y) in gl for y in rows for x in range(PW))
            for _ in range(3 if has else 5):
                best = min(sorted(cand), key=lambda v: sum(n * min(err[c], cdist(c, NRGB[v])) for c, n in cnt.items()))
                pal.append(best)
                err = {c: min(err[c], cdist(c, NRGB[best])) for c in cnt}
            if has: pal += [nearest(ga, ALLN), nearest(gb, ALLN)]
            free = tuple(pal[:3]) * 2 if has else tuple(pal)     # glint colours are for glints only
            free = free[:5] + s.shared
            pal = tuple(pal) + s.shared
            for y in rows:
                v = []
                for x in range(PW):
                    q = (BAY[y & 3][x & 3] - 7.5) / 7.5 * dither
                    c = tuple(max(0, min(255, int(k + q))) for k in px[x, y])
                    i = gl.get((x, y)) or nearest((c[0] & 0xFC, c[1] & 0xFC, c[2] & 0xFC), free); v.append(i); vp[x, y] = NRGB[pal[i]]
                out += [enc16(v[x], v[x + 1]) for x in range(0, PW, 2)]
            pals += list(pal[:8])
        s.bg, s.pals = out, pals
    # ---- sprites: name, list of frames (Pic with KEY background), odd = also shifted by a pixel
    def sprite(s, name, pics, odd=True):
        base = len(s.frames)
        for pic in pics:
            for sh in ((0, 1) if odd else (0,)):
                s.frames.append(s.pack(pic, sh))
        s.spr[name] = (base, len(pics), odd, pics[0].w // 4, pics[0].h // 2)
    def pack(s, pic, sh):
        w, h = pic.w // 4 + sh, pic.h // 2
        w += w & 1
        px = pic.im.load(); g = [[-1] * w for _ in range(h)]
        for y in range(h):
            for x in range(pic.w // 4):
                q = [px[4 * x + i, 2 * y + j] for i in range(4) for j in range(2)]
                k = [c for c in q if c != KEY]
                if len(k) >= 4:
                    c = tuple(sum(v[i] for v in k) // len(k) for i in range(3))
                    g[y][x + sh] = 5 + nearest(c, s.shared)
        while h > 1 and all(v < 0 for v in g[h - 1]): h -= 1        # empty rows below
        b = []
        for y in range(h):
            skip, run, row = 0, [], []
            def flush():
                nonlocal run
                while run:                       # equal bytes in a row (3 or more): C0 + n, the byte
                    n = 1
                    while n < min(63, len(run)) and run[n] == run[0]: n += 1
                    if n >= 3: row.extend((0xC0 + n, run[0])); run = run[n:]; continue
                    n = 1
                    while n < min(63, len(run)) and len(set(run[n:n + 3])) + (n + 3 > len(run)) > 1: n += 1
                    row.append(0x80 + n); row.extend(run[:n]); run = run[n:]
            for x in range(0, w, 2):
                a, c = g[y][x], g[y][x + 1]
                if a < 0 and c < 0:
                    flush(); skip += 1; continue
                if skip: row.append(skip); skip = 0
                if a >= 0 and c >= 0: run.append(enc16(a, c))
                else:
                    flush()
                    row += [0xC0, enc16(15 if a < 0 else 0, 15 if c < 0 else 0), enc16(max(a, 0), max(c, 0))]
            flush(); b += row + [0]
        return w // 2, h, b
    # ---- events; times in seconds, positions in picture pixels (160 x 152), speeds in pixels a second
    def at(s, t, *b): assert b[0] != 9 or len(b) == b[3] + 4 <= 68; s.ev.append((round(t * CI_TPS), len(s.ev), list(b)))
    def act(s, t, slot, name, x, y, vx=0, vy=0, fps=0, mode=0, start=0):
        base, n, odd, w, h = s.spr[name]
        n = n - start if fps else 1           # start > 0: that part of the frames only (sinking, once)
        i16 = lambda v: [int(round(v)) & 255, int(round(v)) >> 8 & 255]
        assert -128 <= x < 256 and 0 <= y < 152, (name, x, y)
        s.at(t, 1, slot, 1 if odd else 0, base + start * (2 if odd else 1), n, max(1, round(CI_TPS / fps)) if fps else 255, mode,
             *i16(x * 128), *i16(y * 128), *i16(vx * 128 / CI_TPS), *i16(vy * 128 / CI_TPS))
    def move(s, t, slot, vx, vy):
        i16 = lambda v: [int(round(v)) & 255, int(round(v)) >> 8 & 255]
        s.at(t, 6, slot, *i16(vx * 128 / CI_TPS), *i16(vy * 128 / CI_TPS))
    def kill(s, t, slot): s.at(t, 2, slot)
    def snd(s, t, fx, pan=0): s.at(t, 3, fx, pan)
    def colour(s, t, b0, n, idx, c): s.at(t, 4, b0, n, idx, c if isinstance(c, int) else nearest(c, ALLN))
    def flash(s, t, b0, n, idx, c, dt=0.12):     # one colour of the bands, then back
        s.colour(t, b0, n, idx, c)
        for b in range(b0, b0 + n): s.colour(t + dt, b, 1, idx, s.pals[b * 8 + idx])
    def swap(s, t, period, b0, n, idx): s.at(t, 7, period, b0, n, idx)
    def text(s, t, title, hu, en):
        k = len(s.txt); s.txt.append((title, hu, en))
        if k: s.at(t, 5, k)                       # text 0 is shown while loading
    def end(s, t): s.at(t, 0)
    # ---- output
    def write(s, n):
        a, b, c, tab = [], [], [], []             # c: the intro only, in the segment of code2 (bit 14)
        for w_, h, d in s.frames:
            if len(a) + len(d) <= CI_SPA: p = 12160 + len(a); a += d
            elif len(b) + len(d) <= CI_SPB: p = 0x8000 + 12160 + 152 + len(b); b += d
            else: p = 0x4000 + len(c); c += d
            tab += [p & 255, p >> 8, w_, h]
        ev, last = [], 0
        for t, _, d in sorted(s.ev, key=lambda e: e[:2]):
            while t - last > 255: ev += [255, 8]; last += 255
            ev += [t - last] + d; last = t
        base = CI_BASE; o = 10
        blob = tab + ev
        p_tab, p_ev = base + o, base + o + len(tab)
        o += len(blob); tt = []
        for lang in (0, 1):
            ptr = []
            for title, hu, en in s.txt:
                ptr.append(base + o + 0)
                q = [2] + enc(title[lang]) + [0] if title[lang] else []
                for ln in (hu, en)[lang]:
                    assert len(ln) <= 40, (n, len(ln), ln)
                    q += [1] + enc(ln) + [0]
                q += [255]; blob += q; o += len(q)
            tt.append(base + o)
            for p in ptr: blob += [p & 255, p >> 8]; o += 2
        assert len(c) <= 0x4000 and (n == 8 or not c), ('sprites', n, len(c))
        if c: wbin('zc%dx.bin' % n, c)
        out = []
        for v in (p_tab, p_ev, tt[0], tt[1]): out += [v & 255, v >> 8]
        out += [s.bias, s.tune] + blob
        assert len(out) <= CI_TMAX, ('table', n, len(out))
        wbin('zc%dt.bin' % n, out); wbin('zc%ds.bin' % n, a or [0]); wbin('zc%db.bin' % n, s.bg + s.pals + b)
        s.view.resize((640, 304), _Im.NEAREST).save(os.path.join(OUT, 'cine%d_preview.png' % n))
        print('scene %d: sprites %d + %d + %d, table %d bytes' % (n, len(a), len(b), len(c), len(out)))

def spic(w, h): return Pic(w, h, KEY)
SCENES = []
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'cinescn.py'), encoding='utf-8').read())
for _i, _s in enumerate(SCENES): _s.write(_i)
_zt = [x for i in range(8) for x in [i]]
w('cinetxt.inc', ['CINE_BASE equ %d' % CI_BASE, 'CI_SEA equ %d' % nearest((0, 0, 85), ALLN), 'CI_DIM equ %d' % nearest((73, 109, 170), ALLN), 'CINE_TMAX equ %d' % CI_TMAX] + sum([['z_n%d_hu: db ' % i + ','.join(map(str, enc(NAMESZ[i][0]) + [0])),
                       'z_n%d_en: db ' % i + ','.join(map(str, enc(NAMESZ[i][1]) + [0]))] for i in range(9)], []) +
  ['z_menu_hu: db ' + ','.join(map(str, enc('TÖRTÉNELEM') + [0])), 'z_menu_en: db ' + ','.join(map(str, enc('HISTORY') + [0]))])
# tunes of the scenes, like the in-mission ones: assembled at tune_buf
zl = []
CXS = '''; end of the intro (ci_c2 in cine.asm): the way back to code2.  EXOS writes FIXBIAS from its own variable (28) in every
; frame while it reads: the last picture keeps its colours only if that variable is ours for so long (Balazs 2026-12-29:
; "befeketedik a hajo kornyeke").  Here in page 0/1, because EXOS takes page 2
ci_cx:  call exos_enter
        xor a
        ld (isr_on),a           ; dat_load: EXOS has the machine already
        ld a,(scr_bias)
        add a,a
        add a,a
        add a,a
        call .var
.l:     ld a,(seg_x)
        ld b,a
        ld a,D_CODE2
        ld hl,WIN
        call dat_load
        jr nz,.l
        call .var               ; A = 0
        ld a,1
        ld (isr_on),a
        jp exos_leave
.var:   ld d,a
        ld bc,0x011C            ; write variable 28, BIAS_VID
        EXOS 16
        ret'''.split('\n')
for i, (unit, v1, v2, m, b) in enumerate(ZTUNES):
    sm, sb = seq(m, unit), seq(b, unit)
    assert sum(sm[1::2]) == sum(sb[1::2]), ('ztune', i, sum(sm[1::2]) // unit, sum(sb[1::2]) // unit)
    zl += ['        ORG tune_buf', 'zt%d:' % i, '    db %d,%d' % (v1, v2), '    dw .m, .b', '.m:'] + dbrow(sm + [0xFF], 16) + \
          ['.b:'] + dbrow(sb + [0xFF], 16) + ['zt%d_end:' % i,
          '        SAVEBIN "../build/dat/ztune%d.bin",zt%d,zt%d_end-zt%d' % (i, i, i, i),
          '        ASSERT zt%d_end-zt%d <= TUNE_SZ' % (i, i)]
zl += ['        ORG tune_buf', 'zt%d:' % len(ZTUNES), '    db 0,0', '    dw .m, .m', '.m: db 0xFE'] + CXS + ['zt%d_end:' % len(ZTUNES),
       '        SAVEBIN "../build/dat/ztune%d.bin",zt%d,zt%d_end-zt%d' % ((len(ZTUNES),) * 4), '        ASSERT zt%d_end-zt%d <= TUNE_SZ' % ((len(ZTUNES),) * 2)]
w('ztunes.inc', zl)
