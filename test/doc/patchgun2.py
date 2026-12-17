# 2026-12-17 (Balázs: "a hídról ne lehessen látni a löveget ... vegyük le"): the 12-pdr is no longer drawn on the
# bridge; the Lewis (after a burst) stays, all in colour 2. Old screenshots / video frames (768x600): bridge = uniform
# colour-2 line at screen row 306 over the colour-1 front at 309. Gun-coloured (colour 1 or 2) components in rows
# 250..305 touching row 305: bottom run wider than 20 px = the 12-pdr -> erased to the row's sea colour (the centre
# aiming line is white down to row 285); narrower = the Lewis pillar -> whole Lewis in colour 2.
import sys, numpy as np
Y0,Y1=250,306
def is_bridge(f):
    L,O=f[306,70],f[309,70]
    return (L!=O).any() and int(L.sum())>int(O.sum())+150 and all((f[306,x]==L).all() and (f[307,x]==L).all() and (f[309,x]==O).all() for x in (70,300,500,700))
def patch(f):
    if not is_bridge(f): return 0
    L,O=f[306,70].copy(),f[309,70].copy()
    w=f[Y0:Y1]
    m=((w==L).all(axis=2))|((w==O).all(axis=2))
    seen=np.zeros_like(m); n=0; B=m.shape[0]-1
    for x0 in range(m.shape[1]):
        if not m[B,x0] or seen[B,x0]: continue
        st=[(B,x0)]; comp=[]; seen[B,x0]=True
        while st:
            a,b=st.pop(); comp.append((a,b))
            for c,d in ((a+1,b),(a-1,b),(a,b+1),(a,b-1),(a+1,b+1),(a+1,b-1),(a-1,b+1),(a-1,b-1)):
                if 0<=c<=B and 0<=d<m.shape[1] and m[c,d] and not seen[c,d]: seen[c,d]=True; st.append((c,d))
        bot=[b for a,b in comp if a==B]
        if max(bot)-min(bot)+1>20:
            xs=[b for a,b in comp]; xl,xr=min(xs)-3,max(xs)+3
            for a,b in comp:
                y=Y0+a
                if (f[271,b]==255).all() and y<=285: f[y,b]=(255,255,255); continue
                bg=f[y,xl] if not (f[y,xl]==255).all() else f[y,xr]
                f[y,b]=bg
        else:
            for a,b in comp: f[Y0+a,b]=L
        n+=1
    return n
if __name__=='__main__':
    from PIL import Image
    for p in sys.argv[1:]:
        im=Image.open(p); mode=im.mode; f=np.array(im.convert('RGB'))
        if f.shape[:2]!=(600,768): continue
        if patch(f): Image.fromarray(f).convert(mode).save(p); print(p)
