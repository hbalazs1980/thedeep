# ar_pk test (2026-12-17): free patrol 10:00 clear, friends = subs + Force K, scouts + bombers 8/hour, X32;
# peeks pa_st/pa_tgt and the ship table; a plane should sometimes pick a friend (pa_tgt = slot+1)
import sys; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
for l in ('hu',):
    s=S(l).boot()

    s.free((0,1,0,0,5,2,2,0)).shot('start')
    for i in range(60):
        s.p('pokes time_scale 4','peeks pa_st 2','peeks pa_tgt 1','peeks pa_dist 2','peeks clk_min 1').w(300)
        if i%6==5: s.shot('t%d'%i)
    s.p('peeks ships 544').shot('end')
    s.save('dg28_'+l)
