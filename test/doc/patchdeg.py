# 2026-12-27 (BUILD 330): degrees with one decimal.  Redraws the bearings in the older manual pictures
# with the game's own font, in the places where the new game writes them, instead of shooting some
# 400 pictures again.  The old number came from a whole byte angle (256 steps), so each value stands
# for one angle only: 049 = 35/256 turns = 49,2 degrees; that is what is written.
# python3 test/doc/patchdeg.py scan|fix [names]
import sys, os, re, glob
import numpy as np
from PIL import Image
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..') + '/'
I = R + 'docs/img/'
def sym(n): return int(re.search(r'^%s: EQU 0x(\w+)' % n, open(R + 'build/m.sym').read(), re.M)[1], 16)
_c = open(R + 'build/thedeep.com', 'rb').read()
# the file begins with the 16 byte EXOS header
def _font():
    a = sym('font_data') - 0xF0
    return _c[a:a + 78 * 8 + 64]
F = _font()
CH = [chr(c) for c in range(32, 91)] + list('ÁÉÍÓÖŐÚÜŰ') + ['°', '█', '▲', '▼', '◄', '►', '|', '▒', '_', '·']
def mask(ch, s=2):
    i = CH.index(ch); b = np.unpackbits(np.frombuffer(F[i * 8:i * 8 + 8], np.uint8)).reshape(8, 8).astype(bool)
    return b.repeat(s, 0).repeat(s, 1)
M = {(c, s): mask(c, s) for c in CH for s in (1, 2, 3, 4)}
def isch(a, x, y, c, s, fg=None):                  # the character c with its cell at x, y -> its colour
    n = 8 * s; q = a[y:y + n, x:x + n]
    if x < 0 or y < 0 or q.shape != (n, n): return None
    m = M[c, s]; f = q[m][0] if fg is None else fg
    if (q[m] != f).any() or (q[~m] == f).any(): return None
    return f
def deg(v):                                        # whole degrees of a byte angle -> '049,2'
    b = [k for k in range(256) if k * 360 // 256 == v]
    if not b: return None
    t = b[0] * 3600 // 256; return '%03d,%d' % (t // 10, t % 10)
def text(a, x, y, s, fg, step=1, n=40):            # characters from x on
    o = ''; k = 8 * s
    for i in range(n):
        x1 = x + i * step * k
        if x1 < 0 or x1 + k > a.shape[1]: break
        for c in CH:
            if c != ' ' and isch(a, x1, y, c, s, fg) is not None: break
        else: c = ' ' if not (a[y:y + k, x1:x1 + k] == fg).any() else None
        if c is None: break
        o += c
    return o if step > 0 else o[::-1]
def load(p):
    r = np.asarray(Image.open(p).convert('RGB')).astype(np.uint32); return r[..., 0] << 16 | r[..., 1] << 8 | r[..., 2]
def hits(a, s):                                    # all "ddd°"
    if min(a.shape) < 8 * s + 4: return []
    m = M['°', s]; n = 8 * s; H, W = a.shape; ys, xs = np.nonzero(m); y0, x0 = ys[0], xs[0]; f = a[y0:H - n + y0 + 1, x0:W - n + x0 + 1]; ok = np.ones(f.shape, bool)
    for y, x in zip(ys, xs): ok &= a[y:y + f.shape[0], x:x + f.shape[1]] == f
    for y, x in zip(*np.nonzero(~m)): ok &= a[y:y + f.shape[0], x:x + f.shape[1]] != f
    o = []
    for y, x in zip(*np.nonzero(ok)):
        fg = a[y + y0, x + x0]; t = text(a, x - n, y, s, fg, -1, 3)
        if re.fullmatch(r'\d{2,3}| \d\d| {2}\d', t): o.append((x, y, fg, t))
    return o
def compass(a, s=2, x=None):                       # the three digits under the compass (x = its column 16)
    if x is None:
        if a.shape != (600, 768): return None
        x = 64 + 16 * 16
    k = 8 * s
    for y in range(int(a.shape[0] * .4), a.shape[0] - k, 2):
        q = a[y:y + k, x:x + 3 * k]
        if (q == 0).sum() < k * k * 1.2: continue
        t = ''
        for i in range(3):
            w = q[:, i * k:i * k + k]; red = (w >> 16 > 200) & ((w >> 8 & 255) < 90)
            for d in '0123456789':
                m = M[d, s]; v = w[m & ~red]
                if len(v) and v[0] and (v == v[0]).all() and (w[~m & ~red] == 0).all(): t += d; fg = int(v[0]); break
        if len(t) == 3: return y, t, x, s, fg
    return None
def ref():
    o = set()
    for f in glob.glob(R + 'docs/*.html') + [R + 'README.md']: o |= set(re.findall(r'(?:img|kepek)/([\w.-]+\.png)', open(f, encoding='utf-8').read()))
    return sorted(o)
def erase(a, x, y, c, s, fg):                      # a character away: its pixels take the colour beside them
    n = 8 * s
    if c == ' ': return
    for r in range(n):
        for q in np.nonzero(M[c, s][r])[0]:
            Y, X = y + r, x + q
            if not (0 <= X < a.shape[1] and 0 <= Y < a.shape[0]) or a[Y, X] != fg: continue
            for d in range(1, 6 * n):
                v = [a[Y, Z] for Z in (X - d, X + d) if 0 <= Z < a.shape[1] and a[Y, Z] != fg]
                if v: a[Y, X] = v[0]; break
def put(a, x, y, t, s, fg):
    for i, c in enumerate(t):
        if c == ' ': continue
        n = 8 * s; X = x + i * n; m = M[c, s]
        for r in range(n):
            for q in np.nonzero(m[r])[0]:
                if 0 <= X + q < a.shape[1] and 0 <= y + r < a.shape[0]: a[y + r, X + q] = fg
def line(a, x, y, s, old, new, x2, fg):            # the characters old at x, y -> new at x2
    for i, c in enumerate(old): erase(a, x + i * 8 * s, y, c, s, fg)
    put(a, x2, y, new, s, fg)
def loose(a, dot, y=90, s=2, th=.7, force=None):                      # the bearing where its rows have several colours (binoculars, smoke behind it)
    k = 8 * s; x = 64 + 18 * k; t = ''
    def rows(c, X):
        o = {}
        for r in range(8):
            m = M[c, s][r * s]; q = a[y + r * s, X:X + k]
            if not m.any(): continue
            v, n = np.unique(q[m], return_counts=True); f = v[n.argmax()]
            if n.max() * 4 >= m.sum() * 3 and (q[~m] == f).sum() <= 2: o[r] = f
        return o, sum(M[c, s][r * s].any() for r in range(8))
    R = []
    for i in range(4):
        b = [(len(o) / n, c, o) for c in ((force[i] if force else '0123456789') if i < 3 else '°') for o, n in [rows(c, x + i * k)]]; b.sort(key=lambda z: (z[0], M[z[1], s].sum())); b = b[-1]
        if b[0] < th: return False
        t += b[1]; R.append(b)
    v = deg(int(t[:3]))
    if not v: return False
    rc = {}
    for i, (_, c, o) in enumerate(R):
        for r, f in o.items(): rc.setdefault(r, f)
        for r in range(8):
            if r in o:
                for z in range(s): 
                    for q in np.nonzero(M[c, s][r * s])[0]:
                        X = x + i * k + q; Y = y + r * s + z; w = [a[Y, Z] for d in range(1, 60) for Z in (X - d, X + d) if a[Y, Z] != o[r]]; a[Y, X] = w[0]
    last = rc[max(rc)]
    for i, c in enumerate(dot(v) + '°'):
        for r in range(8):
            for q in np.nonzero(M[c, s][r * s])[0]: a[y + r * s:y + r * s + s, x - k + i * k + q] = rc.get(r, last)
    print('   loose', t, v); return True
def fix(n):
    a = load(I + n); en = '_en' in n; dot = lambda t: t.replace(',', '.') if en else t; log = []; cx = None
    for s in (2, 4) + ((1, 3) if min(a.shape) > 24 else ()):
        k = 8 * s; rows = {}
        for x, y, fg, t in hits(a, s): rows.setdefault((y, int(fg)), []).append((x, t))
        for (y, fg), H in rows.items():
            H.sort(); x, t = H[0]; L = text(a, x - k, y, s, fg, -1, 40); R_ = text(a, x + k, y, s, fg, 1, 40).rstrip(); v = dot(deg(int(t))) + '°'
            view = re.search(r'(X[14]) *$', R_) or re.search(r'(HÍD|BRIDGE|PERISZKÓP|PERISCOPE|RADAR 291W) *\d{3}$', L)
            if view and len(t) == 3 and ' KM ' not in L and ' M ' not in L:
                h = re.match(r' (D:[\d,.]+ K?M) (\d{3})°( *)(X\d)?', R_)
                if h:                              # the harbour goes to the left, X1 back to column 33
                    x0 = x - 21 * k; w = L[:-3]; w = w[w.find('H' if 'HÍD' in w else 'B') if ('HÍD' in w or 'BRIDGE' in w) else len(w):]
                    line(a, x - 3 * k - len(w) * k, y, s, w, '', 0, fg); line(a, x + k, y, s, R_, '', 0, fg)
                    d = h[1] + ' ' + dot(deg(int(h[2]))) + '°'
                    if ('HÍD' in L or 'BRIDGE' in L): put(a, x0, y, d, s, fg); put(a, x0 + 33 * k, y, h[4] or '', s, fg)
                    else: put(a, x0 + 23 * k, y, d[:9], s, fg)
                line(a, x - 3 * k, y, s, t + '°', v, x - 4 * k, fg); log.append('view'); cx = (s, x - 5 * k); continue
            for x, t in reversed(H):               # from the right: the rest of the row moves
                L = text(a, x - k, y, s, fg, -1, 40); T = re.match(r'(!| \d+ ?KM[^°]*)?', text(a, x + k, y, s, fg, 1, 30).rstrip())[0].split('  ')[0]
                g = deg(int(t)); v = dot(g) + '°'
                if re.search(r'\d M {3}\d\d$', L): v = v[1:]; line(a, x - 2 * k, y, s, t.strip().rjust(2) + '°', v, x - 4 * k, fg); log.append('analysis'); continue
                m = re.search(r'(IRÁNY|BRG) +\d+$', L)
                if m and len(t.strip()) < 3 or m and 'msight' in n or m and 'mnear' in n: line(a, x - 3 * k, y, s, t + '°', v, x - 3 * k, fg); log.append('lewis'); continue
                m = re.search(r'CONVOY IN THE AREA, BEARING \d{3}$', L)
                if m: o = m[0] + '°' + T; line(a, x - (len(m[0])) * k, y, s, o, 'CONVOY NEAR US, BEARING ' + v + T, x - len(m[0]) * k, fg); log.append('convoy'); continue
                line(a, x - 3 * k, y, s, t + '°' + T, v + T, x - 3 * k, fg); log.append('+' + T)
    if a.shape == (600, 768) and not cx and loose(a, dot): log.append('loose')
    c = compass(a) or cx and compass(a, *cx)
    if c:
        y, t, x, s, fg = c; k = 8 * s; X = x - k; q = a[y:y + k, X:X + 5 * k].copy(); red = (q >> 16 > 200) & ((q >> 8 & 255) < 90); red[:, :k + s] = red[:, 4 * k - s:] = False
        a[y:y + k, X - s:X + 41 * s] = 0; put(a, X, y, dot(deg(int(t))), s, fg); a[y:y + k, X:X + 5 * k][red] = q[red]; log.append('C')
    return a, log
def store(a, p): Image.fromarray(np.dstack([a >> 16 & 255, a >> 8 & 255, a & 255]).astype(np.uint8)).save(p)
if __name__ == '__main__' and sys.argv[1] == 'fix':        # fix OUTDIR names
    for n in sys.argv[3:]:
        try: a, l = fix(n)
        except Exception as e: print('!!', n, repr(e)); continue
        if l: store(a, sys.argv[2] + '/' + n); print(n, l, flush=True)
if __name__ == '__main__' and sys.argv[1] == 'scan':
    for n in sys.argv[2:] or ref():
        if not os.path.exists(I + n): continue
        a = load(I + n); o = []
        for s in (2, 1, 3, 4):
            for x, y, fg, t in hits(a, s): o.append('%d:%d,%d[%s|%s]' % (s, x, y, text(a, x, y, s, fg, -1, 36).strip(), text(a, x + 8 * s, y, s, fg, 1, 30).rstrip()))
        c = compass(a); print(n, a.shape[1], a.shape[0], 'C' + c[1] + '@%d' % c[0] if c else '-', ' '.join(o), flush=True)
