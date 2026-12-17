# Lewis gun fires while SPACE is held (2026-12-17): dg25_hu / dg25_en; peeks mg_rnd before/after each hold
import sys; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
PERI={'hu':0x6480,'en':0x6480}
TRK=[0x80,0x180,0x300,0x400,0x500,0x600,0x700]
DLY={'hu':605,'en':595}
for l in ('hu','en'):
    s=S(l).boot().train(5); s.k(46,300); s.w(2100)
    s.p('w16 rnd_state 12345','pokes tut_air 3').w(200)
    s.p('peeks pa_st 6').w(300).p('peeks pa_st 6').w(300).p('peeks pa_st 6').w(300).p('peeks pa_st 6').k('30',3,8).p('w16 peri_rel %d'%PERI[l]).w(DLY[l]).p('pokes mg_ay 37').w(30).shot('sight')
    for i in range(7):
        s.p('w16 peri_rel %d'%(PERI[l]+TRK[i]),'peeks mg_rnd 2','down 46').w(40).shot('h%d'%i).w(40).shot('i%d'%i).w(70)
        s.p('up 46','peeks mg_rnd 2','peeks pa_st 6','peeks air_k 1').w(30).shot('a%d'%i).w(30)
    s.save('dg25_'+l)
