# usage: newbase = fresh MY UNIFORM shot of a mission-1 cadet (gen62 start('R',1,0,0,0,0,[])) at /tmp/p63/newbase.png,
# oldbase = the previous docs/img/uni/hu_01.png at /tmp/p63/oldbase.png; run in docs/img: patchuni.py FILES
# BUILD 230: re-base old uniform shots onto the new jacket (buttons 72/92, pocket line y 93,
# medals 2 px right). picture lines 0..127 from the new base, old medal pixels (diff vs the
# old empty cadet jacket) pasted back, those in the medal block shifted +2 px (8 shot px).
import numpy as np, sys
from PIL import Image
I='/tmp/sub/docs/img/'
NB=np.array(Image.open('/tmp/p63/newbase.png').convert('RGB'))[138:538,64:704]
OB=np.array(Image.open('/tmp/p63/oldbase.png').convert('RGB'))
def patch(f,full):
    im=Image.open(I+f).convert('RGB'); A=np.array(im)
    O=A[138:538,64:704] if full else A
    N=O.copy(); N[:256]=NB[:256]
    d=np.any(O[:256]!=OB[:256],axis=2)
    ys,xs=np.nonzero(d)
    for y,x in zip(ys,xs):
        if 80<=y<152 and 356<=x<616: N[y,x+8]=O[y,x]
        else: N[y,x]=O[y,x]
    if full: A[138:538,64:704]=N; out=A
    else: out=N
    Image.fromarray(out).save(I+f)
    print(f,len(ys))
for f in sys.argv[1:]:
    patch(f, f.startswith('v'))
