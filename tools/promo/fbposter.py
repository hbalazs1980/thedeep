"""Facebook posters HU + EN, 4:5, 2160 x 2700 PNG (Balázs 2027-01-01), called by docs.sh: python3 tools/promo/fbposter.py [output dir]
The large picture is the opening picture of the game: src/gen/splashpic_preview.png of the last build.sh, without a build fb/hero.png.
Screens: tools/promo/fb/<lang>_*.png (BUILD 360).  BUILDNO=nnn sets the number, otherwise the commit count (none without git)."""
import os, sys, subprocess, random, shutil
H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, H); R = os.path.dirname(os.path.dirname(H))
from build import FONTS, ep_logo, chrome, stripes
from PIL import Image
W = os.path.join(R, 'build', 'plakat'); os.makedirs(W, exist_ok=True)
try: n = subprocess.run(['git', 'rev-list', '--count', 'HEAD'], cwd=R, capture_output=True, text=True).stdout.strip()
except OSError: n = ''
n = os.environ.get('BUILDNO', n); D = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else 'build/docs/promo/png'); os.makedirs(D, exist_ok=True)
BROWSER = os.environ.get('BROWSER') or next(b for b in ('chromium', 'chromium-browser', 'google-chrome', 'google-chrome-stable') if shutil.which(b))
T = {'hu': (('TORPEDÓTALÁLAT', 'ÁGYÚVAL, ALKONYATKOR', 'MÉLYSÉGI BOMBÁK'), ('küldetéses<br>karrier', 'lecke a<br>kiképzéshez', 'különleges<br>bevetés'),
            'TENGERALATTJÁRÓ-SZIMULÁTOR', 'Málta, 1940. A konvojoknak nem szabad átjutniuk.', ('MAGYARUL ÉS ANGOLUL', '128 KB RAM', 'SD-KÁRTYÁRÓL VAGY LEMEZRŐL')),
     'en': (('TORPEDO HIT', 'DECK GUN AT DUSK', 'DEPTH CHARGES'), ('mission<br>career', 'training<br>lessons', 'special<br>operations'),
            'SUBMARINE SIMULATOR', 'Malta, 1940. The convoys must not get through.', ('ENGLISH AND HUNGARIAN', '128 KB RAM', 'FROM SD CARD OR DISK'))}
p = R + '/src/gen/splashpic_preview.png'; p = Image.open(p if os.path.exists(p) else H + '/fb/hero.png').convert('RGB'); p.crop((0, 14, 640, 304)).save(W + '/hero.png')    # without the build id
for lang in T:
    caps, fct, sub, tag, band = T[lang]
    for f in ('torpedo', 'agyu', 'bombak'): Image.open(f'{H}/fb/{lang}_{f}.png').convert('RGB').crop((64, 45, 704, 592)).save(f'{W}/{lang}_{f}.png')
    random.seed(7); stars = ''.join(f'<i style="left:{random.randrange(2160)}px;top:{random.randrange(130, 800)}px;opacity:{random.uniform(.25, .9):.2f}"></i>' for _ in range(110))
    shots = ''.join(f'<div class="s" style="left:{60 + i * 693}px"><img src="{lang}_{f}.png"><b>{c}</b></div>' for i, (f, c) in enumerate(
        zip(('torpedo', 'agyu', 'bombak'), caps)))
    facts = ''.join(f'<div><b>{a}</b><span>{b}</span></div>' for a, b in zip(('35', '18', '6'), fct))
    html = f'''<!DOCTYPE html><html lang="{lang}"><meta charset="utf-8"><style>{FONTS}
html,body{{width:2160px;height:2900px;background:#05041a;overflow:hidden}} body>*{{position:absolute}}
.sky{{left:0;top:0;width:2160px;height:900px;background:linear-gradient(#05041a,#000055 75%)}}
.sky i{{position:absolute;width:6px;height:6px;background:#dbe6ff}}
.hero{{left:-40px;top:612px;width:2240px;height:1015px;image-rendering:pixelated;-webkit-mask-image:linear-gradient(transparent,#000 16%,#000 94%,transparent)}}
.low{{left:0;top:1560px;width:2160px;height:1140px;background:linear-gradient(rgba(5,4,26,0),#05041a 70px)}}
.sub{{left:0;width:2160px;top:668px;text-align:center;font:900 76px 'Inter Display';letter-spacing:10px;color:#fff4c8;text-shadow:5px 5px 0 #140626,0 0 26px #140626,0 0 26px #140626}}
.tag{{left:0;width:2160px;top:1604px;text-align:center;font:900 72px/1.1 'Inter Display';color:#ffd65a;text-shadow:5px 5px 0 #140626}}
.s{{top:1722px;width:654px}} .s img{{width:654px;height:559px;display:block;image-rendering:auto;border:6px solid #111;outline:3px solid #6a6a7a;border-radius:4px}}
.s b{{display:block;text-align:center;font:800 36px 'Inter Display';letter-spacing:1px;color:#fff;margin-top:20px}}
.f{{left:60px;width:2040px;top:2376px;display:flex;justify-content:space-between}}
.f div{{display:flex;align-items:center;gap:26px;width:654px;justify-content:center}} .f b{{font:900 156px/1 'Inter Display';color:#ffd65a}} .f span{{font:800 50px/1.12 'Inter Display';color:#fff}}
.band{{left:0;top:2588px;width:2160px;height:112px;background:#05041a;text-align:center;font:800 42px/96px 'Inter Display';letter-spacing:2px;color:#9fdcff}}
</style><body>
<div class="sky">{stars}</div><img class="hero" src="hero.png"><div class="low"></div>
<div style="left:0;top:0;width:2160px;height:118px;background:#05041a"></div><div style="left:0;top:118px;width:2160px;height:26px">{stripes(100, 6)}</div>
<div style="left:60px;top:16px">{ep_logo(96)}</div><div style="left:452px;top:24px;font:900 68px/72px 'Inter Display';color:#ffd65a">128</div>
<div style="right:60px;top:30px;font:800 50px/60px 'Inter Display';color:#9fdcff;letter-spacing:2px">{'BUILD ' + n if n else ''}</div>
<div style="left:190px;top:150px;transform:scale(1.84);transform-origin:0 0">{chrome('fb', 21, 68, 250, 72, 44, 16.5, 69.5)}</div>
<div class="sub">{sub}</div>
<div class="tag">{tag}</div>
{shots}<div class="f">{facts}</div>
<div style="left:0;top:2562px;width:2160px;height:22px">{stripes(100, 6)}</div>
<div class="band">{' &nbsp;·&nbsp; '.join(band)}</div>
</body></html>'''
    q = f'{W}/fb_{lang}.html'; open(q, 'w', encoding='utf-8').write(html); out = f'{D}/THEDEEP_facebook_poszter_{lang.upper()}.png'
    # the window is taller than the page: some versions of Chrome take their own frame off the height
    subprocess.run([BROWSER, '--headless', '--no-sandbox', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1', f'--screenshot={out}', '--window-size=2160,2900', 'file://' + q],
                   check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    i = Image.open(out).convert('RGB').crop((0, 0, 2160, 2700)); i.save(out, optimize=True); print(out)
