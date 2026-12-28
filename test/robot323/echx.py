# echx.py ram lang : the distance axis of the depth sounder page, the boat really running (BUILD 334)
import sys; sys.path.insert(0,'/tmp/nv'); from film import *; K['ERASE']='2E'
W=60 if sys.argv[1]!='128' else 500
ram,lang=int(sys.argv[1]),sys.argv[2]; e=game(ram,lang,9,'echx%d%s'%(ram,lang)); noconv(e); clr(e); calm(e); S=[]
boat(e,32000,40000,0,30,6,4); e.poke('conv_wait',0xF0,0x7F); e.poke('echo_on',1)
def page(on):
    if e.b('pic_on')!=on: e.key('L',20)
    for _ in range(100):
        if e.b('pic_on')==on: break
        e.w(20)
    e.w(200 if ram==128 else 60)
def xy(): return e.w16('sub_x'),e.w16('sub_y')
def run(sp,tel,secs):
    a=xy(); t=e.b('echo_n'); e.poke('telegraph',tel); e.poke('sub_spd',0,sp)
    z=0
    while (z:=z+1)<400 and (e.b("echo_n")-t)%256<secs and e.b('echo_n')<128:
        e.poke('time_scale',2); e.w(40); e.poke('sub_depth',0,30); e.poke('sub_vz',0,0); e.poke('battery',0xFF,0xFF); e.poke('telegraph',tel); e.poke('sub_spd',0,sp); clr(e)
        if e.b('mis_result') : break
    e.poke('time_scale',0); b=xy(); print('run',sp,'kn samples',e.b('echo_n'),'pos',e.b('echo_pos'),'real m',round(math.dist(a,b)),flush=True)
page(1); shot(e,S); page(0)
for sp,tel,n in ((6,4,12),(6,4,12),(2,2,30),(0,1,10)): run(sp,tel,n); page(1); shot(e,S); page(0)
for i in range(2):
    a=xy(); t=e.b('echo_pos')
    z=0
    while (z:=z+1)<900 and (e.b("echo_pos")-t)%128<70: e.poke('time_scale',2); e.w(40); e.poke('sub_depth',0,30); e.poke('sub_vz',0,0); e.poke('battery',0xFF,0xFF); e.poke('telegraph',4); e.poke('sub_spd',0,8); clr(e)
    e.poke('time_scale',0); print('n',e.b('echo_n'),'pos',e.b('echo_pos'),'real',round(math.dist(a,xy())),flush=True); page(1); shot(e,S); e.key('T',60); i and shot(e,S); e.key('ERASE',60); page(0)
shots(S,'/tmp/r/echx_%d%s.png'%(ram,lang)); e.p.kill()
