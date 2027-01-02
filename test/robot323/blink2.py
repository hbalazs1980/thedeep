# blink2.py ram part : the same measure (blink.py) in special operations, lessons, with planes, charges, flak
import sys; sys.argv=[sys.argv[0],sys.argv[1],'hu','none_'+sys.argv[2]]; src=open('/tmp/dt/blink.py').read().split("if grp=='surf':")
part=sys.argv[3][5:]
a=src[0]
if part in('raid','char'): a=a.replace("e=game(ram,lang,mn,'bl'+grp)","from spl import sp; e=sp(dict(raid=5,char=3)[part],ram,lang,(3,) if part=='raid' else (),name='b2')")
if part=='port': a=a.replace("e=game(ram,lang,mn,'bl'+grp)","e=game(ram,lang,31,'bl'+grp)")
if part not in('raid','char'): exec(a)
else: exec(a.replace("noconv(e); calm(e); clr(e); \nfor","for"))
if part=='raid':
    for h in(11,23):
        hour(e,h)
        for x,y in((9900,9100),(9900,12500)):
            boat(e,x,y,0,11,0,1); e.poke('peri_up',1); e.w(W*2); quiet(e); meas('raid %d %d'%(h,y)); e.key('N',W); quiet(e); meas('raid x4 %d %d'%(h,y)); e.key('N',W)
if part=='char':
    for h in(11,23):
        hour(e,h); boat(e,9900,12200,0,4,0,1); e.w(W*2); quiet(e); meas('char %d'%h); e.key('B',W); quiet(e); meas('char bino %d'%h); e.key('B',W); e.key('ENTER',W); meas('divers %d'%h); e.key('TAB',W*2); meas('char chart %d'%h); e.key('TAB',W*2)
if part=='air':
    for h in(11,18):
        base(h); e.poke('air_st',0)
        def plane(b,d,t=2): 
            a=e.SYM; P3(e,'pa_st',t); P3(e,'pa_dist',d&255,d>>8); 
        plane(0,1500); e.w(W); print('air',e.b('air_st'),e.w16('air_dist'),e.w16('pl_b16')); e.poke('peri_rel',0,e.w16('pl_b16')>>8); e.w(20); meas('plane %d'%h,100)
        e.key('TAB',W); meas('plane chart %d'%h,100); e.key('TAB',W)
        base(h,20); ship(e,0,3,X,X-60,0,10); e.key('V',W)
        for k in range(4): e.poke('dcs+%d'%(8*k),1,X+20*k&255,X+20*k>>8,X-30&255,X-30>>8,0,10+k*3,0)
        meas('ext charges %d'%h,100); e.key('V',W)
if part=='port':                # gale, turning by the harbour, lighthouse
    for h in(9,22):
        for sea,fog in((0,1),(3,3)):
            base(h,4,176,5576,60403,0,sea,fog); e.w(W*2); quiet(e); meas('port %d sea %d fog %d'%(h,sea,fog))
        base(h,4,160,9900,57300); ship(e,15,8,9900+300,57300+900,64); e.w(W*2); quiet(e); meas('light %d'%h,250); e.key('B',W); quiet(e); meas('light bino %d'%h)
        e.key('B',W)
exec("for k in range(0,len(S),8):"+open('/tmp/dt/blink.py').read().split("for k in range(0,len(S),8):")[1])
