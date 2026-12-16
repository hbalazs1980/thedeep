# Lewis-gun sight, tracers, burning / falling / sinking plane (2026-12-17): dg24_hu / dg24_en
# rnd_state is seeded with the plane (tut_air 3 = SM.79), so the run is repeatable; PERI = pa_brg*256 - 0x2000
# (heading 45 deg), TRK follows it across; picks: msight fire0, mfire a1, mfall a2, msink b2.
import sys; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
PERI={'hu':0x6480,'en':0x6480}
TRK=[0x80,0x180,0x300,0x400,0x500,0x600,0x700]   # follow the plane as it crosses
DLY={'hu':605,'en':595}
for l in ('hu','en'):
    s=S(l).boot().train(5); s.k(46,300); s.w(2100)
    s.p('w16 rnd_state 12345','pokes tut_air 3').w(200)
    s.p('peeks pa_st 6').w(300).p('peeks pa_st 6').w(300).p('peeks pa_st 6').w(300).p('peeks pa_st 6').k('30',3,8).p('w16 peri_rel %d'%PERI[l]).w(DLY[l]).p('pokes mg_ay 37').w(30).shot('sight')
    for i in range(7):
        s.p('w16 peri_rel %d'%(PERI[l]+TRK[i])).w(6)
        s.p('down 46','wait 2','up 46').w(4).shot('fire%d'%i).p('peeks pa_st 6').w(30).shot('a%d'%i).w(30).shot('b%d'%i).w(30)
    for i in range(12):
        s.w(40).shot('s%d'%i)
    s.k('0B',10,8).w(300).shot('dpg').k('0B',300,8)
    s.save('dg24_'+l)
