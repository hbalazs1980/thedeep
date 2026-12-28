# sal.py zoom n ram: a real salvo of n, fired with SPACE from the periscope; pictures at 6 moments, two close together each
import sys; sys.path.insert(0,'/tmp/nv'); from film import *
from PIL import Image
z,n,r=map(int,sys.argv[1:4]); e=game(r,'hu',9,'sal%d%d'%(z,n)); noconv(e); calm(e); hour(e,11); clr(e); S=[]
boat(e,32000,48000,0,12,2,2); e.poke('peri_up',1); e.poke('zoom',z); ship(e,0,1,32000,46500,64,2); e.w(60); quiet(e)
for _ in range(n-1): e.key('4',20)
e.key('SPACE',60)
for k in range(5):
    e.w(150)
    for j in range(3): e.w(14); e.shot('s'); S.append(Image.open(e.d+'/s.png').convert('RGB').crop((64,20,704,330)))
o=Image.new('RGB',(3*640,5*310))
for i,x in enumerate(S): o.paste(x,(i%3*640,i//3*310))
o.save('/tmp/r/sal%d%d.png'%(z,n)); e.p.kill()
