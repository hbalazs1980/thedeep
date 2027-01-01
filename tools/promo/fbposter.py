"""The second poster, HU + EN (Balázs 2027-01-01), called by docs.sh: python3 tools/promo/fbposter.py [output dir]
  THEDEEP_poszter_uj_<HU|EN>_A3_kifutoval.pdf, png/THEDEEP_poszter_uj_<HU|EN>.png: the size of the first poster (A3 + 3 mm bleed, 303 x 426 mm, 3579 x 5031 px)
  png/THEDEEP_facebook_poszter_<HU|EN>.png: 4:5, 2160 x 2700 px, without the list of features
The large picture is the opening picture of the game: src/gen/splashpic_preview.png of the last build.sh, without a build fb/hero.png.
Screens: tools/promo/fb/<lang>_*.png (BUILD 360).  BUILDNO=nnn sets the number, otherwise the commit count (none without git)."""
import os, sys, subprocess, random, shutil
H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, H); R = os.path.dirname(os.path.dirname(H))
from build import FONTS, ep_logo, chrome, stripes
from PIL import Image
import img2pdf
W = os.path.join(R, 'build', 'plakat'); os.makedirs(W, exist_ok=True)
try: n = subprocess.run(['git', 'rev-list', '--count', 'HEAD'], cwd=R, capture_output=True, text=True).stdout.strip()
except OSError: n = ''
n = os.environ.get('BUILDNO', n); D = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else 'build/docs/promo'); os.makedirs(D + '/png', exist_ok=True)
BROWSER = os.environ.get('BROWSER') or next(b for b in ('chromium', 'chromium-browser', 'google-chrome', 'google-chrome-stable') if shutil.which(b))
T = {'hu': (('TORPEDÓTALÁLAT', 'ÁGYÚVAL, ALKONYATKOR', 'MÉLYSÉGI BOMBÁK'), ('küldetéses<br>karrier', 'lecke a<br>kiképzéshez', 'különleges<br>bevetés'),
            'TENGERALATTJÁRÓ-SZIMULÁTOR', 'Málta, 1940. A konvojoknak nem szabad átjutniuk.', ('MAGYARUL ÉS ANGOLUL', '128 KB RAM', 'SD-KÁRTYÁRÓL VAGY LEMEZRŐL'),
            ('Kadéttól sorhajókapitányig, kitüntetésekkel', 'Flottaakciók: társ-tengeralattjárók és a Force K', 'Olasz tengeralattjárók vadásznak rád',
             'Éjszakai támadás, világítólövedékek, elsötétítés', 'Sortűz, olajcsel, vészjavítás a tengeren', 'Radar, aknazárak, köd, vihar, repülők')),
     'en': (('TORPEDO HIT', 'DECK GUN AT DUSK', 'DEPTH CHARGES'), ('mission<br>career', 'training<br>lessons', 'special<br>operations'),
            'SUBMARINE SIMULATOR', 'Malta, 1940. The convoys must not get through.', ('ENGLISH AND HUNGARIAN', '128 KB RAM', 'FROM SD CARD OR DISK'),
            ('From Midshipman to Captain, with decorations', 'Fleet actions: fellow submarines and Force K', 'Italian submarines are hunting you',
             'Night attacks, star shells, blackout', 'Salvoes, oil decoy, emergency repairs at sea', 'Radar, minefields, fog, gales, aircraft'))}
p = R + '/src/gen/splashpic_preview.png'; p = Image.open(p if os.path.exists(p) else H + '/fb/hero.png').convert('RGB'); p.crop((0, 14, 640, 304)).save(W + '/hero.png')    # without the build id
mm = img2pdf.mm_to_pt
for lang, a3 in [(l, a) for l in T for a in (True, False)]:
    U, X, HH = (30, 276, 3036) if a3 else (0, 0, 2700)      # lower by U (bleed), X more height for the list, height of the page
    caps, fct, sub, tag, band, feats = T[lang]
    lst = ''.join(f'<span><i>▶</i>{t}</span>' for t in feats) if a3 else ''
    for f in ('torpedo', 'agyu', 'bombak'): Image.open(f'{H}/fb/{lang}_{f}.png').convert('RGB').crop((64, 45, 704, 592)).save(f'{W}/{lang}_{f}.png')
    random.seed(7); stars = ''.join(f'<i style="left:{random.randrange(2160)}px;top:{random.randrange(160, 800)}px;opacity:{random.uniform(.25, .9):.2f}"></i>' for _ in range(110))
    shots = ''.join(f'<div class="s" style="left:{60 + i * 693}px"><img src="{lang}_{f}.png"><b>{c}</b></div>' for i, (f, c) in enumerate(
        zip(('torpedo', 'agyu', 'bombak'), caps)))
    facts = ''.join(f'<div><b>{a}</b><span>{b}</span></div>' for a, b in zip(('35', '18', '6'), fct))
    html = f'''<!DOCTYPE html><html lang="{lang}"><meta charset="utf-8"><style>{FONTS}
html,body{{width:2160px;height:{HH + 200}px;background:#05041a;overflow:hidden}} body>*{{position:absolute}}
.sky{{left:0;top:0;width:2160px;height:{900 + U}px;background:linear-gradient(#05041a,#000055 75%)}}
.sky i{{position:absolute;width:6px;height:6px;background:#dbe6ff}}
.hero{{left:-40px;top:{612 + U}px;width:2240px;height:1015px;image-rendering:pixelated;-webkit-mask-image:linear-gradient(transparent,#000 16%,#000 94%,transparent)}}
.low{{left:0;top:{1560 + U}px;width:2160px;height:{HH - 1560 - U}px;background:linear-gradient(rgba(5,4,26,0),#05041a 70px)}}
.sub{{left:0;width:2160px;top:{668 + U}px;text-align:center;font:900 76px 'Inter Display';letter-spacing:10px;color:#fff4c8;text-shadow:5px 5px 0 #140626,0 0 26px #140626,0 0 26px #140626}}
.tag{{left:0;width:2160px;top:{1604 + U}px;text-align:center;font:900 72px/1.1 'Inter Display';color:#ffd65a;text-shadow:5px 5px 0 #140626}}
.s{{top:{1722 + U}px;width:654px}} .s img{{width:654px;height:559px;display:block;image-rendering:auto;border:6px solid #111;outline:3px solid #6a6a7a;border-radius:4px}}
.s b{{display:block;text-align:center;font:800 36px 'Inter Display';letter-spacing:1px;color:#fff;margin-top:20px}}
.f{{left:60px;width:2040px;top:{2376 + U}px;display:flex;justify-content:space-between}}
.f div{{display:flex;align-items:center;gap:26px;width:654px;justify-content:center}} .f b{{font:900 156px/1 'Inter Display';color:#ffd65a}} .f span{{font:800 50px/1.12 'Inter Display';color:#fff}}
.l{{left:76px;width:2040px;top:{2596 + U}px;display:grid;grid-template-columns:1fr 1fr;gap:20px 50px;font:800 38px/46px 'Inter Display';color:#e8e4ff;white-space:nowrap}} .l i{{font-style:normal;color:#ff9a1a;margin-right:20px}}
.band{{left:0;top:{2588 + U + X}px;width:2160px;height:{112 + U}px;background:#05041a;text-align:center;font:800 42px/96px 'Inter Display';letter-spacing:2px;color:#9fdcff}}
</style><body>
<div class="sky">{stars}</div><img class="hero" src="hero.png"><div class="low"></div>
<div style="left:0;top:0;width:2160px;height:{118 + U}px;background:#05041a"></div><div style="left:0;top:{118 + U}px;width:2160px;height:26px">{stripes(100, 6)}</div>
<div style="left:60px;top:{16 + U}px">{ep_logo(96)}</div><div style="left:452px;top:{24 + U}px;font:900 68px/72px 'Inter Display';color:#ffd65a">128</div>
<div style="right:60px;top:{30 + U}px;font:800 50px/60px 'Inter Display';color:#9fdcff;letter-spacing:2px">{'BUILD ' + n if n else ''}</div>
<div style="left:190px;top:{150 + U}px;transform:scale(1.84);transform-origin:0 0">{chrome('fb', 21, 68, 250, 72, 44, 16.5, 69.5)}</div>
<div class="sub">{sub}</div>
<div class="tag">{tag}</div>
{shots}<div class="f">{facts}</div><div class="l">{lst}</div>
<div style="left:0;top:{2562 + U + X}px;width:2160px;height:22px">{stripes(100, 6)}</div>
<div class="band">{' &nbsp;·&nbsp; '.join(band)}</div>
</body></html>'''
    q = f'{W}/fb_{lang}.html'; open(q, 'w', encoding='utf-8').write(html); z, size = (3579 / 2160, (3579, 5031)) if a3 else (1, (2160, 2700))
    out = f'{D}/png/THEDEEP_{"poszter_uj" if a3 else "facebook_poszter"}_{lang.upper()}.png'
    # the window is taller than the page: some versions of Chrome take their own frame off the height
    subprocess.run([BROWSER, '--headless', '--no-sandbox', '--disable-gpu', '--hide-scrollbars', f'--force-device-scale-factor={z}', f'--screenshot={out}', f'--window-size=2160,{HH + 200}', 'file://' + q],
                   check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    i = Image.open(out).convert('RGB').crop((0, 0) + size)
    i.save(out, optimize=True, **({'dpi': (300, 300)} if a3 else {})); print(out)
    if a3:
        f = f'{D}/THEDEEP_poszter_uj_{lang.upper()}_A3_kifutoval.pdf'
        open(f, 'wb').write(img2pdf.convert([out], layout_fun=img2pdf.get_layout_fun((mm(303), mm(426))))); print(f)
