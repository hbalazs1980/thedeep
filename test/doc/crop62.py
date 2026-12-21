# 2026-12-21: bonus ribbon + medal cut-outs from v62_hu_uni35.png (all 10 bonus tasks):
# bonus ribbon row (career.asm draw_brow, lines 72-78) y 282-295, ribbon k at x 424+32k (8 px pitch, BUILD 231) (OBE, Greek, Polish, Croix, LoM);
# bonus medal row (career.asm BM_Y, lines 80-90) y 298-319, same x; each cut-out = ribbon over medal.
# DSO ribbon with two marks in row 1 (x 456-487, y 234-249) over its medal (y 250-271);
# whole chest -> uni/bmedals.png
from PIL import Image
I='/tmp/sub/docs/img/'
im=Image.open(I+'v62_hu_uni35.png').convert('RGB')
NAVY=im.getpixel((300,400))
def pair(rib,med,name):
    r=im.crop(rib); m=im.crop(med)
    out=Image.new('RGB',(32,r.height+4+m.height),NAVY)
    out.paste(r,(0,0)); out.paste(m,(0,r.height+4))
    out.resize((64,out.height*2),Image.NEAREST).save(I+'uni/bon_%s.png'%name)
for k,n in enumerate(['obe','greek','polish','croix','lom']):
    x=424+32*k
    pair((x,282,x+32,296),(x,298,x+32,320),n)
pair((456,234,488,250),(456,250,488,272),'dso2')
im.crop((416,226,600,324)).resize((184*3,98*3),Image.NEAREST).save(I+'uni/bmedals.png')
# fig 11 (all regular decorations, no bonus: DSO with one bar): from the J-card shot
Image.open(I+'uni/hu_final.png').convert('RGB').crop((352,88,536,136)).resize((184*3,48*3),Image.NEAREST).save(I+'uni/medals.png')
