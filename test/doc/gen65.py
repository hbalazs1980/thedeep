# 2026-12-22 reconnaissance rule (Balázs): no attack before the report.
# Career mission 3 (CAR mis_no 2): orders page (row 11), first shadowing minute
# message, H page before / after the report, fail page after an early attack.
# usage: gen65.py hu|en -> /tmp/c62_<lang>_R/*.png, copied to docs/img/v65_*
import sys,shutil; sys.path.insert(0,'/tmp/sub/test/doc'); sys.argv=[sys.argv[0],sys.argv[1],'none']
import gen62 as g
lang=g.lang; I=g.I
def save(e,d,n): e.shot(n); shutil.copy('%s/%s.png'%(d,n), I+'v65_%s_%s.png'%(lang,n))
e,d=g.start('R',2,0,0,0x0100,3,[])
for _ in range(4): e.key('UP',30)            # KARRIER FOLYTATÁSA
e.key('SPACE',1500)
for i in range(8):
    if g.bluepage(e,d): break
    e.key('SPACE',700)
save(e,d,'orders')
e.key('SPACE',2400)
e.poke('mis_rcn',1)
m=e.b('clk_min')
for i in range(400):
    e.w(10)
    if e.b('clk_min')!=m: break
e.w(30); save(e,d,'msg1')
def hp(n):
    for i in range(4):
        e.key('H',700)
        if g.bluepage(e,d): break
        e.key('ESC',200); e.key('SPACE',100)
    save(e,d,n); e.key('ESC',300); e.key('SPACE',100)
hp('h1'); e.poke('mis_state',1); hp('h2')
e.poke('mis_state',0); e.poke('conv_alert',1)
m=e.b('clk_min')
for i in range(400):
    e.w(10)
    if e.b('clk_min')!=m: break
e.w(30); save(e,d,'msgf'); print('mis_result',e.b('mis_result'))
e.w(3000)               # the fail page (bluepage() is fooled by an overcast sky)
e.w(400); save(e,d,'fail'); e.p.kill()
