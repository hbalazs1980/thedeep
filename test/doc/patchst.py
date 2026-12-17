# replace the old status line label (SÜLLYESZTVE: / TONS SUNK:) in the manual
# images by the game's new one (BRT: / GRT:), pixel for pixel
import sys, glob, numpy as np
from PIL import Image
from numpy.lib.stride_tricks import sliding_window_view
R=(432,50,624,64)
old={'hu':np.array(Image.open('/tmp/sub/docs/img/v13_hu_fog.png').convert('RGB').crop(R)),
     'en':np.array(Image.open('/tmp/sub/docs/img/v13_en_fog.png').convert('RGB').crop(R))}
new={'hu':np.array(Image.open(sys.argv[1]).convert('RGB').crop(R)),
     'en':np.array(Image.open(sys.argv[2]).convert('RGB').crop(R))}
dry=len(sys.argv)>3
n=0
for f in sorted(glob.glob('/tmp/sub/docs/img/*.png')):
    im=Image.open(f); mode=im.mode; a=np.array(im.convert('RGB')); ch=False
    if a.shape[0]*a.shape[1]>2_000_000: continue
    for l in ('hu','en'):
        for sc in (1,2):
            b=old[l].repeat(sc,0).repeat(sc,1); nb=new[l].repeat(sc,0).repeat(sc,1)
            h,w,_=b.shape; H,W,_=a.shape
            r=sliding_window_view(a[:,:,0],(1,w))[:,:,0,:]
            ys,xs=np.nonzero((r==b[0,:,0]).all(-1))
            for y,x in zip(ys,xs):
                if y+h<=H and (a[y:y+h,x:x+w]==b).all():
                    a[y:y+h,x:x+w]=nb; ch=True; n+=1
    if ch and not dry:
        out=Image.fromarray(a)
        out.save(f, optimize=True)
print('patched',n)
