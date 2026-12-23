# 2026-12-23: the three heading lines of the orders page are centred as one (BUILD 279).
# Re-centres them in the older manual pictures instead of shooting them again:
# each line has its own colour (white number, red title, yellow date), rows 3..5.
import sys
from PIL import Image
I='/tmp/sub/docs/img/'
N=['v37_%s_brief','v52_%s_orders','v52_%s_orders30','v62_%s_orders5','v62_%s_orders9','v65_%s_orders']
def fix(p):
    im=Image.open(p).convert('RGB'); W,H=im.size; px=im.load()
    bg=px[W//2,H-90]; xs=[x for x in range(W) if px[x,H//2+60]==bg or px[x,H//2]==bg]; cx=(xs[0]+xs[-1]+1)/2
    ys=[y for y in range(H) if px[W//2,y]!=(0,0,0)]; y0=ys[0]; R=16     # a text row = 16 px, page starts at y0
    a,b=y0+3*R-6,y0+6*R+2
    pts={}
    for y in range(a,b):
        for x in range(xs[0],xs[-1]+1):
            if px[x,y]!=bg: pts.setdefault(px[x,y],[]).append((x,y))
    assert len(pts)==3,(p,{k:len(v) for k,v in pts.items()})
    for v in pts.values():
        for q in v: px[q]=bg
    for c,v in sorted(pts.items()):
        l=min(x for x,_ in v); r=max(x for x,_ in v)+1; d=round((cx-(l+r)/2)/2)*2
        for x,y in v: px[x+d,y]=c
        print(p[-22:],c,d)
    im.save(p)
if __name__=='__main__':
    for l in ('hu','en'):
        for n in N: fix(I+n%l+'.png')
