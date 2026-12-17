import sys; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
s=S('hu').boot().train(7); s.w(600); s.k(46,600); s.k(46,600); s.w(1500)
s.p('pokes radio_q 8','w16 radio_ix 0x569F'); s.w(60); s.shot('a0')
s.k('18',2)
for i in range(4): s.shot('a%d'%(i+1)); s.w(15)
s.k('18',2)
for i in range(4): s.shot('b%d'%(i+1)); s.w(15)
s.save('t8e')
