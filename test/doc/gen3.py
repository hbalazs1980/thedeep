# splice: old test tails onto a fresh free-patrol start (2026-12-16 screenshot refresh)
import sys; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
CALM=(1,1,0,2,0,3,3,0)
def tail(src,marker):
    L=open('/tmp/sub/test/%s.src'%src).read().split('\n')
    return L[L.index(marker)+1:]
for l in ('hu','en'):
    # decoy (doc37oil)
    s=S(l).boot().free(CALM); s.p(*tail('doc37oil_'+l,'shot fp4.ppm')); s.save('dg6_'+l)
    # cabin chart / radar figures (genfig)
    s=S(l).boot().free(CALM)
    s.p('pokes clk_hour 10','w16 sub_x 20000','w16 sub_y 40000','pokes sub_head+1 0',
        'pokes ships+0 1 0 0 76 79 0 136 144 64 0 0 0 0 0 0 0 0',
        'pokes ships+17 0 0 0 0 0 0 0 0 0 0 0 0 0 50 0 5 0',
        'pokes ships+34 2 0 0 44 76 0 208 132 64 0 0 0 0 0 0 0 0',
        'pokes ships+51 0 0 0 0 0 0 0 0 0 0 0 0 0 50 0 5 0').w(60)
    s.k(33,60).k('00',120).shot('c_cab').k('00',60).k(12,100).shot('c_radoff').k(46,160).shot('c_radon')
    s.k(12,100).shot('c_tx').k(10,60).k(33,60).shot('c_off')
    s.p('peeks sub_x 4','peeks ships 40'); s.save('dg7_'+l)
for l in ('hu','en'):
    s=S(l).boot().train(4); s.k(46,300); s.noTour(); s.p(*tail('cst_hu','wait 230')); s.save('dg8_'+l)
for l in ('hu','en'):
    s=S(l).boot().train(3); s.k(46,300); s.noTour(); s.p(*tail('fire','wait 230')); s.save('dg9_'+l)
def tail2(src,marker):
    L=open('/tmp/sub/test/%s.src'%src).read().split('\n')
    return L[L.index(marker):]
for l in ('hu','en'):
    s=S(l).boot().train(3); s.k(46,300); s.noTour(); s.p(*tail2('les3m','shot a1.ppm')); s.save('dg10_'+l)
