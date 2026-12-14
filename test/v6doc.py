import sys
lang=sys.argv[1]; P='v6_'+lang+'_'
k=lambda c,w=14:"down %s\nwait 14\nup %s\nwait %d\n"%(c,c,w)
s="wait 700\ntype              load \"file:thedeep.com\"|\nwait 400\n"
if lang=='en':
    s+='wait 200\n'+k('39',40)*4+k('46',80)+'shot v6_en_lang.ppm\n'+k('3B',40)*4
s+="wait 30\n"
s+=k('46',30)
s+=k('39')*3+k('46',30)
s+=k('46')+"wait 300\n"
s+="pokes mis_no 29\npokes mis_rec 5 50 15 5 4 3 20 30 16 238 0 60 2 9 8 0\nwait 700\nshot %sofficer.ppm\n"%P
s+=k('46',80)+"shot %sorders.ppm\n"%P
s+=k('46',300)+"pokes clk_hour 9\nwait 100\n"
s+=k('1D',30)+"shot %sradio.ppm\n"%P
s+=k('1D',30)+"shot %sradio2.ppm\n"%P
s+=k('17',150)+"shot %smap.ppm\n"%P
open('/tmp/sub/test/%s.src'%('v6doc_'+lang),'w').write(s)
