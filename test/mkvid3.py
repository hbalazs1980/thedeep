import sys
sx,sy,hb=map(int,open(sys.argv[2] if len(sys.argv)>2 else '/tmp/vidpos').read().split())
w_at=int(sys.argv[1]) if len(sys.argv)>1 else 800
o=open('/tmp/sub/test/vid1.src').read().split('\n')
i=o.index('wait 2400'); o=o[:i+1]
o+=[l.strip() for l in open('/tmp/vidextra').read().split('\n') if l.strip()] if __import__('os').path.exists('/tmp/vidextra') else []
o+=[f'w16 sub_x {sx}',f'w16 sub_y {sy}',f'w16 sub_head {hb*256}','w16 sub_spd 0','pokes telegraph 1','pokes sub_depth+1 11','pokes ballast 128','w16 sub_vz 0','pokes peri_up 1','pokes engine 0','w16 peri_rel 0','clearaudio']
n=0
def shots(frames):
    global n
    for _ in range(frames//2): o.extend(['wait 2',f'shot v{n:04d}.ppm']); n+=1
shots(240)
o.append('down 46'); shots(6); o.append('up 46'); shots(114)
o.append('down 46'); shots(6); o.append('up 46'); shots(w_at)
o.append('down 16'); shots(120); o.append('up 16'); shots(2500-w_at-240-126-126-120)
o.append('wav v.wav')
open('/tmp/sub/test/vid3.src','w').write('\n'.join(o)+'\n'); print(n)
