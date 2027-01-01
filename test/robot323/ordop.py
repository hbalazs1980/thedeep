# ordop.py lang : picture of the orders page of a special operation in the harbour (INSIDE THE HARBOUR) for the manual, figure 4/q
import sys; from spl import *
lang=sys.argv[1]; e=sp(5,1024,lang,(3,),name='oo',go=False); e.key('SPACE',e.W+900); e.key('SPACE',e.W+900)
from PIL import Image
e.shot('q'); im=Image.open(e.d+'/q.png').convert('RGB'); im.save('/tmp/sub/docs/img/v358_%s_ordop.png'%lang); print(im.size); e.p.kill()
