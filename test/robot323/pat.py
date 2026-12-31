# pat.py lang : the destroyers' patrol off Malta, chart and bridge (manual figure)
import sys; sys.path.insert(0,'/tmp/nv')
from film import *
import shutil
lang=sys.argv[1]; e=game(1024,lang,7,'pat'+lang); e.poke('difficulty',1); e.w(300); W=100
def sh():
    s=e.peek('ships',340); return [(s[34*k],s[34*k+3]|s[34*k+4]<<8,s[34*k+6]|s[34*k+7]<<8) for k in range(10) if s[34*k] in (3,4)]
S=sh(); print(S); hour(e,17); x,y=S[0][1],S[0][2]
X=min(x+2400,62000); Y=y-500
def s(n): e.w(W); e.shot('q'); shutil.copy(e.d+'/q.png','/tmp/dt/pat_%s_%s.png'%(lang,n))
import math
br=int(math.degrees(math.atan2(x-X,Y-y))%360*256/360)
e.poke('dr_x',0,0); e.poke('dr_y',0,0)
calm(e); boat(e,X,Y,(br+5)&255,0,0,0); e.poke('cur_vis',0x40,0x1f); e.w(100); s('bridge'); e.poke('bino',1); e.poke('need_pal',1); s('bino'); e.key('B',W)
e.key('TAB',W); s('tab'); e.key('M',W); s('tab2'); e.p.kill()
