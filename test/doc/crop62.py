# 2026-12-21: bonus ribbon + medal cut-outs from v62_hu_uni35.png (all 10 bonus tasks):
# bonus ribbon row (career.asm draw_brow, lines 72-78) y 282-295, ribbon k at x 448+40k (OBE, Greek, Polish, Croix, LoM);
# bonus medal row (career.asm BM_Y, lines 80-90) y 298-319, same x; each cut-out = ribbon over medal.
# DSO ribbon with two marks in row 1 (x 480-519, y 234-249) over its medal (y 250-271);
# whole chest -> uni/bmedals.png
from PIL import Image
I='/tmp/sub/docs/img/'
im=Image.open(I+'v62_hu_uni35.png').convert('RGB')
NAVY=im.getpixel((300,400))
def pair(rib,med,name):
    r=im.crop(rib); m=im.crop(med)
    out=Image.new('RGB',(40,r.height+4+m.height),NAVY)
    out.paste(r,(0,0)); out.paste(m,(0,r.height+4))
    out.resize((80,out.height*2),Image.NEAREST).save(I+'uni/bon_%s.png'%name)
for k,n in enumerate(['obe','greek','polish','croix','lom']):
    x=448+40*k
    pair((x,282,x+40,296),(x,298,x+40,320),n)
pair((480,234,520,250),(480,250,520,272),'dso2')
im.crop((432,226,656,324)).resize((224*3,98*3),Image.NEAREST).save(I+'uni/bmedals.png')
