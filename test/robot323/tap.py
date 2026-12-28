# tap.py ram : course after 1..12 taps of the rudder at X1 and X4, then a hold (BUILD 333: 0.1 degree a tap)
import sys; sys.path.insert(0,'/tmp/nv'); from film import *
e=game(int(sys.argv[1]),'hu',9,'tap'+sys.argv[1]); noconv(e); clr(e); calm(e); X=32000
for z in (0,1):
    boat(e,X,X,0,4,5,2); e.w(60); e.poke('sub_head',0,0); e.poke('zoom',z); L=[]
    for i in range(12): e.c('down '+K['RIGHT'],'wait 5','up '+K['RIGHT'],'wait 30'); L.append(round(e.w16('sub_head')*360/65536,3))
    for i in range(5): e.c('down '+K['LEFT'],'wait 5','up '+K['LEFT'],'wait 30')
    L.append(round(e.w16('sub_head')*360/65536,3)); print('X4' if z else 'X1',L)
    h=e.w16('sub_head'); e.c('down '+K['RIGHT'],'wait 100'); a=e.w16('sub_head'); e.c('up '+K['RIGHT'],'wait 100'); b=e.w16('sub_head'); e.w(100); print('hold 2 s: %.1f, after %.1f %.1f'%tuple((q-h)*360/65536 for q in (a,b,e.w16('sub_head'))))
e.shot('t'); e.p.kill()
