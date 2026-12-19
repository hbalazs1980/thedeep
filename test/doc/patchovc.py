# 2026-12-19: overcast/rain/gale sea palette changed (grey band under the horizon removed):
# recolour the manual figures row by row from a reference pair (same scene, old and new build)
import sys
from PIL import Image
old=Image.open(sys.argv[1]).convert('RGB'); new=Image.open(sys.argv[2]).convert('RGB')
m={}
for y in range(600):
    a=old.getpixel((110,y)); b=new.getpixel((110,y))
    if a!=b: m[y]=(a,b)
for f in sys.argv[3:]:
    im=Image.open(f).convert('RGB'); px=im.load(); n=0
    bord=px[2,300]
    for y,(a,b) in m.items():
        x0,x1=0,767
        if a==bord:     # this band had the border colour: only inside the view of a neighbouring row
            for dy in (-6,6,-10,10):
                xs=[x for x in range(768) if px[x,y+dy]!=bord]
                if xs: x0,x1=xs[0],xs[-1]; break
        for x in range(x0,x1+1):
            if px[x,y]==a: px[x,y]=b; n+=1
    im.save(f); print(f,n,'px')
