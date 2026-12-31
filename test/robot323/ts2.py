import sys; from nlib2 import *
from PIL import Image
ram=int(sys.argv[1]); idle=int(sys.argv[2]); e=game(ram,'hu',15,'ts%d_%d'%(ram,idle),stop='menu'); L=[]
def P():
    o=[]
    for i in range(8):
        b=e.peek(e.SYM['ships']+34*i,8); o.append((b[0],b[3]+256*b[4]-32000,b[6]+256*b[7]-32000))
    return o
print(P(),"view",hex(e.w16("view_brg")) if hasattr(e,"w16") else e.peek(e.SYM["view_brg"],2),"mode",e.b("game_mode"),"cn",e.b("conv_num")); e.w(idle)
for i in range(24):
    e.shot('q'); L.append(Image.open(e.d+'/q.png').convert('RGB').crop((60,85,710,205))); e.w(150)
print(P())
o=Image.new('RGB',(1300,1500))
for i,m in enumerate(L): o.paste(m,(i%2*650,i//2*124))
o.save('ts_%d_%d.png'%(ram,idle)); e.p.kill()
