# gen111t.py lang moon|ultra|boats|sch : manual pictures of BUILD 311 (raw, 768x600) -> /tmp/v111; crops: pics.py in tesztrobot
import sys,os; lang,part=sys.argv[1:3]; WHICH=part; sys.argv=['four.py','1024',lang,'x']
src=open('/tmp/dt/four.py').read().split("if part=='m':")[0].replace("game(ram,lang,9,'four'+part)","game(ram,lang,9,'sh%s')"%part); exec(src); part=WHICH
import shutil; os.makedirs('/tmp/v111',exist_ok=True)
def sv(n): e.shot('q'); shutil.copy(e.d+'/q.png','/tmp/v111/%s_%s.png'%(lang,n))
def ship(k,t,dx,dy,hd=64,fl=0):
    b=34*k; x,y=32000+dx,28000+dy; e.poke('ships+%d'%b,*[0]*34); e.poke('ships+%d'%(b+3),x&255,x>>8); e.poke('ships+%d'%(b+6),y&255,y>>8); e.poke('ships+%d'%(b+8),hd,hd); e.poke('ships+%d'%(b+32),1); e.poke('ships+%d'%(b+20),0,8); e.poke('ships+%d'%(b+17),fl); e.poke('ships+%d'%b,t)
if part=='moon':
    for nm,age in (('full',15),('new',0)):
        e.poke('moon0',age+1); e.poke('clk_day',0); still(); calm(); night(0,31); still()
        for k,(t,dx,dy) in enumerate(((1,-260,-4600),(2,120,-4700),(1,-120,-2300))):
            ship(k,t,dx,dy,192)
        e.poke('sub_head',0,3); e.w(150); print(nm,'vis',e.w16('cur_vis'),[e.b('ships+%d'%(34*k+19)) for k in range(3)]); sv('moon_'+nm); e.key('B',60); sv('moon4_'+nm); e.key('B',60)
    for i in range(16): e.poke('ships+%d'%(34*i),0)
    for nm,age,h,hd in (('sickle',6,21,152),('quarter',7,21,145),('gibbous',11,22,130),('waning',22,3,115)):
        e.poke('moon0',age+1); e.poke('clk_day',0); still(); calm(); night(h,31); still(); e.poke('sub_head',0,hd); e.w(100); print(nm,e.w16('cur_vis')); sv('sky_'+nm)
    e.poke('moon0',13); e.key('H',900); sv('hpage'); e.key('ESC',300)
if part=='ultra':
    calm(); still(12); pos(e,20000,40000); e.poke('conv_wait',0,0); e.w(700); e.poke('moon0',13); 
    for i in range(6):
        P('ul_c',e.b('conv_num')); P('ul_w',1); m=e.b('clk_min'); e.poke('clk_sec',58); still(12)
        for _ in range(60):
            e.w(15)
            if e.b('clk_min')!=m: break
        for _ in range(10):
            if e.b('ul_h'): break
            e.w(10)
        e.w(25)
        if e.b('ul_h'): break
    sv('ultra_msg'); e.key('TAB',400); sv('ultra_chart'); e.key('TAB',300); e.key('H',900); sv('ultra_h'); print(log(),e.b('ul_x'),e.b('ul_y'))
if part=='boats':
    night(12,0); still(); put(32|2,0,-300); e.w(150); still(); put(34,20,-260); e.w(60); sv('fish'); 
    put(33|2,20,-700,64); e.w(150); still(); put(33|2,100,-700,64); e.w(80); sv('radio0'); 
    still(); put(33|2,20,-600,64,0); e.key('B',60); still(); put(33|2,20,-600,64,0); e.w(60); sv('radio'); e.key('B',40); print(g()[17])
    e.poke('conv_wait',0,0); e.w(700); e.poke('conv_wait',0xF0,0x7F); still(); put(64,0,-120,64,0); e.poke('ships+%d'%(sl+28),90); e.w(120); still(); put(64,0,-120,64,0); e.poke('ships+%d'%(sl+28),90); e.w(90); sv('life')
    e.poke('ships+%d'%(sl+18),88)
    for _ in range(30):
        still(); e.w(40)
        if g()[17]&128: break
    e.w(150); put(64|128,0,-120,64,0); e.w(60); sv('life_ans'); print(log()); e.key('TAB',400); sv('life_chart'); e.key('TAB',300)
if part=='sch':
    night(12,0)
    for nm,fl in (('trapmsg',1),('stop',0)):
        still(); put(fl|2,0,-900,64,5); e.poke('ships+%d'%(sl+31),1); e.w(90); still(); put(fl|2|(4 if fl else 8),60,-900,64,5 if fl else 0); e.w(20); sv(nm)
print('done'); e.p.kill()
