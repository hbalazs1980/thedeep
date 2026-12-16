# Lewis-gun sight, tracers, burning / falling / sinking plane (2026-12-17): dg24_hu / dg24_en
# Two passes: the plane's bearing depends on the run; pass 1 (PERI None) peeks pa_st..pa_dist,
# then put rel = pa_brg*256 - 0x2000 (heading 45 deg) into PERI and run again.
import sys; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
PERI={'hu':0x3500,'en':0x8500}
DLY={'hu':560,'en':715}
for l in ('hu','en'):
    s=S(l).boot().train(5); s.k(46,300); s.w(2100)
    s.p('pokes tut_air 3').w(200)
    s.p('peeks pa_st 6').w(300).p('peeks pa_st 6').w(300).p('peeks pa_st 6').w(300).p('peeks pa_st 6').k('30',3,8).p('w16 peri_rel %d'%PERI[l]).w(DLY[l]).p('pokes mg_ay 27').w(30).shot('sight')
    for i in range(7):
        s.p('down 46','wait 2','up 46').w(4).shot('fire%d'%i).p('peeks pa_st 6').w(30).shot('a%d'%i).w(30).shot('b%d'%i).w(30)
    for i in range(12):
        s.w(40).shot('s%d'%i)
    s.k('0B',10,8).w(300).shot('dpg').k('0B',300,8)
    s.save('dg24_'+l)
