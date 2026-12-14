"""Usage: python3 tools/promo/render.py [output dir]  (needs Chrome/Chromium, Pillow, img2pdf)"""
import subprocess, sys, os, math, shutil
sys.path.insert(0, os.path.dirname(__file__))
from build import build_all, WORK, ROOT
from PIL import Image
import img2pdf
R = os.path.join(WORK, 'render'); os.makedirs(R, exist_ok=True)
D = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else 'build/docs/promo'); os.makedirs(D + '/png', exist_ok=True)
BROWSER = os.environ.get('BROWSER') or next(b for b in ('chromium', 'chromium-browser', 'google-chrome', 'google-chrome-stable') if shutil.which(b))
DPI = 300; S = DPI / 96
out = {}
for html, name, w, h in build_all():
    wpx, hpx = math.ceil(w / 25.4 * 96), math.ceil(h / 25.4 * 96)
    png = f'{R}/{name}.png'
    subprocess.run([BROWSER, '--headless', '--no-sandbox', '--disable-gpu', '--hide-scrollbars',
                    f'--force-device-scale-factor={S}', f'--screenshot={png}', f'--window-size={wpx},{hpx}', 'file://' + html],
                   stderr=subprocess.DEVNULL, stdout=subprocess.DEVNULL, check=True)
    im = Image.open(png).convert('RGB')
    W, H = round(w / 25.4 * DPI), round(h / 25.4 * DPI)
    im = im.crop((0, 0, W, H)); im.save(png, dpi=(DPI, DPI), optimize=True)
    out[name] = (png, w, h)
    if name.startswith('cover_'):  # manual title page (A4 = A3 scaled), used by docs/manual*.html
        im.resize((round(210 / 25.4 * 220), round(297 / 25.4 * 220)), Image.LANCZOS).save(
            os.path.join(ROOT, 'docs', 'img', name + '.png'), dpi=(220, 220), optimize=True)
mm = img2pdf.mm_to_pt
def pdf(names, fn):
    w, h = out[names[0]][1:]
    open(f'{D}/{fn}', 'wb').write(img2pdf.convert([out[n][0] for n in names], layout_fun=img2pdf.get_layout_fun((mm(w), mm(h)))))
for L, LL in (('hu', 'HU'), ('en', 'EN')):
    pdf([f'poster_{L}'], f'THEDEEP_poszter_{LL}_A3_kifutoval.pdf')
    pdf([f'jcard_{L}_print_out', f'jcard_{L}_print_in'], f'THEDEEP_kazettaborito_{LL}_nyomdai.pdf')
    pdf([f'jcard_{L}_home_out', f'jcard_{L}_home_in'], f'THEDEEP_kazettaborito_{LL}_otthoni_A4.pdf')
    shutil.copy(out[f'poster_{L}'][0], f'{D}/png/THEDEEP_poszter_{LL}.png')
    shutil.copy(out[f'jcard_{L}_print_out'][0], f'{D}/png/THEDEEP_kazettaborito_{LL}_kulso.png')
    shutil.copy(out[f'jcard_{L}_print_in'][0], f'{D}/png/THEDEEP_kazettaborito_{LL}_belso.png')
print(D)
