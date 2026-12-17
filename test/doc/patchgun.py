# 2026-12-17 (Balázs: "Ez a szürke löveg itt nem látszódik"): the bridge 12-pdr / Lewis were drawn in colour 1
# (dark olive, same as the bridge front); now colour 2 (naval grey). Recolour old screenshots / video frames:
# bridge view = grey line at screen rows 306-307 with the dark bridge front below; gun pixels = old colour
# components in rows 272..305 whose bottom is row 305, narrower than 60 px.
import sys, numpy as np
OLD=np.array((36,36,0)); NEW=np.array((146,146,170))
def is_bridge(f):
    L,O=f[306,70],f[309,70]
    return (L!=O).any() and L.sum()>O.sum()+150 and all((f[306,x]==L).all() and (f[307,x]==L).all() and (f[309,x]==O).all() for x in (70,300,500,700))
def patch(f):
    if not is_bridge(f): return 0
    OLD,NEW=f[309,70].copy(),f[306,70].copy()   # colour 1 (bridge front) / colour 2 (its top line) of this palette
    m=(f[272:306]==OLD).all(axis=2)
    n=0; seen=np.zeros_like(m)
    for x0 in range(m.shape[1]):
        if not m[-1,x0] or seen[-1,x0]: continue
        st=[(m.shape[0]-1,x0)]; comp=[]; seen[st[0]]=True
        while st:
            a,b=st.pop(); comp.append((a,b))
            for c,d in ((a+1,b),(a-1,b),(a,b+1),(a,b-1)):
                if 0<=c<m.shape[0] and 0<=d<m.shape[1] and m[c,d] and not seen[c,d]: seen[c,d]=True; st.append((c,d))
        xs=[t[1] for t in comp]
        if max(xs)-min(xs)<60:
            for a,b in comp: f[272+a,b]=NEW
            n+=1
    return n
if __name__=='__main__':
    from PIL import Image
    for p in sys.argv[1:]:
        im=Image.open(p); mode=im.mode; f=np.array(im.convert('RGB'))
        if f.shape[:2]!=(600,768): continue
        n=patch(f)
        if n: Image.fromarray(f).convert(mode).save(p); print(p,n)
