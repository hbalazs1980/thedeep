# pictures of the special operations for the manual: from the kept pictures of tesztrobot/sp1pic.py (/tmp/g103/<lang>_<op>_NN.png) and gen103.py
from PIL import Image
G, I = '/tmp/g103/', '/tmp/sub/docs/img/'
for l in ('hu', 'en'):
    for f, n in (('0_02', 'photo'), ('1_00', 'mine'), ('1_03', 'lane'), ('4_03', 'lane2'), ('2_03', 'hphoto'), ('3_01', 'char'), ('3_04', 'boom'), ('5_00', 'help'), ('5_02', 'raid'),
                 ('0_07', 'news0'), ('1_10', 'news1'), ('3_09', 'news3'), ('0_08', 'uni0'), ('4_11', 'uni6')):
        try: Image.open(G + '%s_%s.png' % (l, f)).convert('RGB').save(I + 'v103_%s_%s.png' % (l, n))
        except FileNotFoundError: print('missing', l, f)
    Image.open(I + 'v103_%s_full.png' % l).convert('RGB').crop((64, 138, 704, 538)).resize((1280, 800), Image.NEAREST).save(I + 'uni/%s_full.png' % l)
def cut(src, x, name):                                            # ribbon y 282-295 over medal y 298-319, 32 pixels wide (career.asm draw_smed)
    im = Image.open(G + src).convert('RGB'); out = Image.new('RGB', (32, 40), im.getpixel((300, 400)))
    out.paste(im.crop((x, 282, x + 32, 296)), (0, 0)); out.paste(im.crop((x, 298, x + 32, 320)), (0, 18)); out.resize((64, 80), Image.NEAREST).save(I + 'uni/sp_%s.png' % name)
cut('hu_0_08.png', 216, 'dutch'); cut('hu_1_11.png', 248, 'george'); cut('hu_3_10.png', 280, 'legion')
Image.open(I + 'v103_hu_full.png').convert('RGB').crop((212, 246, 316, 274)).resize((208, 56), Image.NEAREST).save(I + 'uni/sp_gold.png')
