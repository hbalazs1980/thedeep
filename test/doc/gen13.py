# lesson 7 (hide from aircraft) shots after the KIKÉPZÉS split: boot via lib, rest = test/les7(_en).src from s0
import sys; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
for l,src in (('hu','les7'),('en','les7_en')):
    L=open('/tmp/sub/test/%s.src'%src).read().split('\n')
    i=L.index('shot s0.ppm')
    s=S(l).boot().train(6); s.k(46,300); s.p(*[x for x in L[i:] if x])
    s.save('dg20_'+l)
