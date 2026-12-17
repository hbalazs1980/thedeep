# 2026-12-17 (Balázs: "X2-től legyen egyszínű, hogy elkerüljük a sakktáblát"): TAB chart at X2..X8 draws hills and
# mountains as plain sand now. Old screenshots (768x600): a cell-sized (12/24/48 px) sea or red block with land on all
# four sides inside the chart area becomes sand; a whole red cell next to land becomes sand.
import sys, numpy as np
SEA=(0,36,170); SAND=(182,146,85); RED=(255,36,0)
def patch(f):
    sea=(f==SEA).all(axis=2); sand=(f==SAND).all(axis=2); red=(f==RED).all(axis=2)
    if sea[140:540,64:450].mean()<0.3: return 0          # not the chart
    edge=(f==0).all(axis=2)|(f==(0,0,85)).all(axis=2); edge[:140]=True; edge[:,:68]=True
    yb=next((y for y in range(140,600) if edge[y,100]),600); edge[yb:]=True   # below the chart (footer)   # cells start at x 68 (sea margin left of it)   # outside the chart counts as land
    land=~sea|edge   # land, marks, text and the outside all count
    n=0
    for y in range(130,560):
        for x in range(68,460):
            if not (land[y-1,x] and land[y,x-1]) or not (sea[y,x] or red[y,x]): continue
            for s in (12,24,48):
                if y+s>=600 or x+s>=768: continue
                c=f[y,x]
                hh=s
                while hh>s//2 and (edge[y+hh-1,x] or not (f[y+hh-1,x]==c).all()): hh-=1   # a cell cut by the chart's bottom line
                blk=f[y:y+hh,x:x+s]
                if not (blk==c).all(): continue
                if (f[y+hh-1,x+s]==c).all() or (hh==s and (f[y+s,x+s-1]==c).all()): continue   # the block goes on: not a cell
                if not (land[y-1,x+s//2] and land[min(y+hh,599),x+s//2] and land[y+s//2,x-1] and land[y+s//2,x+s]): continue
                f[y:y+hh,x:x+s]=SAND; sand[y:y+hh,x:x+s]=True; sea[y:y+hh,x:x+s]=False; red[y:y+hh,x:x+s]=False; land[y:y+hh,x:x+s]=True; n+=1; break
    return n
if __name__=='__main__':
    from PIL import Image
    for p in sys.argv[1:]:
        im=Image.open(p); mode=im.mode; f=np.array(im.convert('RGB'))
        if f.shape[:2]!=(600,768): continue
        n=patch(f)
        if n: Image.fromarray(f).convert(mode).save(p); print(p,n)
