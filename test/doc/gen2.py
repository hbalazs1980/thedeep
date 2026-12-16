import sys; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
SP,ESC,DN,UP,TAB='46','1F','39','3B','17'
B,V,P,Q,A,W,L='02','04','4C','11','0E','16','34'
CALM=(1,1,0,2,0,3,3,0)
for l in ('hu','en'):
    s=S(l).boot().free(CALM)
    s.p('pokes clk_hour 10','w16 sub_x 20000','w16 sub_y 40000','pokes sub_head+1 0').w(200)
    s.shot('bridge').k(B,100).shot('bino').k(B,60)
    s.k(V,150).shot('ext').k(V,60)
    for i in range(3): s.k(Q,30)
    s.w(500).k(V,150).shot('extfull').k(V,60)
    s.k(A,30).p('pokes sub_depth+1 30').w(300).k(V,150).shot('extdive').k(V,60)
    s.p('pokes sub_depth+1 12').w(200).k(P,150).shot('peri').k(P,60)
    s.p('pokes sub_depth+1 0').w(200)
    # sky: afternoon sun, dusk, night moon
    s.p('pokes clk_hour 15','pokes clk_min 29','pokes clk_sec 50','pokes sub_head+1 160').w(500).shot('sky_day').k(B,100).shot('sky_daybino').k(B,60)
    s.p('pokes clk_hour 18','pokes clk_min 29','pokes clk_sec 50','pokes sub_head+1 188').w(500).shot('sky_dusk')
    s.p('pokes clk_hour 23','pokes clk_min 29','pokes clk_sec 50','pokes sub_head+1 128').w(500).shot('sky_night')
    s.save('dg5_'+l)
    for nm,wx in (('fog',2),('ovc',3),('rain',4),('gale',5)):
        s=S(l).boot().free((wx,1,0,2,0,3,3,0))
        s.p('w16 sub_x 20000','w16 sub_y 40000').w(300).shot(nm+'_b')
        s.p('pokes sub_depth+1 11').w(200).k(P,150).shot(nm+'_p').w(100).shot(nm+'_p2')
        s.save('dw%s_%s'%(nm,l))
