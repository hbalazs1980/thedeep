# mzk.py ram lang : M / N on the full chart (1 2 4 8 round, back), the small chart's scale and the periscope zoom must not change there, but do outside it
import sys; sys.path.insert(0,'/tmp/nv')
from film import *
import shutil
ram=int(sys.argv[1]); lang=sys.argv[2]; e=game(ram,lang,9,'mzk'); noconv(e); W=150 if ram==1024 else 400
def z(e):
    for _ in range(40):
        if e.b('cur_p2')==e.b('seg_x'): return e.b('map_zs')
        e.w(1)
st=lambda: (1<<(z(e)&7),e.b('map_scale'),e.b('zoom'),e.b('map_on') if e.b('cur_p2')==e.b('seg_x') else -1)
print('start',st()); e.key('TAB',W); print('TAB',st())
R=[]
for k in 'MMMMNNNNNM': e.key(k,W); R.append((k,)+st()[:3])
print(*R); ok=[r[1] for r in R]==[2,4,8,1,8,4,2,1,8,1] and len({r[2:] for r in R})==1; print('OK' if ok else 'BAD')
e.key('M',W); e.key('M',W); e.shot('q'); shutil.copy(e.d+'/q.png','/tmp/dt/mzk_%d_%s.png'%(ram,lang))
e.key('TAB',W); a=st(); e.key('M',W); b=st(); e.key('N',W); c=st(); print('closed',a,b,c,'OK' if b[1]!=a[1]  and c[0]==a[0] else 'BAD'); e.p.kill()
