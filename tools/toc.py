#!/usr/bin/env python3
"""Manual PDF with a clickable table of contents, page numbers and bookmarks.

usage: toc.py BROWSER docs/manual.html OUT.pdf

1. Gives every chapter heading (<h2>N. ...) an id and rebuilds the <div class="toc">
   as links (title ..... page) into a temporary HTML next to the original
   (so the relative image paths still work).
2. Prints it with headless Chrome, reads the page of every chapter from the
   PDF's named destinations (Chrome writes one for each id).
3. Prints again with the page numbers filled in (the TOC keeps its size, so the
   pages do not move; checked), stamps the page number at the foot of every page
   but the cover, and adds the chapters as PDF bookmarks.
"""
import html, io, logging, os, re, subprocess, sys
logging.getLogger("pypdf").setLevel(logging.ERROR)   # harmless "Object count" warnings
from pypdf import PdfReader, PdfWriter
from reportlab.pdfgen import canvas

browser, src, out = sys.argv[1], sys.argv[2], sys.argv[3]
text = open(src, encoding='utf-8').read()

H2 = re.compile(r'<h2( class="brk")?>(\d+)\.\s*(.*?)</h2>', re.S)
chapters = []                                   # (id, number, title)
def _id(m):
    n = int(m.group(2))
    title = re.sub(r'<[^>]+>', '', m.group(3)).strip()
    chapters.append(('ch%d' % n, n, html.unescape(title)))
    return '<h2%s id="ch%d">%d. %s</h2>' % (m.group(1) or '', n, n, m.group(3))
text = H2.sub(_id, text)

CSS = """<style>
.toc a { display: flex; color: inherit; text-decoration: none; }
.toc a .t { white-space: nowrap; }
.toc a .d { flex: 1; border-bottom: 1px dotted #7a8a99; margin: 0 4pt 5pt 4pt; }
.toc a .p { min-width: 16pt; text-align: right; }
</style></head>"""

def build(pages):
    rows = ''.join('<a href="#%s"><span class="t">%d. %s</span><span class="d"></span><span class="p">%s</span></a>\n'
                   % (cid, n, html.escape(t), pages.get(cid, '00')) for cid, n, t in chapters)
    t = re.sub(r'<div class="toc">.*?</div>', '<div class="toc">\n' + rows + '</div>', text, count=1, flags=re.S)
    return t.replace('</head>', CSS, 1)

tmp_html = os.path.join(os.path.dirname(os.path.abspath(src)), '.toc_' + os.path.basename(src))
tmp_pdf = out + '.tmp.pdf'

def render(pages):
    open(tmp_html, 'w', encoding='utf-8').write(build(pages))
    subprocess.run([browser, '--headless', '--disable-gpu', '--no-sandbox', '--no-pdf-header-footer',
                    '--print-to-pdf=' + tmp_pdf, 'file://' + tmp_html],
                   check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    r = PdfReader(tmp_pdf)
    found = {}
    for name, dest in r.named_destinations.items():
        name = str(name).lstrip('/')
        if name in dict((c[0], 1) for c in chapters):
            found[name] = r.get_destination_page_number(dest) + 1
    return r, found

r, pages = render({})
missing = [c[0] for c in chapters if c[0] not in pages]
if missing:
    sys.exit('toc.py: no destination for ' + ', '.join(missing))
r, pages2 = render({k: str(v) for k, v in pages.items()})
if pages2 != pages:                              # the numbers moved something: once more
    pages = pages2
    r, pages2 = render({k: str(v) for k, v in pages.items()})
    if pages2 != pages:
        sys.exit('toc.py: page numbers do not settle')

w = PdfWriter(clone_from=r)
for i, page in enumerate(w.pages):
    if i == 0:
        continue                                 # the cover
    pw, ph = float(page.mediabox.width), float(page.mediabox.height)
    buf = io.BytesIO()
    c = canvas.Canvas(buf, pagesize=(pw, ph))
    c.setFont('Helvetica', 8)
    c.setFillColorRGB(0.35, 0.42, 0.5)
    c.drawCentredString(pw / 2, 14, str(i + 1))
    c.save()
    buf.seek(0)
    page.merge_page(PdfReader(buf).pages[0])
for cid, n, t in chapters:
    w.add_outline_item(title='%d. %s' % (n, t), page_number=pages[cid] - 1)
w.page_mode = '/UseOutlines'
with open(out, 'wb') as f:
    w.write(f)
os.remove(tmp_pdf)
os.remove(tmp_html)
print(out, ' '.join('%s:%d' % (c[0], pages[c[0]]) for c in chapters))
