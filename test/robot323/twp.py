# twp.py ram lang : fired with SPACE from the periscope, then the wake after the K page and after the TAB chart; docking in harbour, with and without the chart open
import sys; sys.path.insert(0,'/tmp/nv'); from film import *
from PIL import Image
r=int(sys.argv[1]); lang=sys.argv[2]; W=600 if r==128 else 200; S=[]
e=game(r,lang,9,'twp%d%s'%(r,lang)); noconv(e); calm(e); hour(e,11); clr(e)
def sh(n): e.shot('s'); S.append(Image.open(e.d+'/s.png').convert('RGB').crop((64,20,704,560)).resize((320,270))); print(n,flush=True)
def loops(): a=e.b('loop_cnt'); e.w(60); return a!=e.b('loop_cnt')
boat(e,32000,48000,0,12,2,2); e.poke('peri_up',1); e.poke('zoom',0); ship(e,0,1,32000,46800,64,0); e.poke('time_scale',0); e.w(60); quiet(e)
e.key('SPACE',150); print('fired',e.b('torps')); sh('fired'); e.w(200); sh('later'); e.key('K',W*2); sh('K page'); e.key('K',W*3); sh('after K'); print('ok' if loops() else 'XX HANG')
e.key('SPACE',150); e.w(200); sh('second'); e.key('TAB',W*2); sh('chart'); e.key('TAB',W*3); sh('after TAB'); print('ok' if loops() else 'XX HANG')
for tab in (0,1):
    clr(e); boat(e,30000,48000,0,4,0,1); e.w(100); boat(e,4300,60700,0,4,0,1); e.poke('docked',0); e.poke('fuel',0,100); e.poke('battery',0,100); e.poke('mis_no',5)
    if tab: e.key('TAB',W*2)
    e.w(300); f=e.b('fuel+1'); print('docked',e.b('docked'),'fuel',f,'battery',e.b('battery+1'),'ok' if e.b('docked') and f>100 else 'XX'); sh('dock %d'%tab)
    if tab: e.key('TAB',W*2)
print('ok' if loops() else 'XX HANG'); e.p.kill()
o=Image.new('RGB',(4*324,3*274))
for i,x in enumerate(S): o.paste(x,(i%4*324,i//4*274))
o.save('/tmp/r/twp_%d%s.png'%(r,lang))
