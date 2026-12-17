import sys; sys.path.insert(0,'/tmp/vv')
from vlib import R
pre = len(sys.argv)>1
L=open('/tmp/sub/test/vid3m.src').read().split('\n')
s=R()
i1=L.index('shot g0.ppm')
s.o+=L[:i1]
s.w(400).k('33',60).w(2000)
i0=L.index('wait 2400')+1; i2=L.index('clearaudio')
PL=[]
for x in L[i0:i2]:
    if x.startswith('w16 sub_x'): x='w16 sub_x 3000'
    if x.startswith('w16 sub_y'): x='w16 sub_y 38600'
    if x.startswith('w16 sub_head'): x='w16 sub_head 0'
    if x.startswith('pokes sub_depth+1'): x='pokes sub_depth+1 4'
    if x.startswith('pokes peri_up'): x='pokes peri_up 0'
    PL.append(x)
s.o+=PL
s.w(60)
SH=0xC1*0x4000+0x1529
if pre:
    s.k('0A',60,8).p('w16 peri_rel 32222')
    for i in range(10):
        s.w(60).shot('g%02d'%i).p('dump %X 544 sh%02d.bin'%(SH,i))
    s.save('vidCpre')
if not pre:
    s.rs('C0').mark('Híd a konvoj felé').p('w16 peri_rel 32222').r(100).mark('B: binokulár: a tanker és a kísérők').rk('02',250).rk('02',60)
    s.mark('Y: radar, SPACE: adás – a konvoj visszhangjai').rk('12',80).rk(46,300).rk('12',120)
    s.mark('L: mélységmérő: a tengerfenék szalagja').rk('34',250).rk('1F',200).re()
    s.o+=PL; s.w(60)
    s.rs('C1').r(60).p('w16 peri_rel 32222').r(60).rk('0A',60,8).p('w16 peri_rel 32222').r(40)
    s.rk(39,30).rk(39,40)
    for i in range(5): s.rk(46,130,6)
    s.r(400).p('peeks score_t 4').mark('D: sérülésjelentés a találatok után').rk('0B',250).rk('0B',150).re()
    s.save('vidC'); s.savecaps('/tmp/vv/capsC.json')
