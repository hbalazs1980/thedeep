import sys
lang=sys.argv[1]; c=int(sys.argv[2])
promo=[2,7,14,22,30]; med=[3,9,5,12,17,25,30]
rank=sum(1 for p in promo if p<c)
m=0
for i,a in enumerate(med):
    if a<c: m|=1<<i
if c-1>=20: m|=0x80
k=lambda cd,w=14:"down %s\nwait 14\nup %s\nwait %d\n"%(cd,cd,w)
s="wait 700\ntype              load \"file:thedeep.com\"|\nwait 400\n"
if lang=='en':
    s+='wait 200\n'+k('39',40)*4+k('46',80)+'shot lang.ppm\n'+k('3B',40)*4
s+="wait 30\n"+k('46',30)+k('39')*3+k('46',30)+k('46')+"wait 1000\n"+k('46',80)+k('46',300)
s+="pokes mis_no %d\npokes car_rank %d\npokes car_medals %d\nw16 car_tons %d\n"%(c-1,rank,m,c*120)
s+="pokes game_mode 3\npokes mis_rec 0 4 1 1 0 0 8 10 47 203 32 20 0 7 8 0\nw16 mis_elapsed 0\npokes mis_result 1\npokes score_n 2\nw16 score_t 10\nwait 300\nshot dbg.ppm\n"
s+=k('46',250)+"shot u_%s_%02d.ppm\n"%(lang,c)
open('/tmp/sub/test/uni_%s_%02d.src'%(lang,c),'w').write(s)
