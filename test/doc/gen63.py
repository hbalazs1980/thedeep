# 2026-12-21 BUILD 231 (Balázs: medals inside the jacket front, no button under them):
# re-shoot the uniform gallery docs/img/uni/<l>_NN.png (crop 64,138-704,538), <l>_final.png
# and v53_<l>_uniform.png via the main menu MY UNIFORM page (CAR + LOG written after boot,
# like gen62.py). usage: gen63.py hu|en
import sys; lang=sys.argv[1]; sys.argv=['x',lang,'Z']
exec(open('/tmp/sub/test/doc/gen62.py').read().split("if 'A' in parts")[0])
from PIL import Image
PROMO=[2,7,16,26,35]; MED=[3,9,5,13,20,29,35]
def state(n):
    r=sum(1 for p in PROMO if p<=n); m=0
    for i,a in enumerate(MED):
        if a<=n: m|=1<<i
    if n>=23: m|=0x80
    return r,m,round(n*103.14),n*2+n//2
def shoot(n,tag):
    r,m,t,s=state(n)
    e,d=start('G%s'%tag,n,r,m,t,s,[])
    e.key('UP',30); e.key('SPACE',400); e.shot('u'); e.p.kill()
    return Image.open(d+'/u.png').convert('RGB')
for n in [1,2,3,5,7,9,13,16,20,23,26,29,35]:
    shoot(n,n).crop((64,138,704,538)).save(I+'uni/%s_%02d.png'%(lang,n))
shoot(35,'f').crop((64,138,704,538)).save(I+'uni/%s_final.png'%lang)
shoot(16,'v').save(I+'v53_%s_uniform.png'%lang)
