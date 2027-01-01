#!/usr/bin/env python3
"""THE DEEP promo: 80s poster (A3) + cassette J-card. Run tools/promo/render.py."""
import os, sys
sys.path.insert(0, os.path.dirname(__file__))
from scene import scene

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
WORK = os.environ.get('PROMO_WORK', os.path.join(ROOT, 'build', 'promo_work'))
OUT = os.path.join(WORK, 'html')
SH = os.path.join(WORK, 'shots')
os.makedirs(OUT, exist_ok=True); os.makedirs(SH, exist_ok=True)


def prepare_shots():
    from PIL import Image
    img = os.path.join(ROOT, 'docs', 'img')
    for n in ['v18_hu_attack', 'v18_en_attack', 'v8_hu_nflare', 'v8_en_nflare', 'v7_hu_peri', 'v7_en_peri',
              'v5_hu_officer', 'v5_en_officer', 'v5_hu_hydro', 'v5_en_hydro', 'v26_hu_radon', 'v26_en_radon', 'v37_hu_fan', 'v37_en_fan']:
        top = 46 if n.startswith(('v26', 'v37')) else 86     # taller picture since the panel got row 13
        Image.open(os.path.join(img, n + '.png')).convert('RGB').crop((64, top, 704, 590)).save(os.path.join(SH, n + '.png'))
    for l in ['hu', 'en']:   # the three screens of the poster, whole game screen (BUILD 360)
        for n in ['torpedo', 'agyu', 'bombak']:
            f = f'{l}_{n}.png'; Image.open(os.path.join(ROOT, 'tools', 'promo', 'shots', f)).convert('RGB').crop((64, 45, 704, 592)).save(os.path.join(SH, f))
    for l in ['hu', 'en']:   # gen62.py B: finished career with all 10 bonus tasks, MY UNIFORM
        Image.open(os.path.join(img, 'v62_%s_uni35.png' % l)).convert('RGB').crop((64, 138, 704, 538)).save(os.path.join(SH, l + '_final.png'))

PAL = ['#2b1a7a', '#6a2a8a', '#b03a6a', '#e0604a', '#ff9a1a', '#ffd65a']  # title-screen sunset

T = {
 'hu': dict(
  sub='TENGERALATTJÁRÓ-SZIMULÁTOR',
  tag='MÁLTA, 1940. A KONVOJOKNAK NEM SZABAD ÁTJUTNIUK.',
  body='Átveszed a <b>HMS UNDERTOW</b> parancsnokságát: egy kis U-osztályú tengeralattjáróét a máltai 10. flottillánál. '
       'Periszkóppal és hidrofonnal kutatod fel az olasz és német konvojokat, Mk VIII torpedókkal támadod őket, '
       'és túléled a rombolók mélységi bombáit… ha elég mélyre merülsz.',
  feats=['35 küldetéses karrier, 10 bónuszfeladat', 'Kadéttól sorhajókapitányig, 17 kitüntetés',
         'Éjszakai támadás, világítólövedék, elsötétítés', 'Flottaakciók: társ-tengeralattjárók és a Force K',
         '6 különleges bevetés: akna, fénykép, emberi torpedó', 'Olasz tengeralattjárók, sortűz, olajcsel, vészjavítás',
         'Radar, aknazárak, köd, vihar, repülők, kórházhajó', 'Kiképzés 18 leckében, hadinapló, dicsőséglista'],
  burst=['35', 'KÜLDETÉS!'],
  newver='ÚJ VÁLTOZAT 2027',
  shots=[('hu_torpedo', 'PERISZKÓP: TORPEDÓTALÁLAT!'), ('hu_agyu', 'ÁGYÚVAL, ALKONYATKOR'), ('hu_bombak', 'MÉLYSÉGI BOMBÁK')],
  band='ENTERPRISE 128 · 128 KB RAM · SD-KÁRTYA VAGY LEMEZ · MAGYAR ÉS ANGOL NYELVEN',
  lang2='MAGYAR · ENGLISH',
  story_h='A KÜLDETÉS',
  story=['1940 ősze. Málta, a „elsüllyeszthetetlen repülőgép-anyahajó” ostrom alatt áll. Szicília és Líbia között '
         'naponta futnak a tengely konvojai: tank, üzemanyag, lőszer Rommel csapatainak.',
         'A 10. tengeralattjáró-flottilla kis U-osztályú hajói az egyetlenek, akik megállíthatják őket. '
         'Tengerészkadétként lépsz a HMS UNDERTOW fedélzetére. Harmincöt őrjárat vár rád a hadjárat végéig.',
         'Periszkópmélység. Csend a hajóban. A hidrofonban egy romboló csavarzaja erősödik…'],
  ranks_h='RANGLÉTRA',
  ranks=['Tengerészkadét', 'Fregatthadnagy', 'Sorhajóhadnagy', 'Korvettkapitány', 'Fregattkapitány', 'Sorhajókapitány'],
  shots_h='KÉPEK A JÁTÉKBÓL',
  shots2=[('v18_hu_attack', 'A hídról: romboló támad'), ('v37_hu_fan', 'Sortűz: három torpedó legyezőben'), ('v26_hu_radon', 'Type 291W radar, 1943-tól')],
  load_h='BETÖLTÉS',
  load=['Másold a <b>THEDEEP.COM</b> és a <b>THEDEEP.DAT</b> fájlt az SD kártya (vagy lemez) ugyanazon könyvtárába.',
        'IS-BASIC-ben állj abba a könyvtárba, és írd be:', '<code>LOAD "THEDEEP.COM"</code>', 'majd nyomd meg az ENTER-t.',
        'A játék a mentéseit (THEDEEP.SAV, .CAR, .LOG, .HOF, .KEY) ugyanide írja, ezért a kártya legyen írható.'],
  req_h='RENDSZERKÖVETELMÉNY',
  req='Enterprise 128, <b>128 KB RAM</b>, EXOS 2.x, IS-BASIC. Joystick nem kötelező, a billentyűk átdefiniálhatók.',
  keys_h='IRÁNYÍTÁS',
  keys=[('Q / A', 'géptávíró előre / hátra'), ('← →', 'kormány'), ('W / S', 'ballaszt el / ki'), ('↑ ↓', 'mélységi kormány'),
        ('E', 'dízel / villanymotor'), ('C', 'kompresszor'), ('P', 'periszkóp fel / le'), ('Z / X', 'periszkóp forgatása'),
        ('SPACE', 'torpedó'), ('F', 'torpedó mélysége'), ('G', 'fedélzeti löveg'), ('J', 'Lewis-géppuska'), ('B', 'binokulár'), ('V', 'külső nézet'),
        ('TAB', 'térkép'), ('Y / L', 'radar / mélységmérő'), ('N', 'nagyítás'), ('T / ERASE', 'időgyorsítás + / −'), ('1 2 3', 'rádió'), ('4 5 6 7', 'sortűz, olajcsel, javítás, vettem'), ('F1 / F2', 'mentés / betöltés'),
        ('H K D', 'feladat, billentyűk, sérülések'), ('ESC', 'szünet (M: főmenü)')],
  tips_h='JÓ TANÁCSOK A PARANCSNOKNAK',
  tips=['Nappal repülők járnak: merülj 15 m alá.', 'Találat után merülj 80 m alá, a termoklin alá. 100 m alatt recseg a test!',
        'Dízel csak a felszínen megy. Merülés előtt kapcsolj villanymotorra.', 'A torpedó 45 csomóval fut, 4,5 km-ig. Célozz a hajó elé!',
        'Éles, csengő ping: egy romboló ASDIC-ja vadászik rád!', 'A kórházhajót (piros kereszt) ne támadd: hadbíróság!'],
  cred_h='A JÁTÉKRÓL',
  cred='Eredeti játék Enterprise 128-ra. A teljes leírás a használati útmutatóban (PDF).',
  copy='© 2026 · Minden jog fenntartva',
  spine='TENGERALATTJÁRÓ-SZIMULÁTOR',
  goal='A CÉL: SORHAJÓKAPITÁNY, VIKTÓRIA-KERESZT',
  manual='HASZNÁLATI ÚTMUTATÓ',
 ),
 'en': dict(
  sub='SUBMARINE SIMULATOR',
  tag='MALTA, 1940. THE CONVOYS MUST NOT GET THROUGH.',
  body='Take command of <b>HMS UNDERTOW</b>, a small U-class submarine of the 10th Flotilla at Malta. '
       'Find Italian and German convoys by periscope and hydrophone, attack them with Mk VIII torpedoes, '
       'and survive the destroyers’ depth charges… if you dive deep enough.',
  feats=['35-mission career, 10 bonus tasks', 'From Midshipman to Captain, 17 decorations',
         'Night attacks, star shells, total blackout', 'Fleet actions with allied subs and Force K',
         '6 special operations: mines, photographs, divers', 'Italian submarines, salvoes, oil decoy, repairs at sea',
         'Radar, minefields, fog, gales, aircraft, hospital ship', 'Training in 18 lessons, patrol log, hall of fame'],
  burst=['35', 'MISSIONS!'],
  newver='NEW VERSION 2027',
  shots=[('en_torpedo', 'PERISCOPE: TORPEDO HIT!'), ('en_agyu', 'DECK GUN AT DUSK'), ('en_bombak', 'DEPTH CHARGES')],
  band='ENTERPRISE 128 · 128 KB RAM · SD CARD OR DISK · ENGLISH AND HUNGARIAN',
  lang2='ENGLISH · MAGYAR',
  story_h='THE MISSION',
  story=['Autumn 1940. Malta, the “unsinkable aircraft carrier”, is under siege. Every day Axis convoys run between Sicily '
         'and Libya: tanks, fuel and ammunition for Rommel’s army.',
         'Only the small U-class boats of the 10th Submarine Flotilla can stop them. You join HMS UNDERTOW as a '
         'Midshipman. Thirty-five patrols lie ahead before the campaign is over.',
         'Periscope depth. Silence on board. In the hydrophone, a destroyer’s screws grow louder…'],
  ranks_h='RANKS',
  ranks=['Midshipman', 'Sub-Lieutenant', 'Lieutenant', 'Lieutenant-Commander', 'Commander', 'Captain'],
  shots_h='SCREENS FROM THE GAME',
  shots2=[('v18_en_attack', 'From the bridge: a destroyer attacks'), ('v37_en_fan', 'A salvo: three torpedoes in a fan'), ('v26_en_radon', 'Type 291W radar, from 1943')],
  load_h='LOADING',
  load=['Copy <b>THEDEEP.COM</b> and <b>THEDEEP.DAT</b> into the same directory of your SD card (or disk).',
        'In IS-BASIC, change to that directory and type:', '<code>LOAD "THEDEEP.COM"</code>', 'then press ENTER.',
        'The game writes its saves (THEDEEP.SAV, .CAR, .LOG, .HOF, .KEY) there too, so the card must be writable.'],
  req_h='REQUIREMENTS',
  req='Enterprise 128 with <b>128 KB RAM</b>, EXOS 2.x, IS-BASIC. Joystick optional, keys can be redefined.',
  keys_h='CONTROLS',
  keys=[('Q / A', 'telegraph ahead / back'), ('← →', 'rudder'), ('W / S', 'flood / blow ballast'), ('↑ ↓', 'dive planes'),
        ('E', 'diesel / electric'), ('C', 'compressor'), ('P', 'periscope up / down'), ('Z / X', 'turn periscope'),
        ('SPACE', 'torpedo'), ('F', 'torpedo depth'), ('G', 'deck gun'), ('J', 'Lewis gun'), ('B', 'binoculars'), ('V', 'outside view'),
        ('TAB', 'chart'), ('Y / L', 'radar / echo sounder'), ('N', 'zoom'), ('T / ERASE', 'time warp + / −'), ('1 2 3', 'radio'), ('4 5 6 7', 'salvo, decoy, repair, roger'), ('F1 / F2', 'save / load'),
        ('H K D', 'task, keys, damage'), ('ESC', 'pause (M: main menu)')],
  tips_h='ADVICE FOR THE CAPTAIN',
  tips=['Aircraft fly by day: dive below 15 m.', 'After a hit, go below 80 m, under the thermocline. Below 100 m the hull groans!',
        'The diesel only runs on the surface. Switch to electric before diving.', 'Torpedoes run at 45 knots for 4.5 km. Aim ahead of the ship!',
        'A sharp, ringing ping: a destroyer\'s ASDIC is hunting you!', 'Never attack the hospital ship (red cross): court martial!'],
  cred_h='ABOUT THE GAME',
  cred='An original game written for the Enterprise 128. The full story is in the user manual (PDF).',
  copy='© 2026 · All rights reserved',
  spine='SUBMARINE SIMULATOR',
  goal='THE GOAL: CAPTAIN, VICTORIA CROSS',
  manual='USER MANUAL',
 ),
}

_LOGO = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'enterprise_logo.svg')).read()
_LOGO_IN = _LOGO[_LOGO.find('>') + 1:_LOGO.rfind('</svg>')].replace('fill="#000" fill-rule', 'fill="#fff" fill-rule')


def ep_logo(w_mm, shadow=True):
    """the Enterprise logo: white stencil letters and six colour bars on a black plate (vector, traced)"""
    h = w_mm * 80 / 336
    sh = f'box-shadow:{w_mm*0.025:.2f}mm {w_mm*0.035:.2f}mm 0 rgba(0,0,0,.5);' if shadow else ''
    return (f'<svg viewBox="0 0 336 80" width="{w_mm}mm" height="{h:.2f}mm" style="display:block;background:#000;{sh}">'
            f'{_LOGO_IN}</svg>')


_L128 = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'enterprise_128_logo.svg')).read()


def ep128_logo(w_mm):
    """the ENTERPRISE ONE TWO EIGHT logo for a dark ground (the same as on the EPSUITE poster), for the A3 poster"""
    return f'<svg viewBox="60 0 4464 1415" width="{w_mm}mm" height="{w_mm * 1415 / 4464:.2f}mm" style="display:block">{_L128[_L128.find(">") + 1:_L128.rfind("</svg>")]}</svg>'


FONTDIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'fonts')
FONTFACES = ''.join(
    f"@font-face {{ font-family:'{n}'; font-weight:{w}; font-style:{st}; src:url('file://{FONTDIR}/{f}.woff2') format('woff2') }}\n"
    for n, w, st, f in [('Inter Display', 900, 'normal', 'InterDisplay-Black'), ('Inter Display', 900, 'italic', 'InterDisplay-BlackItalic'), ('Inter Display', 800, 'italic', 'InterDisplay-ExtraBoldItalic'), ('Inter Display', 800, 'normal', 'InterDisplay-Black'), ('Inter', 400, 'normal', 'Inter-Regular'), ('Inter', 400, 'italic', 'Inter-Italic'), ('Inter', 600, 'normal', 'Inter-SemiBold'), ('Inter', 700, 'normal', 'Inter-Bold'), ('Inter', 800, 'normal', 'Inter-ExtraBold'), ('Inter', 900, 'normal', 'Inter-ExtraBold'), ('Unifont', 400, 'normal', 'unifont')])


FONTS = FONTFACES + '''
@page { margin:0 }
* { box-sizing:border-box; margin:0; padding:0 }
html,body { background:#fff }
body { font-family:'Inter',sans-serif; -webkit-print-color-adjust:exact; print-color-adjust:exact }
.pix { font-family:'Unifont',monospace }
img.shot { image-rendering:pixelated; display:block }
.abs { position:absolute }
'''


def stripes(w, h, vertical=False):
    """horizontal (or vertical) sunset stripes block as svg"""
    n = len(PAL)
    if vertical:
        r = ''.join(f'<rect x="{i*w/n}" y="0" width="{w/n+.05}" height="{h}" fill="{c}"/>' for i, c in enumerate(PAL))
    else:
        r = ''.join(f'<rect x="0" y="{i*h/n}" width="{w}" height="{h/n+.05}" fill="{c}"/>' for i, c in enumerate(PAL))
    return f'<svg viewBox="0 0 {w} {h}" preserveAspectRatio="none" width="100%" height="100%">{r}</svg>'


def chrome(p, the_size, deep_size, w, h, x_the, y_the, y_deep, ext=1.0):
    """chrome 'THE / DEEP' logo, svg in mm user units"""
    def layer(txt, x, y, size, anchor, ls):
        common = f'x="{x}" y="{y}" font-family="Inter Display" font-weight="900" font-size="{size}" text-anchor="{anchor}" letter-spacing="{ls}"'
        out = []
        steps = 14
        for i in range(steps, 0, -1):
            d = i * 0.09 * size / 20 * ext
            col = '#140626' if i > 2 else '#3a0f4a'
            out.append(f'<text {common} transform="translate({d:.2f},{d:.2f})" fill="{col}">{txt}</text>')
        out.append(f'<text {common} fill="none" stroke="#140626" stroke-width="{size*0.06:.2f}" stroke-linejoin="round">{txt}</text>')
        out.append(f'<text {common} fill="url(#{p}chr)" stroke="#fff" stroke-width="{size*0.012:.2f}">{txt}</text>')
        out.append(f'<text {common} fill="url(#{p}lines)" opacity=".35">{txt}</text>')
        return ''.join(out)
    defs = f'''<defs>
<linearGradient id="{p}chr" x1="0" y1="0" x2="0" y2="1">
 <stop offset="0" stop-color="#f4fbff"/><stop offset=".22" stop-color="#9fdcff"/><stop offset=".47" stop-color="#2f5fae"/>
 <stop offset=".5" stop-color="#0d1a40"/><stop offset=".53" stop-color="#7a3a2a"/><stop offset=".68" stop-color="#f0a060"/>
 <stop offset=".85" stop-color="#ffe9b8"/><stop offset="1" stop-color="#ffffff"/></linearGradient>
<pattern id="{p}lines" width="10" height="{deep_size*0.06:.2f}" patternUnits="userSpaceOnUse">
 <rect width="10" height="{deep_size*0.012:.2f}" fill="#140626"/></pattern>
</defs>'''
    sk = 'skewX(-9)'
    spark = (lambda cx, cy, r: f'<g transform="translate({cx},{cy})"><path d="M0 {-r} L{r*.12} {-r*.12} L{r} 0 L{r*.12} {r*.12} L0 {r} L{-r*.12} {r*.12} L{-r} 0 L{-r*.12} {-r*.12}Z" fill="#fff"/><circle r="{r*.18}" fill="#fff"/></g>')
    return (f'<svg viewBox="0 0 {w} {h}" width="{w}mm" height="{h}mm" style="overflow:visible">{defs}'
            f'<g transform="translate({w*0.08:.2f},0) {sk}">'
            + layer('THE', x_the, y_the, the_size, 'start', the_size * 0.08)
            + layer('DEEP', w / 2, y_deep, deep_size, 'middle', deep_size * 0.02)
            + '</g>'
            + spark(w * 0.86, y_deep - deep_size * 0.66, deep_size * 0.16)
            + spark(w * 0.2, y_deep - deep_size * 0.05, deep_size * 0.09)
            + '</svg>')


def burst(txt, size_mm, rot=-12):
    import math
    n = 22
    pts = []
    for i in range(n * 2):
        r = 50 if i % 2 == 0 else 40
        a = math.pi * i / n
        pts.append(f'{50+r*math.cos(a):.2f},{50+r*math.sin(a):.2f}')
    return (f'<svg viewBox="0 0 100 100" width="{size_mm}mm" height="{size_mm}mm" style="transform:rotate({rot}deg);overflow:visible">'
            f'<polygon points="{" ".join(pts)}" fill="#140626" transform="translate(2,2.5)"/>'
            f'<polygon points="{" ".join(pts)}" fill="#ffd23d" stroke="#140626" stroke-width="1.5"/>'
            f'<text x="50" y="52" text-anchor="middle" font-family="Inter Display" font-weight="900" font-size="34" fill="#d0244a">{txt[0]}</text>'
            f'<text x="50" y="67" text-anchor="middle" font-family="Inter Display" font-weight="900" font-size="11" fill="#140626" letter-spacing=".5">{txt[1]}</text>'
            '</svg>')


def shot(name, w_mm, cap=None, frame=True, capsize=3.2, ph=504):
    h = w_mm * ph / 640
    f = 'border:1.6mm solid #111;border-radius:2.5mm;box-shadow:0 0 0 .5mm #6a6a7a, 1.2mm 1.6mm 0 #000' if frame else ''
    c = f'<div class="pix" style="color:#ffd65a;font-size:{capsize}mm;text-align:center;margin-top:1.4mm;letter-spacing:.2mm">{cap}</div>' if cap else ''
    return (f'<div style="width:{w_mm+ (3.2 if frame else 0)}mm"><div style="{f};overflow:hidden;background:#000">'
            f'<img class="shot" src="file://{SH}/{name}.png" style="width:{w_mm}mm;height:{h:.2f}mm"></div>{c}</div>')


# ---------------- POSTER -----------------
def poster(lang, bleed=3, cover=False):
    t = T[lang]
    W, H = 297 + 2 * bleed, 420 + 2 * bleed
    b = bleed
    css = FONTS + f'@page {{ size:{W}mm {H}mm }} .page {{ position:relative; width:{W}mm; height:{H}mm; overflow:hidden; background:#07061c }}'
    feats = ''.join(f'<div style="display:flex;gap:2mm;align-items:baseline;margin-bottom:1.6mm"><span style="color:#ff9a1a;font-size:4.2mm">▶</span><span>{f}</span></div>' for f in t['feats'])
    shots = ''.join(shot(n, 72, c, ph=547) for n, c in t['shots'])
    if cover:
        feats_or_title = (f'<div style="margin-top:5mm;text-align:center;font-family:\'Inter Display\';font-weight:900;font-style:italic;'
                          f'font-size:11mm;letter-spacing:.8mm;color:#9fdcff;text-shadow:.8mm .8mm 0 #2b1a7a">{t["manual"]}</div>')
    else:
        feats_or_title = (f'<div style="display:grid;grid-template-columns:1fr 1fr;column-gap:10mm;margin:4.5mm 4mm 0;'
                          f'font-size:4.3mm;font-weight:700;color:#fff">{feats}</div>')
    new = '' if cover else f'''<div class="abs" style="right:{b+12}mm;top:{b+29}mm;transform:rotate(4deg);background:#e0203a;color:#fff;border:.9mm solid #fff;padding:1.6mm 6mm 1.9mm;
  font-family:'Inter Display';font-weight:900;font-style:italic;font-size:11mm;line-height:1;letter-spacing:.3mm;box-shadow:1.2mm 1.2mm 0 #020812">{t['newver']}</div>'''
    html = f'''<!DOCTYPE html><html><head><meta charset="utf-8"><style>{css}</style></head><body><div class="page">
<div class="abs" style="left:0;top:{-32}mm;width:{W}mm;height:{W*1.04:.1f}mm">{scene('ps', night=True)}</div>
<div class="abs" style="left:0;top:{256+b}mm;width:{W}mm;height:{12}mm;background:linear-gradient(to bottom,rgba(7,6,28,0),#07061c 92%)"></div>
<!-- top band -->
<div class="abs" style="left:0;top:0;width:{W}mm;height:{b+19}mm;background:#07061c"></div>
<div class="abs" style="left:0;top:{b+19}mm;width:{W}mm;height:5mm">{stripes(100,6)}</div>
<div class="abs" style="left:{b+9}mm;top:{b+2}mm">{ep128_logo(49)}</div>
<div class="abs pix" style="right:{b+10}mm;top:{b+6}mm;color:#9fdcff;font-size:7.4mm;letter-spacing:1mm">{t['lang2']}</div>
<!-- logo -->
<div class="abs" style="left:{b+24}mm;top:{b+20}mm">{chrome('pt', 25, 76, 250, 96, 36, 25, 88)}</div>
<div class="abs" style="left:0;width:{W}mm;top:{b+112}mm;text-align:center;font-family:'Inter Display';font-weight:900;font-style:italic;
  font-size:10.5mm;letter-spacing:1.6mm;color:#fff4c8;-webkit-text-stroke:.3mm #140626;text-shadow:.8mm .8mm 0 #140626,0 0 2.5mm #ff4fa3,0 0 7mm #140626">{t['sub']}</div>
<div class="abs" style="right:{b+10}mm;top:{b+205}mm">{burst(t['burst'], 46)}</div>
{new}<!-- copy -->
<div class="abs" style="left:{b+14}mm;width:{297-28}mm;top:{b+265}mm;color:#fff">
 <div style="font-family:'Inter Display';font-weight:900;font-style:italic;font-size:8.4mm;color:#ffd65a;letter-spacing:.2mm;text-align:center;
   text-shadow:.6mm .6mm 0 #b03a6a">{t['tag']}</div>
 <div style="font-size:3.95mm;line-height:1.5;margin:3.4mm 0 0;text-align:center;color:#e8e4ff">{t['body']}</div>
 <div style="display:flex;justify-content:space-between;margin-top:5mm">{shots}</div>
 {feats_or_title}
</div>
<!-- bottom band -->
<div class="abs" style="left:0;bottom:0;width:{W}mm;height:{b+15}mm;background:#07061c"></div>
<div class="abs" style="left:0;bottom:{b+15}mm;width:{W}mm;height:5mm;transform:scaleY(-1)">{stripes(100,6)}</div>
<div class="abs pix" style="left:0;width:{W}mm;bottom:{b+4.5}mm;text-align:center;color:#ffd65a;font-size:5.2mm;letter-spacing:.35mm">{t['band']}</div>
</div></body></html>'''
    return html


# ---------------- J-CARD -----------------
FLAP, SPINE, FRONT, P4, P5 = 15.9, 12.7, 63.5, 63.5, 62.0
JH = 101.6
JW = FLAP + SPINE + FRONT + P4 + P5


def jc_outside(t, p):
    x = 0
    parts = []
    # flap
    parts.append(f'''<div class="abs" style="left:0;top:0;width:{FLAP}mm;height:{JH}mm;background:#07061c;overflow:hidden">
 <div class="abs" style="left:0;top:0;width:3.2mm;height:{JH}mm">{stripes(6,100,True)}</div>
 <div class="abs" style="left:{FLAP/2+1.4}mm;top:{JH/2}mm;transform:translate(-50%,-50%) rotate(-90deg);white-space:nowrap;text-align:center">
  <div style="font-family:'Inter Display';font-weight:900;font-style:italic;font-size:5.4mm;color:#9fdcff;letter-spacing:.4mm">THE DEEP</div>
  <div class="pix" style="font-size:2.4mm;color:#ffd65a;letter-spacing:.2mm">ENTERPRISE 128 · {t['lang2']}</div>
  <div style="font-size:1.9mm;color:#aaa;margin-top:.4mm">{t['copy']}</div></div></div>''')
    x += FLAP
    # spine
    parts.append(f'''<div class="abs" style="left:{x}mm;top:0;width:{SPINE}mm;height:{JH}mm;background:#140626;overflow:hidden">
 <div class="abs" style="left:0;top:0;width:{SPINE}mm;height:9mm">{stripes(6,100,True)}</div>
 <div class="abs" style="left:{SPINE/2}mm;top:{9+(JH-9)/2}mm;transform:translate(-50%,-50%) rotate(-90deg);white-space:nowrap;display:flex;align-items:center;gap:1.8mm">
  {ep_logo(17, shadow=False)}
  <span style="font-family:'Inter Display';font-weight:900;font-style:italic;font-size:5.8mm;color:#ffd65a;letter-spacing:.25mm">THE DEEP</span>
  <span style="font-family:'Inter Display';font-weight:800;font-style:italic;font-size:2mm;color:#ff4fa3;letter-spacing:.15mm">{t['spine']}</span></div></div>''')
    x += SPINE
    # front
    parts.append(f'''<div class="abs" style="left:{x}mm;top:0;width:{FRONT}mm;height:{JH}mm;background:#07061c;overflow:hidden">
 <div class="abs" style="left:-10mm;top:1mm;width:{FRONT+20}mm;height:{JH}mm">{scene(p+'f')}</div>
 <div class="abs" style="left:0;top:0;width:{FRONT}mm;height:7mm;background:#07061c"></div>
 <div class="abs" style="left:0;top:7mm;width:{FRONT}mm;height:2.2mm">{stripes(100,6)}</div>
 <div class="abs" style="left:2.2mm;top:.7mm">{ep_logo(25.5, shadow=False)}</div>
 <div class="abs pix" style="left:30.5mm;top:1.7mm;font-size:3.6mm;color:#ffd65a;letter-spacing:.45mm">128</div>
 <div class="abs" style="left:1mm;top:10mm">{chrome(p+'c', 6.6, 21, 61, 28, 7.5, 7.2, 25.5, ext=.8)}</div>
 <div class="abs" style="left:0;width:{FRONT}mm;top:38.5mm;text-align:center;font-family:'Inter Display';font-weight:900;font-style:italic;
   font-size:3mm;letter-spacing:.35mm;color:#fff4c8;text-shadow:.25mm .25mm 0 #140626,0 0 .8mm #ff4fa3,0 0 2mm #140626">{t['sub']}</div>
 <div class="abs" style="right:2mm;top:47mm">{burst(t['burst'], 14)}</div>
 <div class="abs" style="left:0;bottom:0;width:{FRONT}mm;height:6.4mm;background:#07061c"></div>
 <div class="abs" style="left:0;bottom:6.4mm;width:{FRONT}mm;height:1.6mm;transform:scaleY(-1)">{stripes(100,6)}</div>
 <div class="abs pix" style="left:0;width:{FRONT}mm;bottom:1.5mm;text-align:center;font-size:2.7mm;color:#9fdcff;letter-spacing:.2mm">128 KB RAM · {t['lang2']}</div></div>''')
    x += FRONT
    # P4: story + ranks
    ranks = ''.join(f'<div style="display:flex;align-items:center;gap:1.4mm;margin:.55mm 0"><span style="display:inline-block;width:{6+i*1.6}mm;height:1.3mm;background:{PAL[min(5,i)]}"></span><span>{r}</span></div>' for i, r in enumerate(t['ranks']))
    story = ''.join(f'<p style="margin-bottom:1.8mm">{s}</p>' for s in t['story'])
    parts.append(f'''<div class="abs" style="left:{x}mm;top:0;width:{P4}mm;height:{JH}mm;background:#0b0a26;color:#e8e4ff;overflow:hidden">
 <div class="abs" style="left:0;top:0;width:{P4}mm;height:2.2mm">{stripes(100,6)}</div>
 <div style="padding:6mm 5mm 0 5mm">
 <div style="font-family:'Inter Display';font-weight:900;font-style:italic;font-size:4.6mm;color:#ffd65a;margin-bottom:2.4mm;text-shadow:.3mm .3mm 0 #b03a6a">{t['story_h']}</div>
 <div style="font-size:2.55mm;line-height:1.42">{story}</div>
 <div style="font-family:'Inter Display';font-weight:900;font-style:italic;font-size:3.4mm;color:#9fdcff;margin:2.6mm 0 1.2mm">{t['ranks_h']}</div>
 <div style="font-size:2.4mm;font-weight:600">{ranks}</div></div></div>''')
    x += P4
    # P5: screenshots
    s = ''.join(f'<div style="margin-bottom:2mm">{shot(n, 44, c, capsize=2.2)}</div>' for n, c in t['shots2'][:2])
    parts.append(f'''<div class="abs" style="left:{x}mm;top:0;width:{P5}mm;height:{JH}mm;background:#07061c;overflow:hidden">
 <div class="abs" style="left:0;top:0;width:{P5}mm;height:2.2mm">{stripes(100,6)}</div>
 <div style="padding:5.5mm 0 0;display:flex;flex-direction:column;align-items:center">
 <div style="font-family:'Inter Display';font-weight:900;font-style:italic;font-size:3.3mm;color:#ffd65a;margin-bottom:2.2mm;letter-spacing:.2mm">{t['shots_h']}</div>
 {s}</div></div>''')
    return ''.join(parts)


def jc_inside(t, lang):
    hd = lambda s, c='#b03a6a': f'<div style="font-family:\'Inter Display\';font-weight:900;font-style:italic;font-size:3.6mm;color:{c};margin:0 0 1.6mm;letter-spacing:.15mm">{s}</div>'
    parts = []
    x = 0
    # P5 inside: loading + requirements
    load = ''.join((f'<div style="font-family:\'Unifont\';font-size:3.4mm;background:#07061c;color:#ffd65a;padding:1.4mm 2mm;margin:1.4mm 0">{l[6:-7]}</div>'
                    if l.startswith('<code>') else f'<p style="margin-bottom:1.3mm">{l}</p>') for l in t['load'])
    parts.append(f'''<div class="abs" style="left:0;top:0;width:{P5}mm;height:{JH}mm;background:#fbf6ea;color:#1a1430;padding:6mm 5mm;overflow:hidden">
 <div class="abs" style="left:0;top:0;width:{P5}mm;height:2.2mm">{stripes(100,6)}</div>
 {hd(t['load_h'])}<div style="font-size:2.5mm;line-height:1.38">{load}</div>
 <div style="height:3mm"></div>{hd(t['req_h'])}<div style="font-size:2.5mm;line-height:1.38">{t['req']}</div>
 <div style="height:3mm"></div>{hd(t['cred_h'])}<div style="font-size:2.4mm;line-height:1.38">{t['cred']}</div>
 <div class="abs" style="left:5mm;bottom:4mm;font-size:2mm;color:#777">{t['copy']}</div></div>''')
    x += P5
    keys = ''.join(f'<tr><td style="font-family:Unifont;font-size:2.75mm;color:#140626;background:#ffd65a;padding:.1mm 1mm;white-space:nowrap;border-bottom:.35mm solid #fbf6ea">{k}</td><td style="padding:.1mm 0 .1mm 1.8mm">{v}</td></tr>' for k, v in t['keys'])
    parts.append(f'''<div class="abs" style="left:{x}mm;top:0;width:{P4}mm;height:{JH}mm;background:#fbf6ea;color:#1a1430;padding:6mm 5mm;overflow:hidden;border-left:.2mm dotted #ccc">
 <div class="abs" style="left:0;top:0;width:{P4}mm;height:2.2mm">{stripes(100,6)}</div>
 {hd(t['keys_h'])}<table style="border-collapse:collapse;font-size:2.45mm;line-height:1.22">{keys}</table></div>''')
    x += P4
    tips = ''.join(f'<div style="display:flex;gap:1.4mm;margin-bottom:1.5mm"><span style="color:#e0604a">▶</span><span>{s}</span></div>' for s in t['tips'])
    parts.append(f'''<div class="abs" style="left:{x}mm;top:0;width:{FRONT}mm;height:{JH}mm;background:#fbf6ea;color:#1a1430;padding:6mm 5mm;overflow:hidden;border-left:.2mm dotted #ccc">
 <div class="abs" style="left:0;top:0;width:{FRONT}mm;height:2.2mm">{stripes(100,6)}</div>
 {hd(t['tips_h'])}<div style="font-size:2.5mm;line-height:1.36">{tips}</div>
 <div style="margin-top:3mm;font-size:2.4mm;line-height:1.36">
 <img src="file://{SH}/{lang}_final.png" class="shot" style="width:53mm;height:auto;border:.8mm solid #140626;border-radius:1mm">
 <div class="pix" style="font-size:2.5mm;color:#b03a6a;text-align:center;margin-top:1mm">{t['goal']}</div></div></div>''')
    x += FRONT
    parts.append(f'<div class="abs" style="left:{x}mm;top:0;width:{SPINE+FLAP}mm;height:{JH}mm;background:#fbf6ea"></div>')
    return ''.join(parts)


def marks_svg(PW, PH, x0, y0, folds_x, color='#000'):
    """crop marks at trim corners + fold marks (dashed) in the margin"""
    L, G = 6, 2  # mark length, gap from trim
    s = []
    for xx in (x0, x0 + JW):
        s.append(f'<line x1="{xx}" y1="{y0-G-L}" x2="{xx}" y2="{y0-G}"/><line x1="{xx}" y1="{y0+JH+G}" x2="{xx}" y2="{y0+JH+G+L}"/>')
    for yy in (y0, y0 + JH):
        s.append(f'<line x1="{x0-G-L}" y1="{yy}" x2="{x0-G}" y2="{yy}"/><line x1="{x0+JW+G}" y1="{yy}" x2="{x0+JW+G+L}" y2="{yy}"/>')
    f = []
    for xx in folds_x:
        f.append(f'<line x1="{xx}" y1="{y0-G-L}" x2="{xx}" y2="{y0-G}"/><line x1="{xx}" y1="{y0+JH+G}" x2="{xx}" y2="{y0+JH+G+L}"/>')
    return (f'<svg class="abs" style="left:0;top:0" width="{PW}mm" height="{PH}mm" viewBox="0 0 {PW} {PH}">'
            f'<g stroke="{color}" stroke-width=".2">{"".join(s)}</g>'
            f'<g stroke="{color}" stroke-width=".25" stroke-dasharray="1 .8">{"".join(f)}</g></svg>')


def jcard(lang, mode, side=None):
    """mode 'home': A4 landscape, crop+fold marks, 2 pages (outside, inside mirrored for short-edge duplex).
       mode 'print': trim+3mm bleed per page. side: None both, 'out' / 'in' single page (for PNG)."""
    t = T[lang]
    p = 'j' + lang
    out_folds = [FLAP, FLAP + SPINE, FLAP + SPINE + FRONT, FLAP + SPINE + FRONT + P4]
    in_folds = [JW - f for f in out_folds]
    if mode == 'home':
        PW, PH = 297, 210
        x0, y0 = (PW - JW) / 2, (PH - JH) / 2
        bl = 3
    else:
        bl = 3
        PW, PH = JW + 2 * bl, JH + 2 * bl
        x0, y0 = bl, bl
    css = FONTS + f'@page {{ size:{PW}mm {PH}mm }} .page {{ position:relative; width:{PW}mm; height:{PH}mm; overflow:hidden; page-break-after:always; background:#fff }}'
    pages = []
    for sd in (['out', 'in'] if side is None else [side]):
        content = jc_outside(t, p + sd) if sd == 'out' else jc_inside(t, lang)
        folds = out_folds if sd == 'out' else in_folds
        # bleed: draw an enlarged clone behind by stretching background edges: simple approach = edge colour boxes
        edge = '#07061c' if sd == 'out' else '#fbf6ea'
        bleedbox = f'<div class="abs" style="left:{x0-bl}mm;top:{y0-bl}mm;width:{JW+2*bl}mm;height:{JH+2*bl}mm;background:{edge}"></div>'
        # stripes reaching into the top bleed on inside/outside panels
        inner = f'<div class="abs" style="left:{x0}mm;top:{y0}mm;width:{JW}mm;height:{JH}mm">{content}</div>'
        legend = ''
        mk = ''
        if mode == 'home':
            mk = marks_svg(PW, PH, x0, y0, [x0 + f for f in folds])
            lbl = {'hu': ('KÜLSŐ OLDAL', 'BELSŐ OLDAL', 'Nyomtatás 100%-os méretben (ne „oldalhoz igazítva”), kétoldalasan, a RÖVID él mentén fordítva. '
                          'Vágás a sarokjeleknél, hajtás a szaggatott jeleknél. Az 5. panel 1,5 mm-rel keskenyebb, hogy befelé hajtva elférjen.'),
                   'en': ('OUTSIDE', 'INSIDE', 'Print at 100% (not “fit to page”), double-sided, flipping on the SHORT edge. '
                          'Cut at the corner marks, fold at the dashed marks. Panel 5 is 1.5 mm narrower so it folds inside.')}[lang]
            legend = (f'<div class="abs" style="left:{x0}mm;top:{y0+JH+12}mm;width:{JW}mm;font-size:2.6mm;color:#555;line-height:1.35">'
                      f'<b>THE DEEP · J-card · {lbl[0] if sd=="out" else lbl[1]}</b> · 101,6 × {JW:.1f} mm<br>{lbl[2]}</div>')
            names = (['FLAP', 'SPINE', 'FRONT', '4', '5'] if sd == 'out' else ['5', '4', 'FRONT', 'SPINE', 'FLAP'])
            ws = [FLAP, SPINE, FRONT, P4, P5] if sd == 'out' else [P5, P4, FRONT, SPINE, FLAP]
            xx = x0
            for nm, w in zip(names, ws):
                legend += f'<div class="abs" style="left:{xx}mm;width:{w}mm;top:{y0-14}mm;text-align:center;font-size:2.2mm;color:#888">{nm}</div>'
                xx += w
        pages.append(f'<div class="page">{bleedbox}{inner}{mk}{legend}</div>')
    return f'<!DOCTYPE html><html><head><meta charset="utf-8"><style>{css}</style></head><body>{"".join(pages)}</body></html>', PW, PH


if __name__ == '__main__':
    sizes = {}
    for lang in ('hu', 'en'):
        open(f'{OUT}/poster_{lang}.html', 'w').write(poster(lang))
        for mode in ('home', 'print'):
            h, pw, ph = jcard(lang, mode)
            open(f'{OUT}/jcard_{lang}_{mode}.html', 'w').write(h)
        for sd in ('out', 'in'):
            h, pw, ph = jcard(lang, 'print', sd)
            open(f'{OUT}/jcard_{lang}_{sd}.html', 'w').write(h)
            sizes['jcard'] = (pw, ph)
    print(sizes, JW)


def build_all():
    prepare_shots()
    jobs = []  # (html, png, w_mm, h_mm)
    for lang in ('hu', 'en'):
        f = f'{OUT}/poster_{lang}.html'; open(f, 'w').write(poster(lang))
        jobs.append((f, f'poster_{lang}', 303, 426))
        f = f'{OUT}/cover_{lang}.html'; open(f, 'w').write(poster(lang, bleed=0, cover=True))
        jobs.append((f, f'cover_{lang}', 297, 420))
        for mode in ('print', 'home'):
            for sd in ('out', 'in'):
                h, pw, ph = jcard(lang, mode, sd)
                f = f'{OUT}/jcard_{lang}_{mode}_{sd}.html'; open(f, 'w').write(h)
                jobs.append((f, f'jcard_{lang}_{mode}_{sd}', pw, ph))
    return jobs
