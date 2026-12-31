# all35.py ram lang mission.. : each career mission starts, every page and view opens, a day's worth of time runs; code intact, picture sheet
import sys,bisect,shutil; sys.path.insert(0,'/tmp/nv')
from film import *
import film
from PIL import Image
ram,lang=int(sys.argv[1]),sys.argv[2]; SY=None
def code(e):
    return e.peek(0x100,0x3F00)+e.peek(0x4000,0x3FEC)
for mn in map(int,sys.argv[3:]):
    for t in range(3):
        try: e=game(ram,lang,mn-1,'a%d'%mn); break
        except RuntimeError as x: err=x
    else: print(mn,lang,ram,'NOSTART',err); continue
    e.w(900 if ram==128 else 0); s0=code(e); W=900 if ram==128 else 130; P=[]; msgs=[]; bad=''
    def pic():
        e.w(20); e.shot('q'); P.append(Image.open(e.d+'/q.png').convert('RGB').resize((384,300)))
    pic(); e.key('H',W); pic(); e.key('H',W); e.key('TAB',W); pic(); e.key('TAB',W); e.key('V',W); pic(); e.key('V',W); e.key('K',W); pic(); e.key('K',W)
    e0=e.w16('mis_elapsed'); last=None; n0=0
    for i in range(75):
        if e.b('mis_result') or e.b('title_mode'): bad+=' ended@%d r%d'%(i,e.b('mis_result')); break
        clean(e); e.poke('sub_depth',0,30 if i%30<22 else 4); e.poke('sub_vz',0,0); e.poke('ballast',128 if i%30<22 else 0); e.poke('time_scale',4); a=e.w16('loop_cnt'); e.w(60)
        if e.w16('loop_cnt')==a:
            e.w(500)
            if e.w16('loop_cnt')==a: bad+=' DEAD@%d'%i; break
        m=log(e)
        if m!=last: last=m; msgs.append(m[1].decode('latin1','replace')[:34])
    e.poke('time_scale',0); e.w(60); pic(); s1=code(e)
    inv={}
    for n,v in e.SYM.items():
        if 0x100<=v<0x8000: inv.setdefault(v,n)
    ks=sorted(inv); d={}
    for j,(x,y) in enumerate(zip(s0,s1)):
        if x!=y: a=(0x100 if j<0x3F00 else 0x100)+j; k=inv[ks[bisect.bisect_right(ks,a)-1]]; d[k]=d.get(k,0)+1
    o=Image.new('RGB',(384*3,600)); [o.paste(q,(k%3*384,k//3*300)) for k,q in enumerate(P[:6])]; o.save('/tmp/dt/a35_%02d_%s.png'%(mn,lang))
    print('%2d'%mn,lang,ram,'rec',list(e.peek('mis_rec',10)),'min',e.w16('mis_elapsed')-e0,'st',e.b('mis_state'),bad or 'ok','ch',len(d),'|',' / '.join(msgs)[:420],flush=True)
    open('/tmp/dt/a35_%d.txt'%mn,'w').write(' '.join(d)); e.p.kill()
