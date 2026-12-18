# exec'd from gen.py (after trainpic.py): opening screen picture, 160 x 152, 19 bands of
# 8 colours.  A night convoy battle off Sicily: a tanker blazing after a torpedo hit, an
# Italian destroyer firing star shells and sweeping its searchlight, shell splashes, and
# HMS UNDERTOW at periscope depth in the foreground.
# Drawn at 640 x 304 (one picture pixel = 4 x 2), reduced, then each band is cut to 8 colours.
# Since 2026-12-18 (Balázs: like the PC port) the picture is the PC version's painting with the
# brass THE DEEP logo.  tools/art/mksplash.py (numpy) paints it, cuts every 8-line band to 8 Nick
# colours, dithers it and writes tools/art/splash_ep.png (160 x 152, Nick colours only); the
# build only reads that file (Pillow).  Master at full size: tools/art/splash.png.
from PIL import Image as _Im
_ep = _Im.open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'art', 'splash_ep.png')).convert('RGB')
assert _ep.size == (PW, PH), _ep.size
def _nrgb(c): return tuple(int(v) for v in (c[0] * 255 / 7, c[1] * 255 / 7, c[2] * 255 / 3))
_back = {_nrgb((r, g, b)): (r, g, b) for r in range(8) for g in range(8) for b in range(4)}
FC, _rgb, _names, fin = {}, {}, [], [[None] * PW for _ in range(PH)]
_el = _ep.load()
for _y in range(PH):
    for _x in range(PW):
        _c = _back[_el[_x, _y]]
        _n = 'n%d%d%d' % _c
        if _n not in FC:
            FC[_n] = _c; _rgb[_n] = _nrgb(_c); _names.append(_n)
        fin[_y][_x] = _n
FC.setdefault('white', (7, 7, 3)); _rgb['white'] = _nrgb((7, 7, 3))
# build id (Balázs 2026-12-18): commit count + short hash of the commit the build
# was made from; '+' = uncommitted changes in the tree. `git show <hash>` finds it.
import subprocess as _sp
def _git(*a):
    try:
        return _sp.run(('git',) + a, cwd=os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
                       capture_output=True, text=True).stdout.strip()
    except OSError:
        return ''
_bn, _bh = _git('rev-list', '--count', 'HEAD'), _git('rev-parse', '--short=7', 'HEAD')
_bd = '+' if _git('status', '--porcelain', '--untracked-files=no') else ''
BUILD_ID = ('BUILD %s %s%s' % (_bn, _bh, _bd)).upper() if _bh else 'BUILD ?'
# drawn into the picture, top right (his wish), 3 x 5 picture-pixel glyphs
_F35 = {'0':'111101101101111','1':'010110010010111','2':'111001111100111','3':'111001111001111',
 '4':'101101111001001','5':'111100111001111','6':'111100111101111','7':'111001001001001',
 '8':'111101111101111','9':'111101111001111','A':'010101111101101','B':'110101110101110',
 'C':'011100100100011','D':'110101101101110','E':'111100110100111','F':'111100110100100',
 'U':'101101101101111','I':'111010010010111','L':'100100100100111','+':'000010111010000',' ':'000000000000000','?':'111001011000010'}
_bx = PW - 2 - (4 * len(BUILD_ID) - 1)
_dk = min(set(fin[_y][_x] for _y in range(8) for _x in range(PW)), key=lambda n: sum(_rgb[n]))
for _y in range(0, 7):                  # dark backing: the star shell glow is nearly white
    for _x in range(_bx - 1, PW):
        fin[_y][_x] = _dk
for _i, _ch in enumerate(BUILD_ID.replace('  ', ' ')):
    for _k, _bit in enumerate(_F35[_ch]):
        if _bit == '1':
            fin[1 + _k // 3][_bx + 4 * _i + _k % 3] = 'white'
def _dist(a, b):
    return sum((p - q) ** 2 for p, q in zip(_rgb[a], _rgb[b]))
fband = []
for b in range(NB):
    cnt = {}
    for y in range(b * 8, b * 8 + 8):
        for c in fin[y]:
            cnt[c] = cnt.get(c, 0) + 1
    keep = sorted(cnt, key=lambda c: -cnt[c])[:8]
    for y in range(b * 8, b * 8 + 8):
        for x in range(PW):
            if fin[y][x] not in keep:
                fin[y][x] = min(keep, key=lambda k: _dist(k, fin[y][x]))
    fband.append(keep + [keep[0]] * (8 - len(keep)))
for n, v in FC.items():
    COL[n] = nick(*v)
fbytes, fpals = render(fin, fband)
wbin('splashpic.bin', fbytes + fpals)
_pv = _Im.new('RGB', (PW * 4, PH * 2))
_pp = _pv.load()
for y in range(PH * 2):
    for x in range(PW * 4):
        _pp[x, y] = _rgb[fin[y // 2][x // 4]]
_pv.save(os.path.join(OUT, 'splashpic_preview.png'))
# texts under the picture (encoded here: the overlay has no code3 text block)
SPL = [('TENGERALATTJÁRÓ-SZIMULÁTOR', 'SUBMARINE SIMULATOR'), ('MÁLTA, 1940-1944', 'MALTA, 1940-1944'),
       (' ', ' '), ('NYOMD MEG A SPACE-T!', 'PRESS SPACE!')]   # the logo is in the picture now

_sl = ['spl_tab:'] + ['    dw spl_%d_0, spl_%d_1' % (i, i) for i in range(len(SPL))]
for i, pair in enumerate(SPL):
    for j, s in enumerate(pair):
        _sl.append('spl_%d_%d: db %s,0' % (i, j, ','.join(str(c) for c in enc(s))))
w('splash.inc', _sl)

# free patrol setup menu (src/fpmenu.asm, DAT overlay fpm): labels and values, HU/EN
FPM = [
    (('IDŐJÁRÁS: ', 'WEATHER: '), [('VÉLETLEN', 'RANDOM'), ('DERÜLT', 'CLEAR'), ('KÖD', 'FOG'),
                                     ('BORÚS', 'OVERCAST'), ('ESŐ', 'RAIN'), ('VIHAR', 'GALE')]),
    (('NAPSZAK: ', 'TIME OF DAY: '), [('HAJNAL, 05:00', 'DAWN, 05:00'), ('NAPPAL, 10:00', 'DAY, 10:00'),
                                       ('ALKONY, 18:00', 'DUSK, 18:00'), ('ÉJSZAKA, 23:00', 'NIGHT, 23:00'),
                                       ('VÉLETLEN', 'RANDOM')]),
    (('ELLENSÉGES HAJÓK: ', 'ENEMY SHIPS: '), [('EGYRE TÖBB', 'MORE AND MORE'), ('2', '2'), ('3', '3'),
                                                ('5', '5'), ('6', '6'), ('8', '8')]),
    (('KÓRHÁZHAJÓ: ', 'HOSPITAL SHIP: '), [('VÉLETLEN', 'RANDOM'), ('VAN', 'YES'), ('NINCS', 'NO')]),
    (('BARÁTI HAJÓK: ', 'FRIENDLY SHIPS: '), [('NINCS', 'NONE'), ('1 TENGERALATTJÁRÓ', '1 SUBMARINE'),
                                               ('2 TENGERALATTJÁRÓ', '2 SUBMARINES'), ('3 TENGERALATTJÁRÓ', '3 SUBMARINES'),
                                               ('FORCE K', 'FORCE K'), ('3 TENG. + FORCE K', '3 SUBS + FORCE K')]),
    (('FELDERÍTŐ REPÜLŐ: ', 'SCOUT PLANES: '), [('NINCS', 'NONE'), ('KB. 1 / ÓRA', 'ABOUT 1 / HOUR'), ('KB. 2 / ÓRA', 'ABOUT 2 / HOUR'),
                                                 ('KB. 4 / ÓRA', 'ABOUT 4 / HOUR'), ('KB. 8 / ÓRA', 'ABOUT 8 / HOUR')]),
    (('BOMBÁZÓ: ', 'BOMBERS: '), [('NINCS', 'NONE'), ('KB. 1 / ÓRA', 'ABOUT 1 / HOUR'), ('KB. 2 / ÓRA', 'ABOUT 2 / HOUR'),
                                   ('KB. 4 / ÓRA', 'ABOUT 4 / HOUR'), ('KB. 8 / ÓRA', 'ABOUT 8 / HOUR')]),
    (('OLASZ TENGERALATTJÁRÓ: ', 'ITALIAN SUBMARINES: '), [('NINCS', 'NONE'), ('1', '1'), ('2', '2')]),
]
_fl = ['FP_ITEMS equ %d' % len(FPM), 'fp_n: db ' + ','.join(str(len(v)) for _, v in FPM),
       'fp_lt: dw ' + ', '.join('fpl_%d_%d' % (i, j) for i in range(len(FPM)) for j in range(2)),
       'fp_vt: dw ' + ', '.join('fpv_%d' % i for i in range(len(FPM)))]
for i, (lab, vals) in enumerate(FPM):
    for j in range(2):
        assert len(lab[j]) + max(len(v[j]) for v in vals) <= 39, lab
        _fl.append('fpl_%d_%d: db %s,0' % (i, j, ','.join(str(c) for c in enc(lab[j]))))
    _fl.append('fpv_%d: dw ' % i + ', '.join('fpv_%d_%d_%d' % (i, k, j) for k in range(len(vals)) for j in range(2)))
    for k, v in enumerate(vals):
        for j in range(2):
            _fl.append('fpv_%d_%d_%d: db %s,0' % (i, k, j, ','.join(str(c) for c in enc(v[j]))))
_fl.append('fp_st: dw fps_0, fps_1')
for j, s in enumerate(('INDULÁS', 'START')):
    _fl.append('fps_%d: db %s,0' % (j, ','.join(str(c) for c in enc(s))))
w('fpm.inc', _fl)
