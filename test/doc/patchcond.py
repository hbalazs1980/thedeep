# 2026-12-27 (BUILD 331): SÉRÜL. / DAMAGE of the panel became ÁLLAPOT / STATE with the tube turned round (full = intact),
# the title of the D page A HAJÓ ÁLLAPOTA / CONDITION REPORT: redrawn in the manual pictures with the game's font.
# python3 test/doc/patchcond.py OUTDIR names
from patchdeg import *
def find(a, t, s):                                 # every place of the text t -> x, y, colour
    c = max((c for c in t if c != ' '), key=lambda c: M[c, s].sum()); k = 8 * s; o = t.index(c) * k; m = M[c, s]; H, W = a.shape
    if H < k + 2 or W < k * len(t): return []
    ys, xs = np.nonzero(m); y0, x0 = ys[0], xs[0]; f = a[y0:H - k + y0 + 1, x0:W - k + x0 + 1]; ok = np.ones(f.shape, bool)
    J = list(zip(ys, xs)); Z = list(zip(*np.nonzero(~m)))
    for y, x in J[::max(1, len(J) // 5)]: ok &= a[y:y + f.shape[0], x:x + f.shape[1]] == f
    for y, x in Z[::max(1, len(Z) // 5)]: ok &= a[y:y + f.shape[0], x:x + f.shape[1]] != f
    r = []
    for y, x in zip(*np.nonzero(ok)):
        if x < o or isch(a, x, y, c, s) is None: continue
        fg = a[y + y0, x + x0]
        if all(c == ' ' or isch(a, x - o + i * k, y, c, s, fg) is not None for i, c in enumerate(t)): r.append((x - o, y, fg))
    return r
CREAM = lambda v: (v >> 16 & 255) > 200 and (v >> 8 & 255) > 150
RED = lambda v: (v >> 16 & 255) > 200 and (v >> 8 & 255) < 90
REP = [('NÉZD A SÉRÜLÉSEKET!', 'NÉZD A HAJÓ ÁLLAPOTÁT!', 0), ('LOOK AT THE DAMAGE!', 'CHECK HER CONDITION!', 0), ('D: SÉRÜLÉSJELENTÉS!', 'D: A HAJÓ ÁLLAPOTA!', 0), ('D: DAMAGE REPORT!', 'D: CONDITION REPORT!', 0),
       ('SÉRÜLÉSJELENTÉS', 'A HAJÓ ÁLLAPOTA', 1), ('DAMAGE REPORT', 'CONDITION REPORT', 1), ('TIPP/BILL/SÉR', 'TIPP/BILL/ÁLL', 0), ('HINT/KEYS/DMG', 'HINT/KEY/COND', 0),
       ('D: SÉRÜLÉSEK. JAVÍTÁS', 'D: ÁLLAPOT. JAVÍTÁS', 0)]
def cond(n):
    a = load(I + n); log = []
    for s in (2,) if a.shape == (600, 768) else (2, 4, 1, 3):
        for old, new, mid in REP:
            for x, y, fg in find(a, old, s): line(a, x, y, s, old, new, x + (len(old) - len(new)) * 4 * s * mid, fg); log.append(new)
        if re.match('v17_|v108_', n):              # the list of keys
            for old, new in (('SÉRÜLÉSEK', 'ÁLLAPOT'), ('DAMAGE', 'CONDITION')):
                for x, y, fg in find(a, old, s): line(a, x, y, s, old, new, x, fg); log.append(new)
        for old, new in (('SÉRÜL.', 'ÁLLAPOT'), ('DAMAGE', 'STATE')):
            for x, y, fg in find(a, old, s):       # (not DAMAGE! of a message) label at column 13; the tube begins 68 pixels to the right, 40 wide
                if isch(a, x + 48 * s, y, '!', s, fg) is not None: continue
                X = x + 68 * s; r = y + 3 * s; q = [int(a[r, X + i * s]) if X + i * s < a.shape[1] else 0 for i in range(40)]
                if not all(v == 0 or CREAM(v) or RED(v) for v in q[2:36]): log.append('?tube'); continue
                f = sum(v != 0 for v in q[:39]); line(a, x, y, s, old, new, x, fg)
                col = 0xFF2400 if f >= 15 else None
                for v in q:
                    if RED(v): col = v
                if col is None:                    # the colour of a full tube beside it (OXIGÉN / OXYGEN, else the label of the counters)
                    u = [int(v) for v in np.unique(a[y:y + 8 * s, max(0, x - 60 * s):x]) if CREAM(int(v))]; col = u[-1] if u else 0xFFDBAA
                h = [z for z in range(y, y + 8 * s) if int(a[z, X + 20 * s]) == 0 or CREAM(int(a[z, X + 20 * s])) or RED(int(a[z, X + 20 * s]))]
                rows = range(y + 2 * s, y + 5 * s + s)
                for z in rows:
                    a[z, X:X + 39 * s] = 0
                    if f < 39: a[z, X:X + (39 - f) * s] = col
                log.append('%s %d' % (new, f))
    return a, log
if __name__ == '__main__':
    for n in sys.argv[2:]:
        try: a, l = cond(n)
        except Exception as e: print('!!', n, repr(e)); continue
        if l: store(a, sys.argv[1] + '/' + n); print(n, l, flush=True)
