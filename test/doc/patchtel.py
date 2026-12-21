# Re-draw the 12-pdr's telescope (BUILD 237) on the old gun-sight shots:
# the old grey bar (rows 100..104, x 114..139) becomes sea, then the new
# boxes of gun.asm gs_gbx are painted in the shot's own colours.
import sys
from PIL import Image
X=lambda x:64+2*x
Y=lambda r:66+2*r
NEW=[(92,4,125,129,2),(96,5,123,131,2),(92,9,125,126,3),(103,3,131,141,1),(101,6,117,135,1),(103,2,123,129,2)]
for f in sys.argv[1:]:
    im=Image.open(f).convert('RGB'); px=im.load()
    grey=px[X(127),Y(102)]; dark=px[X(150),Y(110)]
    assert grey!=dark, f
    col={1:dark,2:grey,3:(255,255,255)}
    for r in range(100,105):
        sea=px[X(110),Y(r)]
        for x in range(X(114),X(140)):
            for y in (Y(r),Y(r)+1): px[x,y]=sea
    for r0,n,x0,x1,c in NEW:
        for y in range(Y(r0),Y(r0+n)):
            for x in range(X(x0),X(x1)): px[x,y]=col[c]
    im.save(f)
