import re; s=open('/tmp/dt/blink.py').read()
s=s.replace("if grp=='more':","""if grp=='lf':
    for h in(11,23):
        for k in('J','G'):
            base(h); ship(e,1,2,X+30,X-900,64,0,1,o31=3); e.w(W); e.key(k,W*3); quiet(e); meas('%s fire %d'%(k,h),100); e.key(k,W*3)
        base(h); ship(e,1,2,X+30,X-900,64,0,0); e.w(W*2); e.key('28',W); e.poke('ships+%d'%(34+31),3); e.w(W); meas('director %d'%h,100); e.key('28',W)
if grp=='more':""")
import sys; exec(s)
