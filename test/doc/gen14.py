import sys; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
s=S('hu').boot().train(5); s.k(46,300); s.w(900)
for a in (16,19,22,25):
    v=int((a-45)/360*65536)&0xFFFF
    s.p('w16 peri_rel %d'%v).w(30).p('peeks ships+%d 2'%0).k('08' if False else '0A',3,4).w(1).shot('g%d'%a).w(3).shot('h%d'%a).w(200).p('peeks gun_ammo 1')
s.w(100).shot('end')
s.save('dg21_hu')
