import sys
lang=sys.argv[1]; P=lang+'_'
k=lambda c,w=14:"down %s\nwait 14\nup %s\nwait %d\n"%(c,c,w)
s="wait 700\ntype              load \"file:thedeep.com\"|\nwait 400\n"
if lang=='en':
    s+=k('39')*4+k('46',30)+k('3B')*4
s+="wait 30\nshot %smenu.ppm\n"%P
s+=k('46',30)+"shot %smode.ppm\n"%P
s+=k('39')*3+k('46',30)+"shot %scar.ppm\n"%P
s+=k('46')+"wait 300\nshot %sbrief1.ppm\nwait 700\nshot %sofficer.ppm\n"%(P,P)
s+=k('46',80)+"shot %sorders.ppm\n"%P
s+=k('46',200)+"pokes clk_hour 11\nw16 conv_wait 1\nwait 500\nshot %sbridge.ppm\n"%P
s+=k('02',60)+"shot %sbino.ppm\n"%P+k('02',30)
s+=k('04',80)+"shot %sext.ppm\n"%P+k('04',30)
s+=k('17',80)+"shot %smap.ppm\n"%P+k('17',30)
s+="pokes sub_depth+1 12\nwait 60\n"+k('4C',100)+"shot %speri.ppm\n"%P
s+="pokes sub_depth+1 40\nwait 100\nshot %shydro.ppm\n"%P
s+="pokes sub_depth+1 0\npokes alarm_t 150\nwait 9\nshot %salarm.ppm\n"%P
s+="pokes mis_state 1\npokes docked 1\npokes score_n 2\nw16 score_t 95\npokes clk_min 33\nwait 300\nshot %sdebrief.ppm\n"%P
s+=k('46',200)+"shot %suniform.ppm\n"%P
s+=k("46",300)+k("46",900)+k("46",200)+k("46",200)+"pokes damage 100\nwait 400\nshot %slost.ppm\n"%P
open('docs_%s.src'%lang,'w').write(s)
