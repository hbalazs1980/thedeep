# 2026-12-21: bonus ribbon cut-outs from v62_hu_uni35.png (all 10 bonus tasks):
# second row y 218-231, ribbon k at x 448+40k (OBE, Greek, Polish, Croix, LoM);
# DSO ribbon with two marks in row 1 (x 480-519, y 234-249); whole chest -> uni/bmedals.png
from PIL import Image
I='/tmp/sub/docs/img/'
im=Image.open(I+'v62_hu_uni35.png').convert('RGB')
for k,n in enumerate(['obe','greek','polish','croix','lom']):
    im.crop((448+40*k,218,488+40*k,232)).resize((80,28),Image.NEAREST).save(I+'uni/bon_%s.png'%n)
im.crop((480,234,520,250)).resize((80,32),Image.NEAREST).save(I+'uni/bon_dso2.png')
im.crop((432,210,656,266)).resize((224*3,56*3),Image.NEAREST).save(I+'uni/bmedals.png')
