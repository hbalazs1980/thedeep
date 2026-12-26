# mont.py out seg:step ... : small contact sheets below each other
import sys,subprocess; from PIL import Image,ImageDraw
A=[]
for a in sys.argv[2:]:
    n,st=a.split(':'); b=subprocess.run(['ffmpeg','-nostdin','-v','error','-i','/tmp/nv/seg/%s.mkv'%n,'-vf',"select=not(mod(n\\,%s)),crop=640:580:64:20,scale=320:290"%st,'-vsync','0','-f','rawvideo','-pix_fmt','rgb24','-'],capture_output=True).stdout
    k=320*290*3
    for i in range(len(b)//k): im=Image.frombytes('RGB',(320,290),b[i*k:(i+1)*k]); ImageDraw.Draw(im).text((4,275),'%s %d'%(n,i*int(st)),fill=(255,0,255)); A.append(im)
W=6; o=Image.new('RGB',(W*324,(len(A)+W-1)//W*294))
for i,x in enumerate(A): o.paste(x,(i%W*324,i//W*294))
o.save(sys.argv[1]); print(len(A))
