# foot.py : docs/img: the old key line under the TAB chart -> the new one (it is the same line of text in every picture)
from PIL import Image,ImageChops
import glob
D='/tmp/sub/docs/img/'; B=(64,523,704,538); pre={}
for l in ('hu','en'): pre[l]=[Image.open('/tmp/dt/mzf_%s_%s0.png'%(l,t)).convert('RGB').crop(B) for t in ('old','new')]
hit=[];rest=[]
for f in sorted(glob.glob(D+'**/*.png',recursive=True)):
    im=Image.open(f)
    if im.size!=(768,600): continue
    c=im.convert('RGB').crop(B)
    if len(set(c.getdata()))>3: continue
    for l,(o,n) in pre.items():
        if ImageChops.difference(c,o).getbbox() is None:
            r=im.convert('RGB'); r.paste(n,B[:2]); r.save(f,optimize=True); hit.append(f[len(D):]); break
    else:
        if (255,255,0) in set(c.getdata()) or c.getpixel((2,10))==pre['hu'][0].getpixel((2,10)): rest.append(f[len(D):])
print(len(hit),hit)
