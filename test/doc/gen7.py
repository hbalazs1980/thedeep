# radar figures 19/b, 19/c (lesson 2 radar step)
import sys; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
def br(d): v=int(d*65536/360)&0xFFFF; return 'pokes peri_rel %d %d'%(v&255,v>>8)
def ship(slot,typ,x,y,hd=64):
    b=[typ,0,0,x&255,x>>8,0,y&255,y>>8,hd,64]+[0]*7+[0]*13+[50,0,5,0]
    return 'pokes ships+%d %s'%(slot*34,' '.join(map(str,b)))
for l in ('hu','en'):
    s=S(l).boot().train(1); s.k('1F',100); s.noTour(); s.k('1F',100)
    s.p('peeks sub_x 4','peeks sub_head 2','pokes clk_hour 11','pokes tut_step 16').w(100).p('pokes tut_step 16').w(60)
    s.k(12,100).k(46,160).p(br(219)).w(200).shot('rs').p('peeks tut_step 1')
    X,Y=int(sys.argv[1]) if len(sys.argv)>1 else 16000, int(sys.argv[2]) if len(sys.argv)>2 else 16000
    s.p(ship(0,1,X+150,Y-3000),ship(1,2,X,Y-6000),ship(2,3,X-100,Y-8000),br(315)).w(120).shot('rb_n')
    s.p(br(222)).w(120).shot('rb_w')
    s.save('dg12_'+l)
