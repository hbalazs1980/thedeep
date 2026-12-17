# 2026-12-17 (Balázs chose "Felhők feljebb"): no cloud in view rows 48..55 (screen rows 162..177 of 768x600 shots),
# so the flame bands 12-13 always glow. Old screenshots: white cloud bodies (components whose other neighbours are only
# sky or the grey cloud shade) lose their pixels in rows 162..177, and the grey shade just under them goes too.
import sys, numpy as np
from collections import Counter
Y0,Y1=162,178
WHITE=np.array((255,255,255))
def patch(f):
    H,W,_=f.shape
    wm=(f==WHITE).all(axis=2)
    bg={}
    for y in range(140,Y1):
        row=[tuple(c) for c in f[y,64:704]]
        bg[y]=np.array(Counter(row).most_common(1)[0][0])
    seen=np.zeros_like(wm); n=0
    for y in range(Y0,Y1):
        for x in range(64,704):
            if not wm[y,x] or seen[y,x]: continue
            st=[(y,x)]; comp=[]; seen[y,x]=True; ok=True; nbr=set()
            while st:
                a,b=st.pop(); comp.append((a,b))
                for c,d in ((a+1,b),(a-1,b),(a,b+1),(a,b-1)):
                    if not (100<=c<Y1+2 and 64<=d<704): ok=False; continue
                    if wm[c,d]:
                        if not seen[c,d]: seen[c,d]=True; st.append((c,d))
                    else: nbr.add(tuple(f[c,d]))
            if not ok or len(comp)<12: continue
            sky={tuple(bg[yy]) for yy in bg}
            if any(c not in sky and c!=(146,146,170) for c in nbr): continue    # touches a hull, smoke edge, text...
            if not any(a>=Y0 for a,b in comp): continue
            for a,b in comp:
                if a>=Y0:
                    f[a,b]=bg[a]
                    for k in (1,2,3,4):
                        if a+k<Y1 and (f[a+k,b]==(146,146,170)).all(): f[a+k,b]=bg[a+k]
            n+=1
    return n
if __name__=='__main__':
    from PIL import Image
    for p in sys.argv[1:]:
        im=Image.open(p); mode=im.mode; f=np.array(im.convert('RGB'))
        if f.shape[:2]!=(600,768): continue
        n=patch(f)
        if n: Image.fromarray(f).convert(mode).save(p); print(p,n)
