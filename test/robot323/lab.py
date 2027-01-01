import sys; from spl import *
op=int(sys.argv[1]); dn={0:(),1:(),2:(0,),3:(),4:(1,0,2,3,5),5:(3,)}[op]; A=[]
e=sp(op,1024,sys.argv[2],dn,name='lb',pics=A); A=A[-3:]
shot(e,A); e.key('1',60); shot(e,A); print(op,e.b('rl_n'),bytes(e.peek('rl_buf',240)))
e.key('H',300); shot(e,A); e.key('H',200)
from PIL import Image
im=[a if isinstance(a,Image.Image) else Image.open(a) for a in A]; w,h=im[0].size
S=Image.new('RGB',(3*w,2*h))
for i,x in enumerate(im[:6]): S.paste(x,(i%3*w,i//3*h))
S.save('/tmp/r/lab%d%s.png'%(op,sys.argv[2])); print(S.size)
