# Video pieces recorded before the hydrophone change (2026-12-17): replace the old rising bubble dots with the
# own-noise grass the game now draws. Frames: game 768x600 scaled x2 (+100 px caption band), x264.
# usage: patchhy_video.py in.mp4 out.mp4
import sys, subprocess, random, numpy as np
src,dst=sys.argv[1],sys.argv[2]
W,H=1536,1300
p=subprocess.Popen(['ffmpeg','-v','error','-i',src,'-f','rawvideo','-pix_fmt','rgb24','-'],stdout=subprocess.PIPE)
q=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s','%dx%d'%(W,H),'-r','25','-i','-','-i',src,'-map','0:v','-map','1:a',
    '-c:v','libx264','-pix_fmt','yuv420p','-c:a','copy',dst],stdin=subprocess.PIPE)
Y0,Y1,X0,X1=224,630,128,1408          # game rows 112..315: the bubbles started below the baseline
r=random.Random(7); n=0; hy=0
while True:
    b=p.stdout.read(W*H*3)
    if len(b)<W*H*3: break
    f=np.frombuffer(b,np.uint8).reshape(H,W,3).copy()
    c=f[300,768].astype(int)
    if c[0]<25 and 55<c[1]<95 and c[2]<25 and abs(int(f[300,240,1])-73)<20:   # hydrophone view
        hy+=1
        reg=f[Y0:Y1,X0:X1].astype(int)
        bright=(reg[:,:,1]>150)&(reg[:,:,0]>120)   # the pale bubble/bar colour, not the green ticks
        ys,xs=np.nonzero(bright)
        done=np.zeros_like(bright)
        for y,x in zip(ys,xs):
            if done[y,x]: continue
            # component by flood fill
            st=[(y,x)]; comp=[]; done[y,x]=True
            while st:
                a,bb=st.pop(); comp.append((a,bb))
                for c2,d2 in ((a+1,bb),(a-1,bb),(a,bb+1),(a,bb-1)):
                    if 0<=c2<bright.shape[0] and 0<=d2<bright.shape[1] and bright[c2,d2] and not done[c2,d2]:
                        done[c2,d2]=True; st.append((c2,d2))
            cy=[t[0] for t in comp]; cx=[t[1] for t in comp]
            if max(cx)-min(cx)<=8 and max(cy)-min(cy)<=5:       # a dot (bars are taller/wider)
                y0,y1=max(min(cy)-3,0),min(max(cy)+4,bright.shape[0]); x0,x1=max(min(cx)-3,0),min(max(cx)+4,bright.shape[1])
                left=f[Y0+y0:Y0+y1, X0+max(x0-6,0)]          # background just left of it
                f[Y0+y0:Y0+y1, X0+x0:X0+x1]=left[:,None,:]
        # grass: 8 thin spikes on the baseline, 1..5 game rows (the boat is slow here)
        for i in range(8):
            x=260+4*r.randrange(0,255); h=r.choice((1,1,1,2,2,3,4,5))
            f[548-4*h:548, x:x+4]=(219,255,170)
    q.stdin.write(f.tobytes()); n+=1
q.stdin.close(); q.wait(); print(src,n,'frames',hy,'hydrophone')
