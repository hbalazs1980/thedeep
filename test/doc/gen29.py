# hydrophone own-noise grass slow (telegraph 1) / fast (4) (2026-12-17): hyt_hu / hyt_en, picks t1 / t4
import sys; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
for L in ('hu','en'):
  s=S(L).boot().train(5); s.k(46,300); s.w(600)
  s.p('pokes sub_depth+1 30').w(50).k('00',3,40)
  for t in (1,4):
      s.p('pokes telegraph %d'%t).w(900).p('peeks sub_spd 2').shot('t%d'%t).w(5).shot('t%db'%t)
  s.save('hyt_'+L)
