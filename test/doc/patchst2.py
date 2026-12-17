import sys, glob, numpy as np
from PIL import Image
from numpy.lib.stride_tricks import sliding_window_view
R=(432,50,624,64); A=(432,46,624,50)
src={'hu':Image.open(sys.argv[1]).convert('RGB'),'en':Image.open(sys.argv[2]).convert('RGB')}
n=0
for f in sorted(glob.glob('/tmp/sub/docs/img/*.png')):
    im=Image.open(f); a=np.array(im.convert('RGB')); ch=False
    if a.shape[0]*a.shape[1]>2_000_000: continue
    for l in ('hu','en'):
        for sc in (1,2):
            b=np.array(src[l].crop(R)).repeat(sc,0).repeat(sc,1); top=np.array(src[l].crop(A)).repeat(sc,0).repeat(sc,1)
            h,w,_=b.shape; H,W,_=a.shape; th=top.shape[0]
            r=sliding_window_view(a[:,:,0],(1,w))[:,:,0,:]
            ys,xs=np.nonzero((r==b[0,:,0]).all(-1))
            for y,x in zip(ys,xs):
                if y+h<=H and y>=th and (a[y:y+h,x:x+w]==b).all() and not (a[y-th:y,x:x+w]==top).all():
                    a[y-th:y,x:x+w]=top; ch=True; n+=1
    if ch: Image.fromarray(a).save(f, optimize=True)
print('fixed',n)
