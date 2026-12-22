# 2026-12-22 radio log on the H page (Balázs): career mission 3, the convoy is
# reported every 30 game minutes until found; H page page 1 and 2 (DOWN).
# usage: gen67.py hu|en -> docs/img/v67_<lang>_rl1.png, rl2.png
import sys,shutil; sys.path.insert(0,'/tmp/sub/test/doc'); A=sys.argv[:]; sys.argv=[A[0],A[1],'none']
import gen62 as g
I=g.I; lang=g.lang
e,d=g.start('L',2,1,1,0x0190,9,[])
for _ in range(4): e.key('UP',30)
e.key('SPACE',1500)
for i in range(8): e.key('SPACE',700)
e.key('SPACE',2400)
e.poke('conv_wait',10,0)
for i in range(600):
    e.poke('time_scale',4); e.poke('sub_depth',0,30); e.w(20)
    if e.b('rl_n')>=6: break
e.poke('time_scale',0); e.w(60)
for k in range(4):
    e.key('H',700)
    if g.bluepage(e,d): break
    e.key('ESC',200); e.key('SPACE',100)
def save(n): e.shot(n); shutil.copy('%s/%s.png'%(d,n), I+'v67_%s_%s.png'%(lang,n))
save('rl1'); e.key('DOWN',100); save('rl2'); e.p.kill()
