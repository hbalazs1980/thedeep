# ivid.py lang : film of the program start (intro, opening screen, main menu), 25 pictures a second, with sound
import sys,subprocess,wave; sys.path.insert(0,'/tmp/nv'); from film import *; import emu
lang=sys.argv[1]; d='/tmp/dt/nl_iv_'+lang; e=emu.Emu(d,lang,1024); e.d=d
e.c('wait 700','type              load "file:thedeep.com"|')
for i in range(1500):
    e.w(1)
    if e.b('scr_n16')==19: break
e.c('clearaudio'); out='/tmp/dt/intro_%s.mp4'%lang
p=subprocess.Popen(['ffmpeg','-nostdin','-v','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s','768x600','-r','25','-i','/dev/fd/0','-c:v','libx264rgb','-qp','0','-preset','ultrafast','/tmp/dt/iv.mkv'],stdin=subprocess.PIPE)
N=25*20
for i in range(N):
    e.w(2); e.c('shot s.ppm') ; b=open(d+'/s.ppm','rb').read(); p.stdin.write(b[-768*600*3:])
p.stdin.close(); p.wait(); e.c('wav /tmp/dt/iv.wav'); e.peek(0x100,1); e.p.kill()
w=wave.open('/tmp/dt/iv.wav'); print('sound',w.getnframes()/w.getframerate(),'picture',N/25)
subprocess.run(['ffmpeg','-nostdin','-v','error','-y','-i','/tmp/dt/iv.mkv','-i','/tmp/dt/iv.wav','-vf','crop=640:480:64:90,scale=1280:960:flags=neighbor','-c:v','libx264','-crf','16','-pix_fmt','yuv420p','-c:a','aac','-b:a','160k','-shortest','-movflags','+faststart',out],check=True)
