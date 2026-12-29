# intro.py lang ram step n [skip] : the start of the program (intro, opening screen, menu), a picture every step frames
import sys; sys.path.insert(0,'/tmp/nv'); from film import *; import emu
from PIL import Image
lang,ram,step,n=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),int(sys.argv[4]); skip=int(sys.argv[5]) if len(sys.argv)>5 else 0
d='/tmp/dt/nl_in_%s_%d'%(lang,ram); e=emu.Emu(d,lang,ram); e.d=d; e.SYM=emu.SYM
if lang=='en':
    k=d+'/THEDEEP.KEY'
e.c('wait 700','type              load "file:thedeep.com"|'); A=[]; t=0; st=[]
for i in range(n):
    if skip and t>=skip: e.c('down '+K['SPACE'],'wait 5','up '+K['SPACE']); skip=0
    e.w(step); t+=step; e.c('shot s.ppm'); b=open(d+'/s.ppm','rb').read(); im=Image.frombytes('RGB',(768,600),b[-768*600*3:]).crop((64,30,704,550)).resize((320,260)); A.append(im); st.append((t,e.b('scr_n16'),e.b('mus_act'),e.b('title_mode')))
print(st)
W=8; o=Image.new('RGB',(W*324,(n+W-1)//W*264))
for i,x in enumerate(A): o.paste(x,(i%W*324,i//W*264))
o.save('/tmp/dt/intro_%s_%d.png'%(lang,ram)); e.c('wav /tmp/dt/intro_%s_%d.wav'%(lang,ram)); e.p.kill()
