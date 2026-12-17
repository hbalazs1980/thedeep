# hydrophone figures: remove the old rising bubble dots, add own-noise grass on the baseline (2026-12-17)
# usage: patchhy.py in.png out.png [scale_crop]   (768x600 game frames; a_hidrofon* = crop (40,40,728,560) x2)
import sys, random
from PIL import Image
B=(219,255,170)
def patch(im, seed):
    W,H=im.size; px=im.load()
    seen=set()
    for y in range(112,274):
        for x in range(64,704):
            if px[x,y]!=B or (x,y) in seen: continue
            comp=[(x,y)]; st=[(x,y)]; seen.add((x,y))
            while st:
                a,b=st.pop()
                for c,d in ((a+1,b),(a-1,b),(a,b+1),(a,b-1)):
                    if 64<=c<704 and 100<=d<280 and (c,d) not in seen and px[c,d]==B:
                        seen.add((c,d)); comp.append((c,d)); st.append((c,d))
            xs=[p[0] for p in comp]; ys=[p[1] for p in comp]
            G=((0,73,0),(0,36,0))
            ring=[(a,b) for a in range(min(xs)-1,max(xs)+2) for b in range(min(ys)-1,max(ys)+2) if (a,b) not in comp]
            if max(xs)-min(xs)<=1 and max(ys)-min(ys)<=1 and max(ys)<272 and all(px[a,b] in G for a,b in ring):   # a 1x1 game pixel on the green: a bubble
                for a,b in comp:
                    # background of that row: the left neighbour outside the dot
                    px[a,b]=px[min(xs)-1,b]
    r=random.Random(seed)
    for i in range(8):
        x=64+2*r.randrange(16,304); h=r.choice((1,1,2,2,3,4))
        for yy in range(274-2*h,274):
            px[x,yy]=B; px[x+1,yy]=B
    return im
if __name__=='__main__':
    src,dst=sys.argv[1],sys.argv[2]
    im=Image.open(src).convert('RGB')
    if im.size==(768,600):
        patch(im,dst).save(dst)
    else:   # a_hidrofon: crop (40,40,728,560) x2 -> rebuild a 768x600 frame region, patch, scale back
        full=Image.new('RGB',(768,600))
        full.paste(im.resize((688,520),Image.NEAREST),(40,40))
        patch(full,dst)
        out=full.crop((40,40,728,560)).resize(im.size,Image.NEAREST)
        # keep annotation markers etc.: only copy back the patched band (rows 112..274 in game coords)
        o=im.copy(); band=out.crop((0,(112-40)*2,im.size[0],(276-40)*2)); o.paste(band,(0,(112-40)*2)); o.save(dst)
