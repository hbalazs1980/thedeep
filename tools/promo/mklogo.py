from PIL import Image, ImageFilter
import numpy as np, potrace, sys
src, out, blur = sys.argv[1], sys.argv[2], float(sys.argv[3])
a=np.array(Image.open(src).convert('RGB')).astype(int)
box=(9,3,345,83)
g=np.zeros(a.shape[:2],np.uint8); g[a.min(2)>170]=255; g[68:,:]=0
g=Image.fromarray(g).crop(box)
S=12
big=g.resize((g.width*S,g.height*S),Image.BICUBIC).filter(ImageFilter.GaussianBlur(S*blur))
bm=np.array(big)>128
path=potrace.Bitmap(~bm).trace(turdsize=30,alphamax=0.9,opticurve=True,opttolerance=0.4)
d=[]
for c in path:
    s=c.start_point; d.append(f'M{s.x/S:.2f} {s.y/S:.2f}')
    for seg in c.segments:
        if seg.is_corner: d.append(f'L{seg.c.x/S:.2f} {seg.c.y/S:.2f}L{seg.end_point.x/S:.2f} {seg.end_point.y/S:.2f}')
        else: d.append(f'C{seg.c1.x/S:.2f} {seg.c1.y/S:.2f} {seg.c2.x/S:.2f} {seg.c2.y/S:.2f} {seg.end_point.x/S:.2f} {seg.end_point.y/S:.2f}')
    d.append('Z')
W,H=g.width,g.height
bars=[(19,'#ff2b20'),(73,'#ff9327'),(127,'#ffff2a'),(181,'#2a9a3a'),(235,'#1d91ea'),(289,'#ff2554')]
r=''.join(f'<rect x="{x-9}" y="68.5" width="{50 if x!=289 else 47}" height="5" fill="{c}"/>' for x,c in bars)
open(out,'w').write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}"><path d="{"".join(d)}" fill="#000" fill-rule="evenodd"/>{r}</svg>')
