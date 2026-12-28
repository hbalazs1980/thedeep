# plch.py : the plane's mark on the cabin chart, the TAB chart and the radar is where the plane is (BUILD 334)
import sys; sys.path.insert(0,'/tmp/nv'); from film import *
e=game(1024,'hu',9,'plch'); noconv(e); clr(e); calm(e); hour(e,10); S=[]; boat(e,20000,20000,156,4,0,1); e.poke('aid_map',1)
def plane(b,d,t=2):
    a=math.radians(b); x=int(20000+d*math.sin(a)); y=int(20000-d*math.cos(a))
    e.poke('pa_x',x&255,x>>8); e.poke('pa_y',y&255,y>>8); e.poke('pa_typ',t); e.poke('pa_alt',60); e.poke('pa_seen',1); e.poke('pa_hd',0); e.poke('pa_tgt',0); e.poke('pa_st',1); e.w(60)
for b,d in ((163,5400),(163,8500),(300,3000)):
    plane(b,d); print(b,d,'copy',e.b('air_st'),e.b('air_seen'),e.b('air_alt'),e.w16('air_dist'),'brg',e.w16('pl_b16')*360/65536, 'mark dx,dy m', (e.w16('mp_px')-271)*128,(e.w16('mp_py')-47)*128); shot(e,S)
plane(163,5400); e.key('TAB',80); shot(e,S); e.key('TAB',80); plane(163,4000); e.key('Y',60); plane(163,4000); shot(e,S)
e.poke('mis_no',30); e.key('Y',80);  e.key('SPACE',20); e.poke('peri_rel',0,int((163-219.3)*256/360)&255); plane(163,4000); e.w(100); shot(e,S)
shots(S,'/tmp/r/plch.png'); e.p.kill()
